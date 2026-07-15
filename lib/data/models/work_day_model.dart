import 'package:focus/data/models/work_photo_model.dart';

class WorkDayModel {
  final int id;
  final DateTime date;
  final String? template;
  final String? category;
  final DateTime startTime;
  final DateTime endTime;
  final double? hourlyRate;
  final double? dayRate;
  final String? note;

  List<WorkPhotoModel> photos;

  WorkDayModel({
    required this.id,
    required this.date,
    required this.template,
    required this.category,
    required this.startTime,
    required this.endTime,
    required this.hourlyRate,
    required this.dayRate,
    required this.note,
    required this.photos,
  });
}
