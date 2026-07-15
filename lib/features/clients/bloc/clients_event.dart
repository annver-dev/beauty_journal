import 'package:equatable/equatable.dart';
import 'package:focus/data/models/client_model.dart';

abstract class ClientsEvent extends Equatable {
  const ClientsEvent();

  @override
  List<Object?> get props => [];
}

class ClientsSubscriptionRequested extends ClientsEvent {
  const ClientsSubscriptionRequested();
}

class ClientAdded extends ClientsEvent {
  final String name;
  final String? phone;
  final String? note;

  const ClientAdded({required this.name, this.phone, this.note});

  @override
  List<Object?> get props => [name, phone, note];
}

class ClientUpdated extends ClientsEvent {
  final int id;
  final String name;
  final String? phone;
  final String? note;

  const ClientUpdated({
    required this.id,
    required this.name,
    this.phone,
    this.note,
  });

  @override
  List<Object?> get props => [id, name, phone, note];
}

class ClientDeleted extends ClientsEvent {
  final int id;

  const ClientDeleted({required this.id});

  @override
  List<Object?> get props => [id];
}
