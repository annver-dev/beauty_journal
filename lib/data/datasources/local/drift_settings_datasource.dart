import 'package:drift/drift.dart';
import 'package:focus/data/datasources/local/app_database.dart';
import 'package:focus/data/models/settings_model.dart';
import 'package:focus/domain/repositories/settings_db.dart';

class DriftSettingsDatasource implements SettingsLocalDatasource {
  DriftSettingsDatasource(this._db);

  final AppDatabase _db;

  static const int _settingsRowId = 1;
  static final SettingsModel _defaultSettings = SettingsModel(
    showPhotoPreview: true,
    showIncomePreview: true,
    calendarViewMode: 'detailed',
  );

  @override
  Future<SettingsModel> loadSettings() async {
    final entry =
        await (_db.select(_db.settingsEntries)
          ..where((tbl) => tbl.id.equals(_settingsRowId))).getSingleOrNull();

    if (entry == null) {
      await saveSettings(_defaultSettings);
      return _defaultSettings;
    }

    return SettingsModel(
      showPhotoPreview: entry.showPhotoPreview,
      showIncomePreview: entry.showIncomePreview,
      calendarViewMode: entry.calendarViewMode,
    );
  }

  @override
  Future<void> saveSettings(SettingsModel model) async {
    final companion = SettingsEntriesCompanion(
      id: const Value(_settingsRowId),
      showPhotoPreview: Value(model.showPhotoPreview),
      showIncomePreview: Value(model.showIncomePreview),
      calendarViewMode: Value(model.calendarViewMode),
    );

    final rowsUpdated = await (_db.update(_db.settingsEntries)
      ..where((tbl) => tbl.id.equals(_settingsRowId))).write(companion);

    if (rowsUpdated == 0) {
      await _db
          .into(_db.settingsEntries)
          .insert(companion, mode: InsertMode.insertOrReplace);
    }
  }
}
