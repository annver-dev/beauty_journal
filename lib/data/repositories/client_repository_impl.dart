import 'package:drift/drift.dart';
import 'package:focus/data/datasources/local/app_database.dart';
import 'package:focus/data/models/client_model.dart';
import 'package:focus/domain/repositories/client_repository.dart';

class ClientRepositoryImpl implements ClientRepository {
  final AppDatabase _db;

  ClientRepositoryImpl(this._db);

  @override
  Stream<List<ClientModel>> getClients() {
    return _db.select(_db.clients).watch().map((rows) {
      return rows.map((row) {
        return ClientModel(
          id: row.id,
          name: row.name,
          phone: row.phone,
          note: row.note,
          createdAt: row.createdAt,
        );
      }).toList();
    });
  }

  @override
  Future<void> createClient(String name, String? phone, String? note) async {
    await _db.into(_db.clients).insert(
      ClientsCompanion.insert(
        name: name,
        phone: Value(phone),
        note: Value(note),
      ),
    );
  }

  @override
  Future<void> updateClient(
    int id,
    String name,
    String? phone,
    String? note,
  ) async {
    await (_db.update(_db.clients)..where((t) => t.id.equals(id))).write(
      ClientsCompanion(
        name: Value(name),
        phone: Value(phone),
        note: Value(note),
      ),
    );
  }

  @override
  Future<void> deleteClient(int id) async {
    await (_db.delete(_db.clients)..where((t) => t.id.equals(id))).go();
  }
}
