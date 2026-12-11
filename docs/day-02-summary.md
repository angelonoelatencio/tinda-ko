# TindaKo — Day 2 Summary (revised v2 plan)

Day 2 adds offline product management on top of the Day 1 app (commit
`8f76944`): first-run store setup, categories, multi-size products with costs
and photos, an exact pricing calculator, a transactional sync outbox for all of
it, a manual backup/restore, and database schema v2 with a tested migration
from Day 1.

Everything stays **offline**: no backend, HTTP, cloud, Firebase or Docker, and
the main Android manifest still declares **no permissions**. No APK or app
bundle was built, no signing was configured, nothing was installed on a device,
and **nothing was committed or pushed**.

Environment: Windows 11, Flutter 3.50.1, Dart 3.14.0 (unchanged). Devices
available: Windows and Edge only, **no Android emulator**.

## Acceptance matrix

| Requirement (revised plan) | Status | Evidence |
|---|---|---|
| Schema v2 with explicit, non-destructive migration from v1 | ✅ | `migration_test.dart` (5 tests) |
| v1 fixture preserved (IDs, settings, products, legacy category, tombstones, variants, outbox order) | ✅ | `migration_test.dart` "v1 fixture" |
| Failed migration rolls back; newer schema refused, file untouched | ✅ | `migration_test.dart` |
| Real-store first-run setup; rename writes an outbox entry | ✅ | `product_crud_test.dart` (store group), `product_management_test.dart` "real store asks…" |
| Category CRUD; unique names; delete-in-use requires reassignment | ✅ | `product_crud_test.dart`, widget "categories: add…" |
| Product CRUD, multi-size, last-size guard | ✅ | `product_crud_test.dart`, `product_management_test.dart` |
| Stale-version edits rejected; no-op edits write nothing | ✅ | `product_crud_test.dart` |
| Duplicate SKU/barcode errors (incl. deleted items, within one form) | ✅ | `product_crud_test.dart` |
| Local photos (validate, store privately, replace/remove) | ✅ unit; ⚠ picker/camera not run on a device | `product_crud_test.dart` (photos group) |
| Exact pricing: markup/margin, rounding, apply only on explicit action, below-cost warning + confirmation | ✅ | `pricing_test.dart` (18), widget calculator + below-cost tests |
| Transactional outbox: dependency order, tombstones, demo excluded, `sequence` | ✅ | `product_crud_test.dart` (outbox group), `product_repository_test.dart` |
| Basic offline backup/restore (required) with integrity checks | ✅ service; ⚠ system file picker not run on a device | `backup_restore_test.dart` (15), `backup_ui_test.dart` (4) |
| Interrupted restore recovers on next start | ✅ | `backup_restore_test.dart` "swap failure and interruption" |
| Filipino/English localization | ✅ | widget tests in both languages |
| 320 dp + 200% text | ✅ product list/form/calculator/detail | `product_management_test.dart` group |
| 1,000-product performance check with timings | ✅ | `test/performance/catalog_1000_test.dart` (below) |
| CRUD UI pattern: list landing page, ⋮ menu, drawers, one file per action | ✅ | `products/presentation/`, `store/presentation/` |
| Emulator integration test | ⏭ not run (no emulator available; conditional per plan) | `integration_test/app_test.dart` unchanged and still valid |
| No APK/AAB, signing, device install | ✅ none done | — |

## What was built

- **Store setup** (`features/store/`): a real store is asked for its name once
  (Day 1 stores too, after the update); rename in Settings. Version-guarded,
  recorded in the outbox.
- **Categories** (`category_list_screen`, `category_form_drawer`,
  `category_delete_dialog`, `CategoryRepository`): case/diacritic-insensitive
  unique names; deleting a used category moves its products to another
  category or "Walang kategorya".
- **Products** (`product_list_screen`, `product_form_drawer`,
  `product_detail_drawer`, `product_delete_dialog`): search + category chips;
  form with name, aliases, SKU generator, category, base unit, photo, sizes
  (amount with g/kg or mL/L pickers, price, barcode) and, in Owner view, cost
  per size (unknown / per piece / bulk + packaging). Unsaved-changes guard,
  double-submit guard, below-cost confirmation, readable errors.
- **Pricing calculator** (`pricing_calculator_drawer`, `domain/pricing.dart`):
  exact rational maths, markup or margin target, centavo / peso / ₱5 rounding
  (always up), profit at the suggested and current price. Applies only on
  "Gamitin ang presyong ito", saves only on I-save.
- **Photos** (`photo_storage`, `photo_picker`): camera/gallery via
  `image_picker`, validated and stored in app-private storage.
- **Backup/restore** (`features/backup/`, `core/session/`): verified zip with
  manifest and SHA-256 checks; save/open through the system document picker;
  restore with confirmation, safety copy, journaled swap and startup recovery.
- **Sync readiness**: every syncable write records outbox entries in the same
  transaction with a monotonic `sequence`.

New dependencies (added with `flutter pub add`, no SDK change, no upgrades of
existing packages): `image_picker`, `file_picker`, `archive`, `crypto`, `path`,
`path_provider`, `sqlite3`. Their Android manifests add no storage or internet
permission.

## Schema diff (v1 → v2)

See [architecture.md](architecture.md#schema-v2-diff-from-v1) for the full table.
In short: `stores` + version/updated/setup-completed; `app_settings` + last
backup; **new** `categories` and `product_photos`; `products` + `category_id`
(composite FK) and `search_text` (legacy `category` text kept);
`product_variants` + cost columns with CHECKs; `sync_outbox` + unique
`sequence`. Exported schemas: `mobile/drift_schemas/drift_schema_v1.json`,
`drift_schema_v2.json`.

## Migration evidence

`test/core/database/migration_test.dart`, all passing:

1. **Drift SchemaVerifier v1 → v2**: the migrated schema equals a fresh v2
   schema (tables, columns, indexes, constraints).
2. **Fresh install** creates v2 directly.
3. **v1 fixture** (`test/fixtures/v1_fixture.sql`, synthetic data produced
   from the Day 1 code: 1 real store, settings en/large/owner, 4 products
   including a soft-deleted one and one with legacy category "Grocery",
   5 variants, 9 outbox rows) migrates with: same store/device IDs, settings,
   product and variant rows/versions/tombstones, legacy category kept, costs
   NULL, outbox rows unchanged and ordered with `sequence` 1…9,
   `setup_completed_at_utc` NULL, no categories invented, `search_text`
   filled, `foreign_key_check` and `integrity_check` clean, `user_version` 2,
   and it reopens cleanly.
4. **Newer schema** (`user_version` 3) is refused; the file bytes are unchanged.
5. **Failing upgrade** (a conflicting `categories` table) rolls back to an
   intact v1 file.

The database file path is unchanged from Day 1, so updating over Day 1 opens
and migrates the existing data.

## Test results (actually executed)

| Run | Result |
|---|---|
| Baseline before Day 2 (`flutter test`) | 50 passed |
| `dart format lib test integration_test` | done (85 files) |
| `flutter analyze` | **No issues found** |
| `flutter test --timeout 90s` (full suite) | **133 passed, 0 failed** (≈ 1 min 26 s) |
| `integration_test/` on a device | **not run** (no emulator/phone available) |

Tests per file: migration 5, identity/settings 6, centavos 5, pricing 18,
product repository (Day 1) 20, product CRUD 26, backup/restore 15,
performance 1, widget: navigation 5, price lookup 6, settings/accessibility 7,
product management 13, backup UI 4 (some tests are parameterized, hence 133).

Intentional changes to Day 1 tests:

- `product_repository_test.dart`: invalid input now throws a typed
  `ProductException` instead of `ArgumentError` (2 expectations), and new
  outbox entries use `OutboxWriter.payloadVersion` (now 2).
- `app_navigation_test.dart`: Paninda is available now, so 4 (not 5) tiles are
  "Hindi pa available"; added "Products tile opens the product list".
- `test/support/pump_app.dart` gained the Day 2 providers (data paths, store
  info, session controller) and options for real store, mode and language.

## Performance observations

`test/performance/catalog_1000_test.dart`, file database on the Windows
development PC (not a phone), real store with outbox, 1,000 products × 2 sizes,
5 categories:

| Operation | Time |
|---|---|
| Create 1,000 products (1,000 separate transactions, 3,005 outbox rows) | 7,716 ms (≈ 7.7 ms each) |
| List all, first emission | 20 ms |
| Search "produkto 99" | 2 ms |
| Search by barcode | 1 ms |
| Category filter | 3 ms |
| Backup archive (snapshot + zip + verify) | 315 ms (archive 3.5 MB) |
| Restore validation | 128 ms |

Ceilings in the test (list < 2 s, search/filter < 1 s) catch regressions such
as a missing index. Phone timings will be slower; re-measure on the target
phone during manual testing. The test can be skipped with
`flutter test --exclude-tags performance`.

## Known issues and limitations

1. **Plan arithmetic discrepancy**: the plan's example says ₱350 ÷ 5,000 mL ×
   250 mL + ₱2 packaging = ₱19.00, but that equals **₱19.50**. The plan's later
   figures (₱22.80, ₱23.75, ₱4.00 profit, 17.39%) follow from ₱19.00 (i.e.
   ₱1.50 packaging). Both cases are tested; the app computes ₱19.50 for the
   literal inputs. Please confirm which example was intended.
2. **Old photo files are kept** for a real store after a photo is replaced or
   removed, because pending outbox entries still reference them. A cleanup
   after sync acknowledgement is needed once sync exists.
3. **Restore only accepts backups of the same store** (and the same demo/real
   profile). Moving data to a new phone with a different store ID is not
   supported yet.
4. **Backups are not encrypted**; the UI warns about this.
5. **SKUs and barcodes of deleted products stay reserved** (by design, for
   future sync); the error message says "or was used by a deleted product".
6. The **app-level reopen after restore** (`TindaKoRoot.replaceData`) is
   covered by the journal tests and a widget test with a fake session
   controller, not by an end-to-end on-device run.
7. Camera, gallery and the system save/open screens were **not exercised on a
   device**; `file_picker` behavior on the target Android version needs the
   manual checklist.
8. Search folds Latin diacritics in Dart; the precomputed `search_text` is
   rebuilt on every product write. Products imported by other means (none
   exist yet) would need `rebuildSearchText()`.
9. Creating products one by one costs ≈ 8 ms each on the PC; a future bulk
   import should batch them in one transaction.

## Git status (not committed)

Modified (31): app, database (tables, app_database, generated code, profile),
identity, money, providers, routing, outbox writer, home, products (demo
catalog, repository, models, price list/providers, detail drawer), settings
screen, l10n (ARB + generated), `main.dart`, `pubspec.yaml/lock`, 4 test files,
`README.md`, `docs/architecture.md`.

New: `mobile/dart_test.yaml`, `mobile/drift_schemas/`, `lib/root.dart`,
`lib/core/session/`, `lib/core/text/`, `lib/core/sync/sync_recorder.dart`,
`lib/core/widgets/{confirm_dialog,side_drawer}.dart`, `lib/features/backup/`,
`lib/features/store/`, products domain/data/presentation files, tests
(`migration_test`, `pricing_test`, `product_crud_test`, `backup_restore_test`,
`catalog_1000_test`, `product_management_test`, `backup_ui_test`,
`test/fixtures/`, `test/generated_migrations/`), this summary and the Day 2
manual checklist. The two Day 2 plan documents are also untracked.

No databases, photos, backups, APKs or keystores are in the working tree.

Proposed commit (**not executed**, awaiting approval):

```text
feat: add offline product management and pricing
```

## Recommendations for Day 3 (inventory) — not started

- Add the stock **movement ledger** (receive, adjust, sale placeholder) as
  immutable rows with outbox entries; derive on-hand quantity from it.
- Reuse the per-size base quantities for "Dagdag Stock" (e.g. receive 5 L,
  sell 250 mL portions).
- Run the Day 2 manual checklist on the target phone first, especially the
  update-over-Day-1 path, photos and backup/restore.
- Decide on the pricing example (₱19.00 vs ₱19.50) and on cross-store restore
  (new phone) before real-store use.
- Plan a photo cleanup policy that runs after a future sync acknowledgement.
