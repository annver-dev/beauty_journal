import 'package:equatable/equatable.dart';



abstract class ShopEvent extends Equatable {
  const ShopEvent();

  @override
  List<Object?> get props => [];
}

class CheckSubscriptionStatus extends ShopEvent {
  const CheckSubscriptionStatus();
}

class PurchaseProduct extends ShopEvent {
  final String productId;
  final bool isConsumable;

  const PurchaseProduct(this.productId, {this.isConsumable = false});

  @override
  List<Object?> get props => [productId, isConsumable];
}

class RestorePurchases extends ShopEvent {
  const RestorePurchases();
}
