import 'package:drift/drift.dart';
import 'package:focus/data/datasources/local/app_database.dart';
import 'package:focus/data/models/portfolio_model.dart';
import 'package:focus/data/models/work_photo_model.dart';
import 'package:focus/domain/repositories/portfolio_repository.dart';

class PortfolioRepositoryImpl implements PortfolioRepository {
  final AppDatabase _db;

  PortfolioRepositoryImpl(this._db);

  @override
  Stream<List<PortfolioModel>> getPortfolios() {
    final query = _db.select(_db.portfolios).join([
      leftOuterJoin(
        _db.portfolioItems,
        _db.portfolioItems.portfolioId.equalsExp(_db.portfolios.id),
      ),
      leftOuterJoin(
        _db.workPhotos,
        _db.workPhotos.id.equalsExp(_db.portfolioItems.photoId),
      ),
    ]);

    return query.watch().map((rows) {
      final Map<int, PortfolioModel> portfolios = {};

      for (final row in rows) {
        final portfolioRow = row.readTable(_db.portfolios);
        final photoRow = row.readTableOrNull(_db.workPhotos);

        if (!portfolios.containsKey(portfolioRow.id)) {
          portfolios[portfolioRow.id] = PortfolioModel(
            id: portfolioRow.id,
            title: portfolioRow.title,
            createdAt: portfolioRow.createdAt,
            photos: [],
          );
        }

        if (photoRow != null) {
          portfolios[portfolioRow.id]!.photos.add(
            WorkPhotoModel(
              id: photoRow.id,
              appointmentId: photoRow.appointmentId ?? 0,
              path: photoRow.path,
              createdAt: photoRow.createdAt,
            ),
          );
        }
      }

      return portfolios.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  @override
  Future<void> createPortfolio(String title, List<int> photoIds) async {
    await _db.transaction(() async {
      final id = await _db
          .into(_db.portfolios)
          .insert(
            PortfoliosCompanion.insert(
              title: title,
              createdAt: Value(DateTime.now()),
            ),
          );

      for (final photoId in photoIds) {
        await _db
            .into(_db.portfolioItems)
            .insert(
              PortfolioItemsCompanion.insert(portfolioId: id, photoId: photoId),
            );
      }
    });
  }

  @override
  Future<void> updatePortfolio(int id, String title, List<int> photoIds) async {
    await _db.transaction(() async {
      await (_db.update(_db.portfolios)..where(
        (t) => t.id.equals(id),
      )).write(PortfoliosCompanion(title: Value(title)));

      await (_db.delete(_db.portfolioItems)
        ..where((t) => t.portfolioId.equals(id))).go();

      for (final photoId in photoIds) {
        await _db
            .into(_db.portfolioItems)
            .insert(
              PortfolioItemsCompanion.insert(portfolioId: id, photoId: photoId),
            );
      }
    });
  }

  @override
  Future<void> deletePortfolio(int id) async {
    await (_db.delete(_db.portfolios)..where((t) => t.id.equals(id))).go();
  }
}
