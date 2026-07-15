part of 'category_bloc.dart';

enum CategoryStatus { initial, loading, success, failure }

class CategoryState {
  final CategoryStatus status;
  final List<CategoryModel> categories;
  final String? error;

  const CategoryState({
    this.status = CategoryStatus.initial,
    this.categories = const [],
    this.error,
  });

  CategoryState copyWith({
    CategoryStatus? status,
    List<CategoryModel>? categories,
    String? error,
  }) {
    return CategoryState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      error: error ?? this.error,
    );
  }
}
