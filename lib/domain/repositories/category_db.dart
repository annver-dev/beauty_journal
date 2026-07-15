import 'package:focus/data/models/category_model.dart';

abstract class CategoryDatasource {
  Future<List<CategoryModel>> getCategories();
  Future<void> insertCategory(String name);
  Future<void> deleteCategory(int id);
  Future<void> updateCategory(int id, String name);
}
