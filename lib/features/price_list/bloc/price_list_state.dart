part of 'price_list_bloc.dart';

enum PriceListStatus { initial, loading, success, failure }

class PriceListState {
  final PriceListStatus status;
  final List<PriceListModel> priceLists;
  final String? error;

  const PriceListState({
    this.status = PriceListStatus.initial,
    this.priceLists = const [],
    this.error,
  });

  PriceListState copyWith({
    PriceListStatus? status,
    List<PriceListModel>? priceLists,
    String? error,
  }) {
    return PriceListState(
      status: status ?? this.status,
      priceLists: priceLists ?? this.priceLists,
      error: error ?? this.error,
    );
  }
}
