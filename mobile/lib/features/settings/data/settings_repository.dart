import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/app_preferences.dart';

/// Reads and writes local presentation preferences for the local store.
class SettingsRepository {
  SettingsRepository(this._db, this._storeId);

  final AppDatabase _db;
  final String _storeId;

  SimpleSelectStatement<$AppSettingsTable, AppSettingsRow> get _query =>
      _db.select(_db.appSettings)..where((s) => s.storeId.equals(_storeId));

  Stream<AppPreferences> watch() =>
      _query.watchSingle().map(AppPreferences.fromRow);

  Future<AppPreferences> load() async =>
      AppPreferences.fromRow(await _query.getSingle());

  Future<void> setLocale(AppLanguage language) =>
      _update(AppSettingsCompanion(locale: Value(language.code)));

  Future<void> setTextSize(TextSizePreference size) =>
      _update(AppSettingsCompanion(textSizePreference: Value(size.code)));

  Future<void> setMode(DisplayMode mode) =>
      _update(AppSettingsCompanion(selectedMode: Value(mode.code)));

  Future<void> setScanSound(bool enabled) =>
      _update(AppSettingsCompanion(scanSoundEnabled: Value(enabled)));

  /// Clamped to 0–100.
  Future<void> setScanVolume(int volume) =>
      _update(AppSettingsCompanion(scanVolume: Value(volume.clamp(0, 100))));

  Future<void> setScanVibration(bool enabled) =>
      _update(AppSettingsCompanion(scanVibrationEnabled: Value(enabled)));

  Future<void> _update(AppSettingsCompanion changes) async {
    await (_db.update(
      _db.appSettings,
    )..where((s) => s.storeId.equals(_storeId))).write(changes);
  }
}
