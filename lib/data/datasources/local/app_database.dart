import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:drift_sqflite/drift_sqflite.dart';
import 'package:focus/data/datasources/local/price_list_tables.dart';
part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    WorkDays,
    WorkPhotos,
    SettingsEntries,
    Categories,
    Portfolios,
    PortfolioItems,
    PriceLists,
    PriceListItems,
    Clients,
    Appointments,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) async {
      await migrator.createAll();
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_work_photos_appointment ON work_photos(appointment_id)',
      );
      await customStatement(
        "CREATE UNIQUE INDEX IF NOT EXISTS idx_unique_before_after ON work_photos(appointment_id, kind) WHERE kind IN ('before','after')",
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_appointments_date_time ON appointments(date, time)',
      );
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

DatabaseConnection _openConnection() {
  return DatabaseConnection(
    SqfliteQueryExecutor.inDatabaseFolder(
      path: 'focus.db',
      logStatements: kDebugMode,
    ),
  );
}

class WorkDays extends Table {
  IntColumn get id => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get template => text().nullable()();
  TextColumn get category => text().nullable()();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime()();
  RealColumn get hourlyRate => real().nullable()();
  RealColumn get dayRate => real().nullable()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class WorkPhotos extends Table {
  IntColumn get id => integer()();
  IntColumn get appointmentId =>
      integer().references(Appointments, #id, onDelete: KeyAction.cascade)();
  TextColumn get path => text()();
  TextColumn get kind => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Clients extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Appointments extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get time => dateTime()();
  IntColumn get clientId =>
      integer().nullable().references(
        Clients,
        #id,
        onDelete: KeyAction.setNull,
      )();
  TextColumn get clientName => text()();
  TextColumn get clientPhone => text().nullable()();
  TextColumn get category => text().nullable()();
  RealColumn get price => real().nullable()();
  TextColumn get note => text().nullable()();

  @override
  List<Index> get indexes => [];
}

class SettingsEntries extends Table {
  IntColumn get id => integer()();
  BoolColumn get showPhotoPreview =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get showIncomePreview =>
      boolean().withDefault(const Constant(true))();
  TextColumn get calendarViewMode =>
      text().withDefault(const Constant('detailed'))();

  @override
  Set<Column> get primaryKey => {id};
}

class Categories extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class Portfolios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class PortfolioItems extends Table {
  IntColumn get portfolioId =>
      integer().references(Portfolios, #id, onDelete: KeyAction.cascade)();
  IntColumn get photoId =>
      integer().references(WorkPhotos, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {portfolioId, photoId};
}
