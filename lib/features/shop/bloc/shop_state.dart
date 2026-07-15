import 'package:equatable/equatable.dart';
import 'package:flutter_rustore_pay/model/product.dart';

class ShopState extends Equatable {
  final bool isLoading;
  final bool isPremium;
  final String? subscriptionExpirationDate;
  final List<Product> availableProducts;
  final String? error;

  const ShopState({
    this.isLoading = false,
    this.isPremium = false,
    this.subscriptionExpirationDate,
    this.availableProducts = const [],
    this.error,
  });

  ShopState copyWith({
    bool? isLoading,
    bool? isPremium,
    String? subscriptionExpirationDate,
    List<Product>? availableProducts,
    String? error,
  }) {
    return ShopState(
      isLoading: isLoading ?? this.isLoading,
      isPremium: isPremium ?? this.isPremium,
      subscriptionExpirationDate:
          subscriptionExpirationDate ?? this.subscriptionExpirationDate,
      availableProducts: availableProducts ?? this.availableProducts,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isPremium,
    subscriptionExpirationDate,
    availableProducts,
    error,
  ];
}
