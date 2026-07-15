import 'package:focus/data/models/work_photo_model.dart';

class PortfolioModel {
  final int id;
  final String title;
  final DateTime createdAt;
  final List<WorkPhotoModel> photos;

  PortfolioModel({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.photos,
  });
}
