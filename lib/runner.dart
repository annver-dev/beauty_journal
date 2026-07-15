import 'package:flutter/material.dart';
import 'package:focus/data/datasources/local/app_database.dart';
import 'package:focus/data/datasources/local/drift_settings_datasource.dart';
import 'package:focus/features/app/app.dart';
import 'package:focus/features/shop/services/rustore_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> run() async {
  final db = AppDatabase();
  final settingsDatasource = DriftSettingsDatasource(db);
  // Settings are loaded to ensure default settings exist in DB if needed,
  // but onboarding status is now handled via SharedPreferences
  await settingsDatasource.loadSettings();

  final prefs = await SharedPreferences.getInstance();

  runApp(App(db: db, prefs: prefs));
}
