import 'package:drift/drift.dart';
import 'package:focus/data/datasources/local/app_database.dart';
import 'package:focus/data/models/category_model.dart';
import 'package:focus/domain/repositories/category_db.dart';

class DriftCategoryDatasource implements CategoryDatasource {
  DriftCategoryDatasource(this._db);

  final AppDatabase _db;

  @override
  Future<List<CategoryModel>> getCategories() async {
    final rows =
        await (_db.select(_db.categories)
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)])).get();
    return rows
        .map((row) => CategoryModel(id: row.id, name: row.name))
        .toList(growable: false);
  }

  @override
  Future<void> insertCategory(String name) async {
    final id = DateTime.now().millisecondsSinceEpoch;
    final companion = CategoriesCompanion(id: Value(id), name: Value(name));
    await _db.into(_db.categories).insert(companion);
  }

  @override
  Future<void> deleteCategory(int id) async {
    await (_db.delete(_db.categories)..where((tbl) => tbl.id.equals(id))).go();
  }

  @override
  Future<void> updateCategory(int id, String name) async {
    await _db.transaction(() async {
      final oldCategory =
          await (_db.select(_db.categories)
            ..where((tbl) => tbl.id.equals(id))).getSingleOrNull();

      await (_db.update(_db.categories)..where(
        (tbl) => tbl.id.equals(id),
      )).write(CategoriesCompanion(name: Value(name)));

      if (oldCategory != null && oldCategory.name != name) {
        await (_db.update(_db.workDays)
          ..where((tbl) => tbl.category.equals(oldCategory.name))).write(
          WorkDaysCompanion(category: Value(name)),
        );
      }
    });
  }
}
