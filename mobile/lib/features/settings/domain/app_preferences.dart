import '../../../core/database/app_database.dart';

enum AppLanguage {
  filipino('fil'),
  english('en');

  const AppLanguage(this.code);
  final String code;

  static AppLanguage fromCode(String code) => AppLanguage.values.firstWhere(
    (l) => l.code == code,
    orElse: () => AppLanguage.filipino,
  );
}

/// Extra scaling on top of the phone's own font-size setting. It never
/// replaces or reduces the system accessibility setting.
enum TextSizePreference {
  normal('normal', 1.0),
  large('large', 1.15),
  extraLarge('extraLarge', 1.3);

  const TextSizePreference(this.code, this.factor);
  final String code;
  final double factor;

  static TextSizePreference fromCode(String code) =>
      TextSizePreference.values.firstWhere(
        (t) => t.code == code,
        orElse: () => TextSizePreference.normal,
      );
}

/// Presentation preference only. Owner mode shows extra product details.
/// It is not a login and grants no permissions.
enum DisplayMode {
  simple('simple'),
  owner('owner');

  const DisplayMode(this.code);
  final String code;

  static DisplayMode fromCode(String code) => DisplayMode.values.firstWhere(
    (m) => m.code == code,
    orElse: () => DisplayMode.simple,
  );
}

class AppPreferences {
  const AppPreferences({
    this.language = AppLanguage.filipino,
    this.textSize = TextSizePreference.normal,
    this.mode = DisplayMode.simple,
    this.scanSound = true,
    this.scanVolume = 80,
    this.scanVibration = true,
  });

  factory AppPreferences.fromRow(AppSettingsRow row) => AppPreferences(
    language: AppLanguage.fromCode(row.locale),
    textSize: TextSizePreference.fromCode(row.textSizePreference),
    mode: DisplayMode.fromCode(row.selectedMode),
    scanSound: row.scanSoundEnabled,
    scanVolume: row.scanVolume,
    scanVibration: row.scanVibrationEnabled,
  );

  final AppLanguage language;
  final TextSizePreference textSize;
  final DisplayMode mode;

  /// Scanner feedback: beep on/off, beep volume 0–100, vibration on/off.
  final bool scanSound;
  final int scanVolume;
  final bool scanVibration;
}
