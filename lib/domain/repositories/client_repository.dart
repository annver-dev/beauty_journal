import 'package:focus/data/models/client_model.dart';

abstract class ClientRepository {
  Stream<List<ClientModel>> getClients();
  Future<void> createClient(String name, String? phone, String? note);
  Future<void> updateClient(int id, String name, String? phone, String? note);
  Future<void> deleteClient(int id);
}
