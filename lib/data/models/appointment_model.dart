import 'package:focus/data/models/client_model.dart';

class AppointmentModel {
  final int id;
  final DateTime date;
  final DateTime time;
  final int? clientId;
  final String clientName;
  final String? clientPhone;
  final String? category;
  final double? price;
  final String? note;
  final ClientModel? client;
  final List<String> photos;

  AppointmentModel({
    required this.id,
    required this.date,
    required this.time,
    this.clientId,
    required this.clientName,
    this.clientPhone,
    this.category,
    this.price,
    this.note,
    this.client,
    this.photos = const [],
  });
}
