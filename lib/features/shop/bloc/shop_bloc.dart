import 'package:bloc/bloc.dart';
import 'package:focus/features/shop/bloc/shop_event.dart';
import 'package:focus/features/shop/bloc/shop_state.dart';
import 'package:focus/features/shop/services/rustore_service.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_rustore_pay/model/purchase.dart';
import 'package:flutter_rustore_pay/model/ru_store_exception.dart';

class ShopBloc extends Bloc<ShopEvent, ShopState> {
  final RuStoreService _ruStoreService;

  static const String subMonth = 'month';
  static const String subYear = 'year';
  static const String premiumForever = 'forever_';

  ShopBloc(this._ruStoreService) : super(const ShopState(isPremium: false)) {
    on<CheckSubscriptionStatus>(_onCheckStatus);
    on<PurchaseProduct>(_onPurchaseProduct);
    on<RestorePurchases>(_onRestorePurchases);
  }

  Future<void> _onCheckStatus(
    CheckSubscriptionStatus event,
    Emitter<ShopState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    try {
      final isAvailable = await _ruStoreService.isAvailable();
      if (!isAvailable) {
        emit(
          state.copyWith(
            isLoading: false,
            error: 'RuStore недоступен',
            isPremium: false,
          ),
        );
        return;
      }

      final products = await _ruStoreService.getProducts([
        subMonth,
        subYear,
        premiumForever,
      ]);

      if (products.isEmpty) {
        emit(
          state.copyWith(
            isLoading: false,
            availableProducts: const [],
            isPremium: false,
            error: state.error,
          ),
        );
        return;
      }

      final purchases = await _ruStoreService.getPurchases();
      final hasPremium = _checkPremium(purchases);

      emit(
        state.copyWith(
          isLoading: false,
          availableProducts: products,
          isPremium: hasPremium.isPremium,
          subscriptionExpirationDate: hasPremium.expirationDate,
        ),
      );
    } catch (e) {
      final error = e.toString();
      if (error.contains('UnknownHostException') ||
          error.contains('SocketException') ||
          error.contains('ConnectException')) {
        emit(
          state.copyWith(
            isLoading: false,
            error: 'Нет интернета',
            isPremium: false,
          ),
        );
      } else {
        emit(state.copyWith(isLoading: false, error: error, isPremium: false));
      }
    }
  }

  Future<void> _onPurchaseProduct(
    PurchaseProduct event,
    Emitter<ShopState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final orderId = const Uuid().v4();
      await _ruStoreService.purchaseProduct(
        ProductPurchaseParams(
          productId: event.productId,
          orderId: orderId,
          quantity: 1,
        ),
      );

      add(const CheckSubscriptionStatus());
    } catch (e) {
      if (e.toString().contains('Cancelled') ||
          e is RuStorePurchaseCancelledException) {
        emit(state.copyWith(isLoading: false));
      } else {
        emit(state.copyWith(isLoading: false, error: e.toString()));
      }
    }
  }

  Future<void> _onRestorePurchases(
    RestorePurchases event,
    Emitter<ShopState> emit,
  ) async {
    add(const CheckSubscriptionStatus());
  }

  ({bool isPremium, String? expirationDate}) _checkPremium(
    List<Purchase> purchases,
  ) {
    for (final p in purchases) {
      if (p is ProductPurchase) {
        if (p.productId == subMonth ||
            p.productId == subYear ||
            p.productId == premiumForever ||
            p.productId == 'premium_forever') {
          if (p.status == ProductPurchaseStatus.confirmed ||
              p.status == ProductPurchaseStatus.paid) {
            return (isPremium: true, expirationDate: null);
          }
        }
      } else if (p is SubscriptionPurchase) {
        if (p.productId == subMonth ||
            p.productId == subYear ||
            p.productId == premiumForever ||
            p.productId == 'premium_forever') {
          if (p.status == SubscriptionPurchaseStatus.active) {
            String? isoDate;
            try {
              final rawDate = (p as dynamic).expirationDate;
              if (rawDate != null && rawDate is String) {
                isoDate = _parseRuStoreDate(rawDate)?.toIso8601String();
              }
            } catch (e) {}
            return (isPremium: true, expirationDate: isoDate);
          }
        }
      }
    }
    return (isPremium: false, expirationDate: null);
  }

  DateTime? _parseRuStoreDate(String dateStr) {
    try {
      // Format: Sun Mar 01 02:27:31 GMT+03:00 2026
      final parts = dateStr.split(' ');
      if (parts.length < 6) return null;

      final monthStr = parts[1];
      final day = int.tryParse(parts[2]);
      final year = int.tryParse(parts[5]);

      if (day == null || year == null) return null;

      final months = {
        'Jan': 1,
        'Feb': 2,
        'Mar': 3,
        'Apr': 4,
        'May': 5,
        'Jun': 6,
        'Jul': 7,
        'Aug': 8,
        'Sep': 9,
        'Oct': 10,
        'Nov': 11,
        'Dec': 12,
      };
      final month = months[monthStr] ?? 1;

      return DateTime(year, month, day);
    } catch (e) {
      return null;
    }
  }
}
