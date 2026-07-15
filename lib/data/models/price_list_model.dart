class PriceListModel {
  final int id;
  final String title;
  final DateTime createdAt;
  final List<PriceItemModel> items;

  PriceListModel({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.items,
  });
}

class PriceItemModel {
  final String name;
  final String price;

  PriceItemModel({
    required this.name,
    required this.price,
  });
}
