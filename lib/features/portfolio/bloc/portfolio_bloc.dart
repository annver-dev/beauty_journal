import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/data/models/portfolio_model.dart';
import 'package:focus/domain/repositories/portfolio_repository.dart';

part 'portfolio_event.dart';
part 'portfolio_state.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final PortfolioRepository _repository;

  PortfolioBloc(this._repository) : super(const PortfolioState()) {
    on<PortfoliosRequested>(_onPortfoliosRequested);
    on<PortfolioCreated>(_onPortfolioCreated);
    on<PortfolioUpdated>(_onPortfolioUpdated);
    on<PortfolioDeleted>(_onPortfolioDeleted);
  }

  Future<void> _onPortfoliosRequested(
    PortfoliosRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(state.copyWith(status: PortfolioStatus.loading));
    await emit.forEach(
      _repository.getPortfolios(),
      onData:
          (portfolios) => state.copyWith(
            status: PortfolioStatus.success,
            portfolios: portfolios,
          ),
      onError:
          (error, stackTrace) =>
              state.copyWith(status: PortfolioStatus.failure),
    );
  }

  Future<void> _onPortfolioCreated(
    PortfolioCreated event,
    Emitter<PortfolioState> emit,
  ) async {
    try {
      await _repository.createPortfolio(event.title, event.photoIds);
    } catch (e) {
      // Handle error if needed
    }
  }

  Future<void> _onPortfolioUpdated(
    PortfolioUpdated event,
    Emitter<PortfolioState> emit,
  ) async {
    try {
      await _repository.updatePortfolio(event.id, event.title, event.photoIds);
    } catch (e) {
      // Handle error if needed
    }
  }

  Future<void> _onPortfolioDeleted(
    PortfolioDeleted event,
    Emitter<PortfolioState> emit,
  ) async {
    try {
      await _repository.deletePortfolio(event.id);
    } catch (e) {
      // Handle error if needed
    }
  }
}
