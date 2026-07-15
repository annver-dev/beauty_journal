import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/domain/repositories/client_repository.dart';
import 'package:focus/features/clients/bloc/clients_event.dart';
import 'package:focus/features/clients/bloc/clients_state.dart';

class ClientsBloc extends Bloc<ClientsEvent, ClientsState> {
  final ClientRepository _repository;

  ClientsBloc(this._repository) : super(const ClientsState()) {
    on<ClientsSubscriptionRequested>(_onSubscriptionRequested);
    on<ClientAdded>(_onClientAdded);
    on<ClientUpdated>(_onClientUpdated);
    on<ClientDeleted>(_onClientDeleted);
  }

  Future<void> _onSubscriptionRequested(
    ClientsSubscriptionRequested event,
    Emitter<ClientsState> emit,
  ) async {
    emit(state.copyWith(status: ClientsStatus.loading));

    await emit.forEach(
      _repository.getClients(),
      onData:
          (clients) =>
              ClientsState(status: ClientsStatus.success, clients: clients),
      onError:
          (error, stackTrace) => ClientsState(
            status: ClientsStatus.failure,
            errorMessage: error.toString(),
          ),
    );
  }

  Future<void> _onClientAdded(
    ClientAdded event,
    Emitter<ClientsState> emit,
  ) async {
    try {
      await _repository.createClient(event.name, event.phone, event.note);
    } catch (e) {
      emit(state.copyWith(status: ClientsStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onClientUpdated(
    ClientUpdated event,
    Emitter<ClientsState> emit,
  ) async {
    try {
      await _repository.updateClient(
        event.id,
        event.name,
        event.phone,
        event.note,
      );
    } catch (e) {
      emit(state.copyWith(status: ClientsStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onClientDeleted(
    ClientDeleted event,
    Emitter<ClientsState> emit,
  ) async {
    try {
      await _repository.deleteClient(event.id);
    } catch (e) {
      emit(state.copyWith(status: ClientsStatus.failure, errorMessage: e.toString()));
    }
  }
}
