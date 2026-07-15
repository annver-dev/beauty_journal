import 'package:drift/drift.dart';
import 'package:focus/data/datasources/local/app_database.dart';
import 'package:focus/data/models/price_list_model.dart';
import 'package:focus/domain/repositories/price_list_repository.dart';

class PriceListRepositoryImpl implements PriceListRepository {
  final AppDatabase _db;

  PriceListRepositoryImpl(this._db);

  @override
  Stream<List<PriceListModel>> getPriceLists() {
    final query = _db.select(_db.priceLists).join([
      leftOuterJoin(
        _db.priceListItems,
        _db.priceListItems.priceListId.equalsExp(_db.priceLists.id),
      ),
    ]);

    return query.watch().map((rows) {
      final Map<int, PriceListModel> priceLists = {};
      final Map<int, List<PriceItemModel>> itemsMap = {};

      for (final row in rows) {
        final priceListRow = row.readTable(_db.priceLists);
        final itemRow = row.readTableOrNull(_db.priceListItems);

        if (!priceLists.containsKey(priceListRow.id)) {
          priceLists[priceListRow.id] = PriceListModel(
            id: priceListRow.id,
            title: priceListRow.title,
            createdAt: priceListRow.createdAt,
            items: [],
          );
          itemsMap[priceListRow.id] = [];
        }

        if (itemRow != null) {
          itemsMap[priceListRow.id]!.add(
            PriceItemModel(name: itemRow.name, price: itemRow.price),
          );
        }
      }

      return priceLists.values.map((pl) {
        return PriceListModel(
          id: pl.id,
          title: pl.title,
          createdAt: pl.createdAt,
          items: itemsMap[pl.id] ?? [],
        );
      }).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  @override
  Future<void> createPriceList(
    String title,
    List<Map<String, String>> items,
  ) async {
    await _db.transaction(() async {
      final id = await _db.into(_db.priceLists).insert(
        PriceListsCompanion.insert(title: title),
      );

      for (final item in items) {
        await _db.into(_db.priceListItems).insert(
          PriceListItemsCompanion.insert(
            priceListId: id,
            name: item['name']!,
            price: item['price']!,
          ),
        );
      }
    });
  }

  @override
  Future<void> updatePriceList(
    int id,
    String title,
    List<Map<String, String>> items,
  ) async {
    await _db.transaction(() async {
      await (_db.update(_db.priceLists)..where((t) => t.id.equals(id))).write(
        PriceListsCompanion(title: Value(title)),
      );

      await (_db.delete(_db.priceListItems)
        ..where((t) => t.priceListId.equals(id))).go();

      for (final item in items) {
        await _db.into(_db.priceListItems).insert(
          PriceListItemsCompanion.insert(
            priceListId: id,
            name: item['name']!,
            price: item['price']!,
          ),
        );
      }
    });
  }

  @override
  Future<void> deletePriceList(int id) async {
    await (_db.delete(_db.priceLists)..where((t) => t.id.equals(id))).go();
  }
}
