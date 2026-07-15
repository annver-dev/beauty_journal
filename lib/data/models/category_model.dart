class CategoryModel {
  final int id;
  final String name;

  CategoryModel({required this.id, required this.name});

  CategoryModel copyWith({
    int? id,
    String? name,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}
