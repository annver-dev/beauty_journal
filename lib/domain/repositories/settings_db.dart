import 'package:focus/data/models/settings_model.dart';

abstract class SettingsLocalDatasource {
  Future<SettingsModel> loadSettings();
  Future<void> saveSettings(SettingsModel model);
}
