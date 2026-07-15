import 'package:flutter_rustore_pay/api/flutter_rustore_pay_client.dart';
import 'package:flutter_rustore_pay/model/purchase_result.dart';
import 'package:flutter_rustore_pay/model/product.dart';
import 'package:flutter_rustore_pay/model/purchase.dart';

class ProductPurchaseParams {
  final String productId;
  final String orderId;
  final int? quantity;
  final String? developerPayload;

  ProductPurchaseParams({
    required this.productId,
    required this.orderId,
    this.quantity,
    this.developerPayload,
  });
}

class RuStoreService {
  static final RuStoreService _instance = RuStoreService._internal();

  factory RuStoreService() {
    return _instance;
  }

  RuStoreService._internal();

  Future<bool> isAvailable() async {
    try {
      final dynamic result =
          await RuStorePayClient.instance.purchaseInteractor
              .getPurchaseAvailability();

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> init() async {}

  Future<List<Product>> getProducts(List<String> productIds) async {
    try {
      final response = await RuStorePayClient.instance.productInteractor
          .getProducts(productIds);
      return response;
    } catch (e) {
      return [];
    }
  }

  /// Purchases a product.
  Future<ProductPurchaseResult> purchaseProduct(
    ProductPurchaseParams params,
  ) async {
    try {
      final result = await RuStorePayClient.instance.purchaseInteractor
          .purchase(
            params.productId,
            quantity: params.quantity ?? 1,
            orderId: params.orderId,
            developerPayload: params.developerPayload,
          );
      return result;
    } catch (e) {
      rethrow;
    }
  }

  /// Confirms a two-step purchase.
  Future<void> confirmPurchase(
    String purchaseId, {
    String? developerPayload,
  }) async {
    await RuStorePayClient.instance.purchaseInteractor.confirmTwoStepPurchase(
      purchaseId,
      developerPayload: developerPayload,
    );
  }

  /// Cancels a two-step purchase.
  Future<void> cancelPurchase(String purchaseId) async {
    await RuStorePayClient.instance.purchaseInteractor.cancelTwoStepPurchase(
      purchaseId,
    );
  }

  /// Retrieves user's purchases.
  Future<List<Purchase>> getPurchases() async {
    try {
      final response =
          await RuStorePayClient.instance.purchaseInteractor.getPurchases();
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
