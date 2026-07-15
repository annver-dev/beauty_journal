part of 'price_list_bloc.dart';

abstract class PriceListEvent {
  const PriceListEvent();
}

class PriceListsSubscriptionRequested extends PriceListEvent {
  const PriceListsSubscriptionRequested();
}

class PriceListCreated extends PriceListEvent {
  final String title;
  final List<Map<String, String>> items;

  const PriceListCreated({required this.title, required this.items});
}

class PriceListUpdated extends PriceListEvent {
  final int id;
  final String title;
  final List<Map<String, String>> items;

  const PriceListUpdated({
    required this.id,
    required this.title,
    required this.items,
  });
}

class PriceListDeleted extends PriceListEvent {
  final int id;

  const PriceListDeleted(this.id);
}
