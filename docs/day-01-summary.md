# TindaKo — Day 1 Summary

**Plan followed:** `docs/TindaKo_v2_Day_01_AI_Implementation_Plan.md` (it replaces
the earlier backend-scoped Day 1 plan).
**Date:** 2026-12-11
**Status:** Day 1 is implemented. Automated checks pass, and the app was
smoke-tested on an Android emulator. Not yet done: a physical phone, TalkBack,
and attendant usability testing (see §6). **Nothing has been committed.**

---

## 1. Checklist (acceptance criteria)

| Criterion | Status | Evidence |
|---|---|---|
| Flutter project builds on Android; dependencies resolved and lockfile present | ✅ Done | `flutter build apk --debug` succeeded; `mobile/pubspec.lock` exists (not committed; commit not yet authorized) |
| App launches without internet or server configuration | ✅ Done | Launched on emulator with airplane mode on and Wi-Fi off. Main manifest has no INTERNET permission |
| SQLite file persists across restart; schema version and migration strategy documented | ✅ Done | Force-stop and relaunch kept preferences and catalog (emulator). File-reopen tests pass. See `docs/architecture.md` |
| Lookup by optional barcode, name, alias and SKU; cooking oil variants show distinct prices | ✅ Done | Repository, widget and integration tests; emulator screenshot showed ₱10.00 / ₱23.00 / ₱45.00 |
| Filipino default, English switching persists; large controls; no overflow in tested layouts | ✅ Done | Widget tests at 320dp and 200% text; emulator relaunch kept English and Extra large |
| Placeholder modules clearly marked; no misleading sales or inventory data | ✅ Done | "Hindi pa available" on tiles and pages; no ₱ values on placeholders (tested); "stock tracking not available" shown in details |
| UUID store/device identity and transactional outbox tests pass | ✅ Done | See §4 |
| Demo data isolated from future real records | ✅ Done | Separate DB file plus `is_demo` guard; seeder and repository guards tested |
| Formatting, analyzer and automated tests pass | ✅ Done | `dart format` 0 changed · `flutter analyze` no issues · `flutter test` 50/50 |
| Debug APK at verified path; installation and airplane-mode checks recorded | ✅ Emulator · ⛔ Physical phone blocked | No physical device was connected |
| README, architecture notes, manual checklist and Day 1 summary | ✅ Done | `README.md`, `docs/architecture.md`, `docs/manual-test-checklist.md`, this file |
| No backend, Docker, cloud SDK or hosting introduced | ✅ Done | See §7 about the v1 backend that was set aside |

## 2. Environment (actual)

| Tool | Version |
|---|---|
| OS | Windows 11 Home 10.0.26300 |
| Flutter | 3.50.1 stable (framework ae9b586f34) |
| Dart | 3.14.0 |
| Android SDK | platform android-37.0, build-tools 36.0.0, emulator 37.3.10 |
| JDK | Temurin 17.0.21.1 |
| Gradle / AGP / Kotlin (from `flutter create`, unchanged) | 9.5.0 / 9.3.1 / 2.4.20 |
| Git | 2.56.0 |
| Test device | Emulator `Medium_Phone_API_37.0` (emulator-5554), 1080×2400 |
| `flutter doctor` | Android ✅. Chrome and Visual Studio missing; neither is needed for Android |

### Resolved packages (`pubspec.lock`)

| Package | Version | | Package | Version |
|---|---|---|---|---|
| flutter_riverpod / riverpod | 3.5.0 | | drift / drift_dev | 2.36.0 |
| go_router | 18.2.0 | | drift_flutter | 0.3.1 |
| uuid | 4.7.0 | | sqlite3 (transitive) | 3.9.3 |
| intl | 0.20.3 | | build_runner | 2.17.1 |
| material_ui | 1.13.0 | | package_info_plus | 10.2.2 |
| flutter_lints | 6.0.0 | | flutter_localizations, integration_test | SDK |

No SDK, Gradle, AGP or Kotlin versions were changed.

## 3. Files created or modified

**Modified (root):** `.gitignore` (rewritten for Flutter/Android with secrets,
local databases and build outputs ignored; `pubspec.lock` is no longer ignored)
and `README.md`.

**Created:**

```text
docs/architecture.md
docs/manual-test-checklist.md
docs/day-01-summary.md
mobile/                                  (flutter create --platforms=android --org com.tindako)
  pubspec.yaml, pubspec.lock, l10n.yaml, analysis_options.yaml
  android/app/src/main/AndroidManifest.xml   (label "TindaKo")
  lib/main.dart, lib/app.dart
  lib/core/database/{tables,app_database,app_database.g,database_profile}.dart
  lib/core/identity/local_identity.dart
  lib/core/money/centavos.dart
  lib/core/sync/outbox_writer.dart
  lib/core/routing/{app_router,app_module}.dart
  lib/core/theme/app_theme.dart
  lib/core/widgets/{module_tile,status_banner}.dart
  lib/core/providers.dart
  lib/features/dashboard/presentation/home_screen.dart
  lib/features/products/domain/product_models.dart
  lib/features/products/data/{product_repository,demo_catalog}.dart
  lib/features/products/presentation/{price_list_screen,product_detail_drawer,price_providers}.dart
  lib/features/settings/domain/app_preferences.dart
  lib/features/settings/data/settings_repository.dart
  lib/features/settings/presentation/{settings_screen,settings_providers}.dart
  lib/features/placeholders/presentation/coming_soon_screen.dart
  lib/l10n/{app_en,app_fil}.arb + generated app_localizations*.dart
  test/support/{test_database,pump_app}.dart
  test/core/money/centavos_test.dart
  test/core/database/identity_and_settings_test.dart
  test/features/products/product_repository_test.dart
  test/widgets/{app_navigation,price_lookup,settings_and_accessibility}_test.dart
  integration_test/app_test.dart
```

## 4. Key decisions

- **Flutter 3.50 moved Material into `package:material_ui`.** All widgets
  import it. The `flutter gen-l10n` generated delegate list still points at
  the deprecated framework Material localizations, which `material_ui`
  widgets don't read (this caused "No MaterialLocalizations found" for
  `fil`). `app.dart` therefore uses `AppLocalizations.delegate` plus
  `GlobalMaterialLocalizations.delegates` from `material_ui`. The generated
  `lib/l10n/app_localizations*.dart` files are excluded from the analyzer.
- **Schema v1, explicit migrations only.** `onUpgrade` throws. There is no
  destructive fallback.
- **A store-consistent variant foreign key.** A composite key
  `(product_id, store_id) → products(id, store_id)` means a variant can never
  belong to a different store than its product (tested).
- **Barcode uniqueness** uses a partial unique index (`WHERE barcode IS NOT
  NULL`), and blanks are normalized to `NULL`.
- **SKU** is trimmed and upper-cased, so uniqueness is case-insensitive.
- **Demo isolation.** Debug builds use `tindako_demo.sqlite`; release builds
  use `tindako.sqlite` and never seed it. Guards in identity, seeder and
  repository; the demo seed writes no outbox rows.
- **Text size.** The in-app preference multiplies the phone's font scale
  (×1.0, ×1.15, ×1.3). It is applied only when it isn't ×1.0, so the system
  scaler is otherwise untouched.
- **Price list layout** follows the project's CRUD-screen skill: the list is
  the landing view, with only a search field and results; each product has a
  ⋮ menu containing "View details"; details open in an end drawer, in its own
  file. Create, edit and delete are Day 2 work.
- **Owner/Simple mode** only shows or hides SKU on the price list. It is
  labeled "display preference only, not a password or lock".

## 5. Commands executed and results

All commands ran from `mobile/` unless noted otherwise.

| Command | Result |
|---|---|
| `flutter --version`, `flutter doctor -v`, `flutter devices`, `java -version`, `git --version` | Recorded in §2 |
| `dart run build_runner build --delete-conflicting-outputs` | Succeeded (generated `app_database.g.dart`) |
| `flutter gen-l10n` | Succeeded |
| `dart format lib test integration_test` | `Formatted 39 files (0 changed)` |
| `flutter analyze` | `No issues found!` |
| `flutter test --timeout 90s` | **`+50: All tests passed!`** (31 unit/database, 19 widget) |
| `flutter test integration_test -d emulator-5554` (airplane mode on) | 1st run: failed to load. `WebSocketChannelException … Connection closed before full header was received` (VM-service connection; the app did not crash in logcat). **2nd run: `+1: All tests passed!`** |
| `flutter build apk --debug` | `√ Built build\app\outputs\flutter-apk\app-debug.apk` |
| `adb -s emulator-5554 install -r …app-debug.apk` | `Success` |

### Automated test coverage (plan §11)

- **Money:** 1250 → ₱12.50; two decimals; thousands grouping; negative price rejected.
- **Identity:** UUID v4 store and device IDs persist across file reopen;
  initialization is idempotent; a real database cannot be opened as demo;
  foreign keys are on.
- **Constraints:** several products with no barcode are allowed (blanks
  become NULL); duplicate barcode and duplicate SKU (case-insensitive) are
  rejected; CHECK constraints hold; a variant can't cross stores.
- **Search:** alias, name, SKU and barcode; case and whitespace; no results;
  LIKE wildcards treated literally; soft-deleted products and variants
  excluded; store isolation; cooking oil returns three variants with correct
  prices.
- **Outbox:** product and variant rows commit together with three pending
  outbox rows; an outbox failure rolls everything back; a duplicate-SKU
  failure leaves no outbox row; a real store cannot skip the outbox.
- **Demo:** seeding twice inserts nothing new and writes no outbox rows;
  seeding a real store is refused.
- **Preferences:** locale, text size and mode survive a file-database reopen.
- **Widgets:** six labeled tiles (Filipino); Prices and Settings navigation;
  Android back; five coming-soon pages with a Bumalik button and no ₱ values;
  variant prices and semantics label (`250 mL, ₱23.00`); clear and no-results
  states; detail drawer via the ⋮ menu; Filipino/English switching (and
  persistence); text-size scaling; owner view; **no overflow at 320dp ×
  200% text** on home, prices, the detail drawer, settings and coming-soon;
  Flutter's `androidTapTargetGuideline`, `labeledTapTargetGuideline` and
  `textContrastGuideline` on home, prices and settings.

### Bugs found by the tests and fixed

1. At 320dp and 200% text, the app bar's "Mga Setting" text button
   overflowed by 158px. It is now an icon button with a spoken tooltip when
   space is tight.
2. The ⋮ → "View details" drawer did not open, because the drawer was
   attached in the same frame it was opened. It now opens after the rebuild.
3. A test-harness deadlock: closing Drift inside `runAsync` hung widget
   tests. Fixed with `DatabaseConnection(closeStreamsSynchronously: true)`
   and no `runAsync`.

## 6. APK and device testing

| Item | Value |
|---|---|
| Path | `mobile\build\app\outputs\flutter-apk\app-debug.apk` |
| Size | 249,494,598 bytes (debug build; includes JIT/debug artifacts for all ABIs) |
| SHA256 | `08AB22CD4E7B8A35CCA2B58CA4BE7409252B1C0C1A2DD18A983A7CE5F44E8934` |

The APK is a build output and is git-ignored. The hash applies only to this
local build.

**Emulator smoke test** (manual checklist numbering):

| # | Step | Result |
|---|---|---|
| 1 | Install and launch: home, greeting, offline banner, DEMO banner, six tiles | ✅ Pass (screenshot reviewed) |
| 2 | Airplane mode on, Wi-Fi off | ✅ Pass (app fully functional) |
| 3 | Search "mantika" → ₱10.00 / ₱23.00 / ₱45.00 | ✅ Pass (screenshot reviewed) |
| 5–7 | Bigas, SKU, barcode, unknown | ✅ Covered by the integration test on the emulator plus widget tests; not done by hand |
| 9–10, 12 | English and Extra large, then force-stop and relaunch | ✅ Pass: relaunched in English with larger text and one-column tiles |
| 11 | Android system font size at maximum | ⚠ Not run on device (simulated at 200% in widget tests) |
| 15 | TalkBack | ⛔ Not run |
| 16 | Attendant usability (target: under 10 s) | ⛔ Not run; needs the real user |
| — | Physical phone install | ⛔ Blocked: no phone connected |

The emulator's airplane mode and Wi-Fi were restored afterwards. Its demo
database is still set to English and Extra large text.

## 7. Known issues and limitations

- **v1 backend set aside.** Before the v2 plan arrived, I had scaffolded a
  .NET 10 backend and Docker Compose files for the v1 plan. To follow v2 ("no
  backend, Docker…") I moved them out of the repository, without deleting
  them, to
  `C:\Users\noela\AppData\Local\Temp\claude\s\089215958377\scratchpad\v1-backend-archive\`.
  That is a temporary folder; copy it somewhere durable if you want to keep
  it. Notes from that work:
  - Docker Desktop is not installed.
  - A native PostgreSQL 18 service is running on port 5432.
  - **Windows Smart App Control is on** and sometimes blocked locally built
    .NET binaries ("An Application Control policy has blocked this file").
    It was left enabled; this matters when the backend returns.
- Search case-folding is ASCII-only (SQLite `lower()`). An accented capital
  such as `Ñ` matches only with the same case.
- A product with no active variant doesn't appear in price lookup, because it
  has no price.
- No backup, export or sync. **Uninstalling the app or clearing its storage
  deletes all data.** Not for real store use yet.
- The ⋮ menu button is 48dp. That meets the minimum, but it's a small target
  for older users; consider tapping the card to open details (Day 8
  accessibility pass).
- The first integration run hit a VM-service connection error; the second
  passed. Treat it as possibly flaky on this emulator.
- `flutter test` on Windows loads a bundled `sqlite3.dll`. Leftover
  `flutter_tester` processes can lock it ("failed to delete … sqlite3.dll").
- The app ID `com.tindako.tindako` has not been checked for availability on
  Play Store.
- Debug APK only. Release signing is deferred.

## 8. Git status and proposed commit (not executed)

`git status` shows ` M .gitignore`, ` M README.md`, `?? docs/` and `?? mobile/`.
No `.env` files, keystores, `*.sqlite`/`*.db` files, APKs or
`local.properties` would be added; build folders and generated plugin files are
ignored. Proposed commit (to be done only with your approval):

```text
feat: Day 1 offline TindaKo Android prototype

Flutter app with Drift SQLite (schema v1), UUID store/device identity,
transactional sync outbox, barcode-optional price lookup, Filipino/English
localization, accessible Material 3 UI, demo-data isolation, docs and tests.
```

Nothing has been pushed, and no remote was changed.

## 9. Recommended next steps (Day 2)

1. **Real product CRUD**, following the CRUD-screen skill: the list stays the
   landing page; create/edit in a drawer; details in a drawer; delete is a
   soft delete with an outbox `delete` and a tombstone. All actions sit in
   the ⋮ menu.
2. Add an `updateProduct` path with a `version` increment and outbox
   `update`, in the same transaction pattern.
3. Optional barcode entry (text first; camera later) and unit variants.
4. A markup calculator in integer centavos with explicit rounding rules.
5. Store-name setup for the real (non-demo) database on first release-mode
   launch.
6. Run the full manual checklist on a physical phone with TalkBack, and do
   the attendant usability session.
7. Before any real store use: verified backup/restore (Day 9 in the plan).
