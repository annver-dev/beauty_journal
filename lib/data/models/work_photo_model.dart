class WorkPhotoModel {
  final int id;
  final int appointmentId;
  final String path;
  final DateTime createdAt;
  final String? kind; // 'before' | 'after'

  WorkPhotoModel({
    required this.id,
    required this.appointmentId,
    required this.path,
    required this.createdAt,
    this.kind,
  });
}
