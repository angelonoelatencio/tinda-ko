# TindaKo

An offline-first Android app for Filipino sari-sari stores, designed for store
attendants aged 50+: large text, big buttons and Filipino labels.

> **Day 5 build (Palista and Pautang; not yet committed).** It works offline
> on one phone. It includes:
>
> - **Palista (customer credit, Day 5)**: a customer list with search and
>   filters, credit sales ("Utang") with an optional payment now, credit
>   limits and usual time to pay, debt payments in cash or confirmed GCash
>   with change (oldest debt first), and per-customer history with a running
>   balance. Owner mode adds opening debt from the old notebook,
>   corrections and undo. A returned credit sale gives back only the money
>   actually paid and cancels the unpaid debt;
> - **Magbenta (point of sale)**: continuous full-screen scan-to-cart (each
>   item beeps once; a held item is not added twice), search and favorites,
>   a cart that survives restarts, services and add-ons, refundable bottle
>   deposits, **cash** with change and **manually confirmed GCash**, and a
>   store receipt summary (not an official BIR receipt);
> - **Mga Benta (sales)**: history by receipt, item, date and payment,
>   daily totals (net sales, cash and GCash, deposits held), deposit
>   refunds, full sale reversals (**Bawiin**) and, when stock has moved
>   since, a full **Ibalik ang Binili** (Return Sale) with an explicit
>   back-to-stock choice; a read-only **Suriin ang mga Benta** (Review
>   Sales) by day; and, in owner mode, **Panimulang Deposito** (bottle
>   deposits customers paid before TindaKo) with refunds and corrections;
> - **Imbentaryo (inventory)**: opening stock, stock in by barcode scan or
>   list, stock counts, adjustments (damaged, expired and more), repacking
>   bulk into packs, empty-bottle exchange, service supplies, low-stock
>   status, stock history with undo, and an owner-mode inventory value with
>   weighted average cost; an **I-set ang Stock** queue of tracked
>   products that cannot be sold yet (also reachable from the POS);
> - a big **Scan Barcode** button on Home: full-screen offline camera scanning with a
>   beep for a known item, a double beep for an unknown one, and registering
>   or linking new barcodes (sound, volume, vibration and test sounds in Settings);
> - the price lookup;
> - product, service and category management: sizes, prices, costs, photos,
>   units, add-ons, packaging charges and bottle deposits; product codes
>   (`TK-000001`) are generated automatically and shown only to the owner;
> - a price preview;
> - favorites;
> - Cash In / Cash Out fee settings;
> - an exact pricing calculator;
> - first-run store setup and settings;
> - a manual backup and restore;
> - a local database and a sync-ready outbox.
>
> It has **no backend, no cloud sync and no login**, and it never connects to
> GCash: a GCash payment is recorded only after the attendant checks the
> GCash app. There is no wallet or balance management, and GCash
> cash-in/out transactions (Day 6) are not built.

## Repository layout

```text
mobile/   Flutter app (Android)
docs/     Plans, architecture, manual test checklist, daily summaries
```

See [docs/architecture.md](docs/architecture.md) for the design and
[docs/day-01-summary.md](docs/day-01-summary.md) and
[docs/day-02-summary.md](docs/day-02-summary.md) and
[docs/day-03-summary.md](docs/day-03-summary.md) and
[docs/day-04-summary.md](docs/day-04-summary.md) for what was built and verified.
The manual phone checks are in
[docs/day-02-manual-test-checklist.md](docs/day-02-manual-test-checklist.md) and
[docs/day-03-manual-test-checklist.md](docs/day-03-manual-test-checklist.md) and
[docs/day-04-manual-test-checklist.md](docs/day-04-manual-test-checklist.md).

## Prerequisites

- Flutter stable (Days 1–3 used 3.50.1, Dart 3.14.0)
- Android SDK with an emulator or a physical phone (USB debugging on)
- JDK 17

Check with:

```powershell
flutter doctor -v
flutter devices
```

Chrome and Visual Studio are **not** needed for Android.

Barcode scanning uses `mobile_scanner` with the **bundled** ML Kit model. It
works without internet or Google Play services, and it needs the camera
permission only. Automated tests use a fake camera, so test real scans on a
phone with the [manual checklist](docs/day-02-manual-test-checklist.md).

## Setup

```powershell
cd mobile
flutter pub get
```

Generated code (Drift `*.g.dart` and the `lib/l10n/app_localizations*.dart`
files) is committed. Regenerate it after changing tables or ARB files:

```powershell
dart run build_runner build --delete-conflicting-outputs   # Drift
dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/   # after a schema change
dart run drift_dev schema generate drift_schemas/ test/generated_migrations/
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
flutter test --timeout 90s                    # includes the catalog, inventory, sales and palista performance checks
flutter test --exclude-tags performance     # skip it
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

## ⚠ Data-loss risk and backups

All data is stored **only on the phone**, in the app's private storage. There
is no cloud sync.

- **Uninstalling the app or clearing its storage deletes everything** that
  was not backed up.
- Make backups in **Settings → Backup → Make a backup**. The phone asks where
  to save the `.zip` file; keep a copy **off the phone** (for example on a
  computer). The file is **not encrypted** and contains private store data,
  including customer names, phones, notes and what each customer owes.
- **Restore from backup** replaces all data in the app with the backup, after
  a confirmation and an automatic safety copy of the current data (the last
  two are kept inside app storage). Only backups of the same store and the
  same profile (demo or real) can be restored.
- App updates install over the existing data. The database is migrated in
  place (schema v1 → … → v8) without dropping anything; existing
  products start as "not counted yet" (no stock is invented), and the
  Day 5 upgrade creates no customers or debts; see
  [docs/architecture.md](docs/architecture.md).
- If `adb install` reports a signature mismatch, **do not uninstall** to work
  around it without first making and copying a backup.

## Troubleshooting

| Problem | Fix |
|---|---|
| `flutter devices` shows no Android device | Start the emulator with `flutter emulators --launch <id>`, or enable USB debugging on the phone |
| Code-generation errors after editing tables | `dart run build_runner build --delete-conflicting-outputs` |
| Missing `AppLocalizations` | `flutter gen-l10n` |
| Scanner shows "Hindi magamit ng TindaKo ang camera" | Allow the camera for TindaKo in the phone's Settings → Apps, or type the barcode |
| "Flutter failed to delete file … sqlite3.dll" | A previous `flutter test` process is still running; end it, then rerun |
| Windows "An Application Control policy has blocked this file" | Windows Smart App Control is blocking a locally built binary. Do not turn the protection off to work around it; see the Day 1 summary |
