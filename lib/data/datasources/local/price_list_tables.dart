import 'package:drift/drift.dart';

class PriceLists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class PriceListItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get priceListId =>
      integer().references(PriceLists, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get price => text()();
}
