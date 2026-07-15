part of 'portfolio_bloc.dart';

enum PortfolioStatus { initial, loading, success, failure }

class PortfolioState {
  final PortfolioStatus status;
  final List<PortfolioModel> portfolios;

  const PortfolioState({
    this.status = PortfolioStatus.initial,
    this.portfolios = const [],
  });

  PortfolioState copyWith({
    PortfolioStatus? status,
    List<PortfolioModel>? portfolios,
  }) {
    return PortfolioState(
      status: status ?? this.status,
      portfolios: portfolios ?? this.portfolios,
    );
  }
}
