import 'package:equatable/equatable.dart';
import 'package:focus/data/models/client_model.dart';

enum ClientsStatus { initial, loading, success, failure }

class ClientsState extends Equatable {
  final ClientsStatus status;
  final List<ClientModel> clients;
  final String? errorMessage;

  const ClientsState({
    this.status = ClientsStatus.initial,
    this.clients = const [],
    this.errorMessage,
  });

  ClientsState copyWith({
    ClientsStatus? status,
    List<ClientModel>? clients,
    String? errorMessage,
  }) {
    return ClientsState(
      status: status ?? this.status,
      clients: clients ?? this.clients,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, clients, errorMessage];
}
