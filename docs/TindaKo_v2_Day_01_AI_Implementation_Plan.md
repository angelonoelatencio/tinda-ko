# TindaKo v2 — Day 1 AI Implementation Plan

**Target:** Android offline prototype | **Timebox:** 8.5 hours (estimate) | **Status:** Implementation instructions, not completed work

## 1. Mission and scope

Build an installable Flutter application for a Filipino sari-sari store, optimized for a store attendant aged 50+. Day 1 must deliver a working offline home screen, persistent product price lookup, bilingual settings and a database foundation that can later synchronize with a cloud API. The owner and attendant initially share one Android device. Use synthetic products only for testing; do not represent sample sales as real records.

### In scope
- Flutter/Dart, Material 3, Riverpod, GoRouter, SQLite via Drift.
- Filipino (default) and English, Philippine peso formatting, accessible controls.
- Local store/device identity, product/variant records, settings, outbox foundation.
- Search by product name, alias, SKU and optional barcode text; no camera required today.
- Debug-only sample catalog, persistent local data, navigation and debug APK.
- Unit, widget and database integration tests; physical Android smoke test when available.

### Explicitly out of scope
.NET, Node.js, PostgreSQL, Docker, Firebase, cloud hosting, API calls, authentication server, actual sync transport, remote monitoring, camera scanning, complete product CRUD, POS checkout, inventory movements, repacking, pautang ledger, payments, financial reports, production backup/restore and release signing. Reserve navigation for these features but clearly label them as unavailable. No production store use until backup/restore and transaction modules are validated.

## 2. Instructions to the AI coding agent

Act as a senior Flutter engineer. Inspect the existing repository and environment before editing. If the old Day 1 plan exists, this revision supersedes its backend scope. Preserve unrelated work and never delete existing databases or reset Git history. Do not install system-wide tools, change global configuration, publish a repository, or expose secrets without approval. Use Windows PowerShell commands by default. Resolve dependencies against the installed Flutter/Dart SDK; do not blindly upgrade SDKs, Gradle or Android plugins. Pin resolved dependencies in pubspec.lock. Work sequentially, maintain a checklist, and run checks after each milestone. If blocked, record the exact command, error and proposed fix; do not claim a test passed without execution. Do not fabricate APKs or use mock data as production data. Prefer simple, testable code over speculative abstractions.

## 3. Timeboxed execution

| Task | Minutes |
|---|---:|
| Environment verification | 30 |
| Git and Flutter initialization | 30 |
| Feature structure and dependencies | 30 |
| Drift database and repositories | 90 |
| Accessible theme | 60 |
| Localization | 45 |
| Navigation and dashboard | 60 |
| Sync-ready foundation | 45 |
| Sample catalog and price lookup | 60 |
| Tests, APK and handover | 60 |
| **Total** | **510** |

If time runs short, prioritize persistent price lookup, accessibility and a working APK over cosmetic polish. Document deferred items.

## 4. Environment and project setup

Run and record results:

```powershell
flutter --version
dart --version
flutter doctor -v
flutter devices
java -version
git --version
```

Use an existing compatible Flutter stable SDK and Android toolchain. If Android licenses are missing, request permission before accepting them. Chrome and Visual Studio are not required for Android. Inspect existing files with `Get-ChildItem -Force` and `git status` if applicable.

For a new repository only, from its parent directory:

```powershell
mkdir TindaKo
cd TindaKo
git init
flutter create --platforms=android --org com.tindako --project-name tindako mobile
cd mobile
```

The proposed application ID is `com.tindako.tindako`; confirm availability before public release and keep it stable across test upgrades. If an existing Flutter project is present, reuse it rather than generating over it.

```powershell
flutter pub add flutter_riverpod go_router drift drift_flutter uuid intl
flutter pub add --dev drift_dev build_runner
```

Add `flutter_localizations` as an SDK dependency in pubspec.yaml and enable `flutter: generate: true`. Resolve intl against the SDK constraints if needed. Add `integration_test` as an SDK dev dependency. Choose compatible package versions; consult installed package documentation when APIs differ. No network client or cloud SDK is required. Dependency downloads require internet during development, not during app operation.

## 5. Repository structure

```text
TindaKo/
  mobile/
    android/
    lib/
      main.dart
      app.dart
      core/
        database/        # Drift tables, migrations, DAOs
        identity/        # local store/device identity
        money/           # integer centavos and formatting
        routing/
        theme/
        sync/            # local outbox contracts only
        widgets/
      l10n/              # ARB files and generated localization
      features/
        dashboard/
        products/        # domain, data, presentation
        settings/
        placeholders/
    test/
    integration_test/
    pubspec.yaml
  docs/
    architecture.md
    day-01-summary.md
    manual-test-checklist.md
  README.md
  .gitignore
```

Use Riverpod providers for database lifetime, repositories, locale and search state. Keep widgets free of direct SQL. Use repository interfaces only where useful for testability and future remote integration. Dispose database instances correctly. Do not create empty backend projects.

## 6. Local database contract

Use Drift with a persistent SQLite file in the app-private data directory. Enable foreign keys on each connection. Schema version starts at 1; implement explicit migration strategy and never use destructive migration fallback. Use UUID strings for IDs, UTC epoch milliseconds for timestamps, integer centavos for money and integer base quantities for count, grams or milliliters. Display dates in Asia/Manila for future reporting; no reports implemented today.

| Table | Minimum fields |
|---|---|
| Stores | id, name, createdAtUtc |
| Devices | id, storeId, createdAtUtc |
| AppSettings | storeId, locale, textSizePreference, selectedMode |
| Products | id, storeId, name, alias, sku, category, baseUnit, createdAtUtc, updatedAtUtc, version, deletedAtUtc nullable |
| ProductVariants | id, storeId, productId, label, baseQuantity, sellingPriceCentavos, barcode nullable, createdAtUtc, updatedAtUtc, version, deletedAtUtc nullable |
| SyncOutbox | operationId, storeId, deviceId, entityType, entityId, operationType, payloadJson, payloadVersion, createdAtUtc, status, retryCount, lastError nullable |

Constraints: positive baseQuantity; nonnegative prices; unique SKU within store; unique non-null barcode within store if used; normalize empty barcodes to null. Enforce store consistency in repository and foreign-key design. Index storeId, productId and lookup fields. Use version >= 1. Settings and device identity are local-only in Day 1. Initialize one store and device atomically, once; preserve IDs across restarts and updates. Do not collect personal customer data yet.

Do not add a stock balance to product variants merely to show inventory: future stock must derive from a movement ledger. Day 1 price lookup should say stock tracking is not available, not invent quantities. Purchase costs and weighted average costing are deferred; future fractional unit costs must use exact scaled arithmetic or rational quantities with explicit rounding.

### Repository contract

Provide a `ProductRepository` with a reactive search method returning product/variant price views and a minimal transactional write method for tests and debug seeding. Search case-insensitively across name, alias, SKU and barcode, scoped to the local store; exclude soft-deleted rows. Trim input and escape SQL wildcard characters when using LIKE. Use bound parameters. Show all active variants for a matching product; distinguish bottle sizes clearly. Use stable sorting by name and variant quantity. Empty search returns the catalog; empty results show a helpful localized message.

Generate code and validate:

```powershell
dart run build_runner build --delete-conflicting-outputs
flutter analyze
```

Only use the generator's delete-conflicting-outputs flag for generated files, after inspecting existing work.

## 7. Future synchronization readiness

Implement a local outbox writer and a transactional repository mutation path. For each syncable write, persist the business record and outbox operation in the same Drift transaction. Use a unique operation UUID, entity UUID, store/device identity, operation type, payload schema version and UTC timestamp. Use pending status; no fake server acknowledgments or retry worker. Roll back both writes if either fails. Seed demo records separately without enqueueing them; isolate demo data in a debug-only database or explicitly marked demo mode that cannot become a real store database accidentally.

Document future protocol: push operations with idempotency keys, server-side atomic processing, pull changes by server-issued cursor, explicit acknowledgment, conflict detection with server revisions, tombstones and retry/backoff. Local version is not a substitute for server revision. Preserve immutable financial and inventory events; corrections become reversals. Future multi-device inventory may temporarily diverge; do not promise real-time accuracy while offline. No transport implementation today.

## 8. Senior-friendly UI and navigation

Use Material 3 with a green primary color, neutral surfaces and high contrast. Default body text around 18sp, primary labels 20sp, prices 28–32sp. Minimum touch targets 48dp; aim for 56dp or larger. Respect system font scaling and provide a persisted larger-text preference without overriding accessibility settings. Support narrow screens, scrolling and 200% text scaling without clipped controls. Use icons plus text; never communicate state by color alone. Provide semantic labels, logical focus order and TalkBack support. Avoid gestures as the only way to complete an action.

Home screen: TindaKo, localized greeting, `Offline mode — naka-save sa phone`, six large tiles: Magbenta / Sell, Presyo / Prices, Palista / Credit, Paninda / Products, Dagdag Stock / Add Stock, Mga Benta / Sales. Only Prices and Settings must be functional today; other tiles open a clearly labeled coming-soon page with a large back button. Do not show fabricated sales totals. Owner/Simple mode is a presentation preference only, not authorization; label it accordingly. PIN and permissions are deferred.

Price screen: prominent search field, clear button, readable product and variant labels, large peso price, localized no-results state. No barcode requirement. No camera permission today. Settings: language, text size, mode preference, app version and offline-only status. Persist preferences across restarts. Use GoRouter with home, prices, settings and placeholder routes; support Android back navigation.

## 9. Localization

Create `l10n.yaml` and `lib/l10n/app_en.arb`, `app_fil.arb`; use generated Flutter localization classes and supported locales `en` and `fil`. Verify framework localization delegates support the chosen locale on installed SDK; provide a documented fallback for framework strings if needed. Default Filipino; persist switch immediately. All visible labels, accessibility labels, empty/error states and placeholders must be localized. Product names are store data, not translated automatically. Format PHP with two decimal places using integer centavos; avoid double arithmetic for business calculations.

```powershell
flutter gen-l10n
```

## 10. Debug catalog and first usable feature

Use clearly labeled illustrative prices, not current market quotations. Seed idempotently in demo mode only.

| Product | Alias | SKU | Variant | Base quantity | Price | Barcode |
|---|---|---|---|---:|---:|---|
| Cooking Oil | Mantika | OIL-001 | 100 mL | 100 mL | PHP 10.00 | null |
| Cooking Oil | Mantika | OIL-001 | 250 mL | 250 mL | PHP 23.00 | null |
| Cooking Oil | Mantika | OIL-001 | 500 mL | 500 mL | PHP 45.00 | null |
| Rice | Bigas | RICE-001 | 1 kg | 1000 g | PHP 55.00 | null |
| Egg | Itlog | EGG-001 | 1 pc | 1 pc | PHP 9.00 | null |
| Pancit Canton | Noodles | NOODLE-001 | 1 pack | 1 pc | PHP 15.00 | DEMO-NOODLE-001 |

The last barcode is a synthetic lookup string, not a real retail barcode. Use one product row for all cooking oil variants. Test searching `mantika`, `OIL-001`, `bigas` and the synthetic barcode. Real store product entry is Day 2.

## 11. Testing requirements

### Unit/database tests
- Money conversion/formatting: 1250 centavos = PHP 12.50; reject negative selling prices.
- UUID identity persists across database reopen; initialization is idempotent.
- Multiple products with null barcodes are allowed; duplicate non-null barcode and duplicate SKU rejected within a store.
- Search by alias, name, SKU and barcode; case-insensitivity, whitespace, no results, deleted records and store isolation.
- Cooking oil returns three correctly priced variants; base quantities are positive.
- Business write and outbox commit together; force failure and verify rollback of both.
- Demo seed runs twice without duplication; demo data never enters production outbox.
- Locale and text preference survive reopening a file-backed test database.

### Widget tests
- Home displays six labeled tiles; Prices and Settings navigate correctly.
- Unimplemented modules clearly state coming soon.
- Price lookup shows correct variant prices, including barcode-free products.
- Filipino/English switching updates labels; empty search and no-results states work.
- No layout overflow at 320dp width and 200% text scaling; test semantic labels and minimum tap targets.

### Device integration/manual smoke test
1. Install APK on Android emulator or physical device; launch in demo mode.
2. Enable airplane mode and disable Wi-Fi. Open Prices and search Mantika.
3. Confirm three prices, clear search, search Bigas, search unknown product.
4. Switch English/Filipino and larger text; close app, force stop, relaunch.
5. Verify catalog and preferences persist, no server/login required.
6. Test Android back button, scrolling and TalkBack if available.
7. Ask the store attendant to find a price without coaching; note time, mistakes and feedback. Target: locate a familiar product within 10 seconds after opening Prices; this is a usability target, not a claimed result.

Run from mobile directory:

```powershell
dart format lib test integration_test
flutter analyze
flutter test
flutter devices
flutter test integration_test -d <device-id>
```

Replace `<device-id>` with an actual device ID. If no device exists, mark integration/manual checks blocked, not passed. Record exact results and test counts.

## 12. APK generation and installation

```powershell
flutter build apk --debug
Get-Item build\app\outputs\flutter-apk\app-debug.apk
Get-FileHash build\app\outputs\flutter-apk\app-debug.apk -Algorithm SHA256
adb devices
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

If multiple devices are connected, use `adb -s <serial> install -r ...`. Alternatively transfer the APK to the phone and allow installation from the trusted file manager temporarily. Disable that permission afterward. Do not uninstall an existing app to resolve signature mismatch without backing up and obtaining approval; uninstalling can erase local records. Debug APK is for testing only. Production signing, backup/restore and Google Play distribution are deferred. No cloud deployment required.

## 13. Definition of done / acceptance criteria

- [ ] Flutter project builds on Android; dependencies resolved and lockfile committed if authorized.
- [ ] App launches without internet or server configuration.
- [ ] SQLite file persists across restart; schema version and migration strategy documented.
- [ ] Product lookup works for optional barcode, name, alias and SKU; cooking oil variants show distinct prices.
- [ ] Filipino default and English switching persist; accessible large controls and no overflow in tested layouts.
- [ ] Placeholder modules are clearly marked; no misleading sales or inventory data.
- [ ] UUID store/device identity and transactional outbox tests pass.
- [ ] Demo data isolated from future real records.
- [ ] Formatting, analyzer and automated tests pass or blockers are explicitly reported.
- [ ] Debug APK exists at verified path; installation and airplane-mode checks recorded or marked blocked.
- [ ] README, architecture notes, manual checklist and Day 1 summary completed.
- [ ] No backend, Docker, cloud SDK or hosting introduced.

## 14. Handover and next steps

Create `docs/day-01-summary.md` with completed/deferred checklist, actual environment versions, changed files, schema and architecture decisions, exact test commands/results, APK path and SHA256, device test status, known issues and next steps. README must explain setup, code generation, running tests, building APK, demo isolation and data-loss risk. Do not commit secrets, local database files, generated APKs or signing keys. Review git diff and report proposed commit; do not push remotely without authorization.

Day 2: real product CRUD, optional photo/barcode, unit variants and markup calculator. Day 3: inventory movements and repacking. Day 4: offline POS. Day 5: pautang and repayments. Day 6: reports. Day 7: expenses. Day 8: PIN/roles and accessibility. Day 9: verified backup/restore. Day 10: end-to-end pilot and signed APK. Future phase: backend and cloud synchronization preserving existing local IDs and records.

## 15. Prompt to start the AI agent

> Read this entire plan and inspect the repository and Windows development environment. Implement Day 1 sequentially, prioritizing a working offline Android APK and persistent barcode-optional price lookup. Follow the scope, database contracts, accessibility requirements and acceptance criteria. Maintain a checklist, run real tests, and document blockers. Do not implement any backend or cloud service. Produce the Day 1 summary and verified APK path. Stop after Day 1 and report actual results, not assumed success.
