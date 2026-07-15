part of 'day_bloc.dart';

abstract class DayEvent extends Equatable {
  const DayEvent();

  @override
  List<Object?> get props => [];
}

class DayRequested extends DayEvent {
  const DayRequested(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

class AppointmentAdded extends DayEvent {
  final DateTime date;
  final DateTime time;
  final int? clientId;
  final String clientName;
  final String? clientPhone;
  final String? category;
  final double? price;
  final String? note;
  final List<String> photos;

  const AppointmentAdded({
    required this.date,
    required this.time,
    this.clientId,
    required this.clientName,
    this.clientPhone,
    this.category,
    this.price,
    this.note,
    this.photos = const [],
  });

  @override
  List<Object?> get props => [
    date,
    time,
    clientId,
    clientName,
    clientPhone,
    category,
    price,
    note,
    photos,
  ];
}

class AppointmentUpdated extends DayEvent {
  final int id;
  final DateTime date;
  final DateTime time;
  final int? clientId;
  final String clientName;
  final String? clientPhone;
  final String? category;
  final double? price;
  final String? note;
  final List<String> photos;

  const AppointmentUpdated({
    required this.id,
    required this.date,
    required this.time,
    this.clientId,
    required this.clientName,
    this.clientPhone,
    this.category,
    this.price,
    this.note,
    this.photos = const [],
  });

  @override
  List<Object?> get props => [
    id,
    date,
    time,
    clientId,
    clientName,
    clientPhone,
    category,
    price,
    note,
    photos,
  ];
}

class AppointmentDeleted extends DayEvent {
  const AppointmentDeleted(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}
