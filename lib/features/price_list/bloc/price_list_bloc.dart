import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/data/models/price_list_model.dart';
import 'package:focus/domain/repositories/price_list_repository.dart';

part 'price_list_event.dart';
part 'price_list_state.dart';

class PriceListBloc extends Bloc<PriceListEvent, PriceListState> {
  final PriceListRepository _repository;

  PriceListBloc(this._repository) : super(const PriceListState()) {
    on<PriceListsSubscriptionRequested>(_onSubscriptionRequested);
    on<PriceListCreated>(_onCreated);
    on<PriceListUpdated>(_onUpdated);
    on<PriceListDeleted>(_onDeleted);
  }

  Future<void> _onSubscriptionRequested(
    PriceListsSubscriptionRequested event,
    Emitter<PriceListState> emit,
  ) async {
    emit(state.copyWith(status: PriceListStatus.loading));

    await emit.forEach<List<PriceListModel>>(
      _repository.getPriceLists(),
      onData:
          (priceLists) => state.copyWith(
            status: PriceListStatus.success,
            priceLists: priceLists,
          ),
      onError:
          (error, stackTrace) => state.copyWith(
            status: PriceListStatus.failure,
            error: error.toString(),
          ),
    );
  }

  Future<void> _onCreated(
    PriceListCreated event,
    Emitter<PriceListState> emit,
  ) async {
    try {
      await _repository.createPriceList(event.title, event.items);
    } catch (e) {
      // Handle error if needed
    }
  }

  Future<void> _onUpdated(
    PriceListUpdated event,
    Emitter<PriceListState> emit,
  ) async {
    try {
      await _repository.updatePriceList(event.id, event.title, event.items);
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _onDeleted(
    PriceListDeleted event,
    Emitter<PriceListState> emit,
  ) async {
    try {
      await _repository.deletePriceList(event.id);
    } catch (e) {
      // Handle error
    }
  }
}
