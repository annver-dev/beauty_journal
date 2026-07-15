import 'package:focus/data/models/price_list_model.dart';

abstract class PriceListRepository {
  Stream<List<PriceListModel>> getPriceLists();
  Future<void> createPriceList(String title, List<Map<String, String>> items);
  Future<void> updatePriceList(
    int id,
    String title,
    List<Map<String, String>> items,
  );
  Future<void> deletePriceList(int id);
}
