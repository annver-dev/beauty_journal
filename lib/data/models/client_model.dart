class ClientModel {
  final int id;
  final String name;
  final String? phone;
  final String? note;
  final DateTime createdAt;

  ClientModel({
    required this.id,
    required this.name,
    this.phone,
    this.note,
    required this.createdAt,
  });

  ClientModel copyWith({
    int? id,
    String? name,
    String? phone,
    String? note,
    DateTime? createdAt,
  }) {
    return ClientModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
