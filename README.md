# TindaKo

An offline-first Android app for Filipino sari-sari stores, designed for store
attendants aged 50+: large text, big buttons and Filipino labels.

> **Day 1 prototype.** It works offline on one phone. It includes the price
> lookup and settings, a local database and a sync-ready outbox. It has **no
> backend, no cloud sync, no login and no backup**. Do not use it for a real
> store's records yet.

## Repository layout

```text
mobile/   Flutter app (Android)
docs/     Plans, architecture, manual test checklist, daily summaries
```

See [docs/architecture.md](docs/architecture.md) for the design and
[docs/day-01-summary.md](docs/day-01-summary.md) for what was built and verified.

## Prerequisites

- Flutter stable (Day 1 used 3.50.1, Dart 3.14.0)
- Android SDK with an emulator or a physical phone (USB debugging on)
- JDK 17

Check with:

```powershell
flutter doctor -v
flutter devices
```

Chrome and Visual Studio are **not** needed for Android.

## Setup

```powershell
cd mobile
flutter pub get
```

Generated code (Drift `*.g.dart` and the `lib/l10n/app_localizations*.dart`
files) is committed. Regenerate it after changing tables or ARB files:

```powershell
dart run build_runner build --delete-conflicting-outputs   # Drift
flutter gen-l10n                                            # Localization
```

## Run

```powershell
cd mobile
flutter run            # debug build -> demo database with sample products
```

## Test

```powershell
cd mobile
dart format lib test integration_test
flutter analyze
flutter test
flutter test integration_test -d <device-id>   # needs an emulator or phone
```

## Build and install a debug APK

```powershell
cd mobile
flutter build apk --debug
Get-FileHash build\app\outputs\flutter-apk\app-debug.apk -Algorithm SHA256
adb devices
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

With several devices attached, use `adb -s <serial> install -r ...`. The debug
APK is for testing only. Release signing and Play Store distribution are
deferred.

## Demo data isolation

| Build | Database file | Sample data |
|---|---|---|
| `flutter run` / debug APK | `tindako_demo.sqlite` | Yes. Illustrative prices, with a **DEMO MODE** banner |
| debug + `--dart-define=TINDAKO_DEMO=false` | `tindako.sqlite` | No |
| profile / release | `tindako.sqlite` | Never |

Demo products are never written to the sync outbox. A demo database cannot be
opened as a real store, and the reverse is also refused.

## ⚠ Data-loss risk

All data is stored **only on the phone**, in the app's private storage.
There is no backup, export or cloud sync yet.

- **Uninstalling the app or clearing its storage deletes everything.**
- If `adb install` reports a signature mismatch, **do not uninstall** to work
  around it without first backing up and getting approval.
- Verified backup/restore is planned before any real store use.

## Troubleshooting

| Problem | Fix |
|---|---|
| `flutter devices` shows no Android device | Start the emulator with `flutter emulators --launch <id>`, or enable USB debugging on the phone |
| Code-generation errors after editing tables | `dart run build_runner build --delete-conflicting-outputs` |
| Missing `AppLocalizations` | `flutter gen-l10n` |
| "Flutter failed to delete file … sqlite3.dll" | A previous `flutter test` process is still running; end it, then rerun |
| Windows "An Application Control policy has blocked this file" | Windows Smart App Control is blocking a locally built binary. Do not turn the protection off to work around it; see the Day 1 summary |
