# TindaKo — Day 2 Summary (Revision 3)

**Plan:** [TindaKo_v2_Day_02_AI_Implementation_Plan_Revision_3.md](TindaKo_v2_Day_02_AI_Implementation_Plan_Revision_3.md)
(supersedes the earlier Day 2 plans).
**Date:** 2026-12-11.
**Status:** Revision 3 is implemented, and the owner committed it as `32e71f2`.
The dashboard scanning enhancement (next section, schema v4) is implemented
and tested but **not committed**. Items that need a phone are listed under
"Pending owner validation".

Revision 3 extends the Revision 2 work, which the owner committed as
`137488c`. Revision 2 added products, categories, pricing, photos, backup and
restore, and schema v2. Revision 3 adds:

- a product and service catalog: kinds, stock policies, units, service
  pricing, add-ons, packaging charges, bottle deposits and favorites;
- offline camera barcode scanning;
- GCash cash-in/cash-out fee configuration with previews;
- schema **v3**, with a tested migration from v1 and from v2.

Everything stays **offline**. There is no backend, HTTP, cloud, Firebase,
PostgreSQL or Docker. No APK or app bundle was built, no signing was
configured, and nothing was installed on a device.

**Environment:** Windows 11, Flutter 3.50.1, Dart 3.14.0 (unchanged). The
available devices are Windows and Edge only; there is **no Android emulator**.

## Enhancement: dashboard barcode scanning (schema v4)

This was added after Revision 3, which the owner committed as `32e71f2`. **The
enhancement is not committed.**

### What changed

- **Dashboard scan button.** The first and largest control on Home is
  **I-scan ang Barcode** / **Scan Barcode**: 96 dp tall, with an icon and a
  hint line. It opens the scanner directly, with no stop at Presyo or
  Paninda. Closing the scanner (the ✕ button, Back, or **Tapos na**) returns
  straight to the dashboard.
- **Known code.**
  - One short high beep, and a vibration if it is on.
  - The panel under the camera shows the name, size and a large selling price.
  - Buttons: **I-scan ulit**, **Buong detalye** (the existing detail drawer)
    and **Tapos na**.
- **Unknown code.** Two low beeps, then:
  - **Irehistro bilang bagong paninda**: the existing product form, with the
    code prefilled.
  - **Iugnay sa dati nang paninda**: a searchable list of merchandise and
    charge sizes (services have no barcodes). It confirms first, and shows the
    old code if the size has one.
  - **I-scan ulit**.
- **After registering or linking**, the panel shows the saved item with its
  price and a large **I-scan ang Susunod na Paninda** (Scan Another Product)
  button.
- **Deleted item's code.** Two low beeps. It cannot be sold or registered
  again, because the code stays reserved.
- **Manual entry.** When the camera is denied or unavailable, **I-type ang
  barcode** becomes the main button. A typed code goes through the same
  lookup, sounds and options.
- **Settings → Scanner:**
  - beep on/off;
  - beep volume (0–100%, steps of 10);
  - vibration on/off;
  - **Subukan ang beep**, which plays both sounds;
  - a note explaining what one and two beeps mean.
- **No duplicate events or sounds.**
  - The coordinator locks on the first code, so repeated frames are ignored.
  - A stale lookup is dropped after a rescan.
  - A feedback gate drops any sound requested within 600 ms of the previous
    one.

### Reusable for Day 3 and Day 4

`BarcodeScanScreen<T>` takes an optional `ScanResolver<T>`:

- `resolve(code)` → result;
- `toneOf(result)` → beep;
- `panel(context, code, result, controls)` → what is shown under the camera.

`controls` offers scan again, close and replace result. Without a resolver,
the screen is the existing picker that returns a code, which the product form
and Presyo still use. Day 3 stock entry and Day 4 scan-to-cart can plug in
their own resolver and panel. They keep the same camera adapter,
coordinator, lifecycle handling, manual entry and feedback.

### Code

| Area | Files |
|---|---|
| Feedback domain | `scanner/domain/scan_feedback.dart`: `ScanTone`, `ScanFeedbackSettings`, `ScanFeedbackGate`, `ScanFeedback` |
| Device feedback | `scanner/data/device_scan_feedback.dart`: bundled WAVs via `audioplayers`, haptics. Failures are swallowed |
| Scan screen | `scanner/presentation/barcode_scan_screen.dart`: generic resolver mode, prominent manual entry |
| Lookup flow | `scanner/presentation/scan_lookup.dart`, `scan_lookup_panel.dart`, `link_barcode_drawer.dart` |
| Settings | `scanner/presentation/scanner_settings_section.dart`; `SettingsRepository.setScanSound/Volume/Vibration` |
| Repository | `ProductRepository.linkBarcode`: a normal version-guarded product edit, with the same validation, duplicate checks (including UPC-A/EAN-13 forms) and outbox entries as the form |
| Product form | returns the saved product id when it closes, so the scanner can continue |
| Assets | `mobile/assets/sounds/scan_found.wav` (1568 Hz, 140 ms) and `scan_unknown.wav` (2 × 523 Hz), 22 kHz mono, generated for this app |

### Package and permissions

- `audioplayers: ^6.8.1`, added with `flutter pub add`. It brings 7 platform
  packages and `synchronized`. No other package changed.
- Its Android manifest declares **no permissions**.
- Sounds play from bundled assets, so nothing is downloaded.

### Schema v4

`app_settings` gains three columns, added with `ADD COLUMN` and defaults:

| Column | Default |
|---|---|
| `scan_sound_enabled` | 1 |
| `scan_volume` | 80, CHECK 0–100 |
| `scan_vibration_enabled` | 1 |

- v3 was already committed, so v3 was **not edited**. This is a new v3 → v4
  step.
- These are device preferences, so they write no outbox entries.
- Backups carry them inside `database.sqlite`. A v3 backup is migrated in
  staging.
- Schema file: `drift_schemas/drift_schema_v4.json`.
- Migration evidence (`migration_test`, 10 tests, all passing):
  - v1/v2/v3 → v4 each equal the fresh v4 schema;
  - a fresh install is v4;
  - a v3 database keeps its language, text size and mode, and gets the
    scanner defaults;
  - the earlier v1/v2 fixture and rollback tests still pass.

### Tests added

- `test/features/scanner/scan_lookup_test.dart` (7):
  - feedback gate;
  - silent settings;
  - manual submission;
  - known/unknown/deleted lookup tones;
  - `linkBarcode` edits only that size, records one outbox entry and keeps
    leading zeros;
  - `linkBarcode` refuses duplicates, stale versions and services;
  - preference defaults, clamping and no outbox.
- `test/widgets/dashboard_scan_test.dart` (10):
  - the button is first and ≥ 96 dp, with Filipino and English labels;
  - it opens directly, and both ✕ and **Tapos na** return to the dashboard;
  - known code: one beep, name and ₱15.00, repeats ignored, details drawer;
  - unknown code: double beep, register with the prefilled code, saved
    banner, **Scan Another Product**;
  - link to an existing size;
  - deleted code;
  - camera denied → typed code → same result;
  - the settings switches and slider reach the feedback, and the test-sound
    button plays both tones;
  - 320 dp at 200% text.
- The test harness now defaults to a silent `RecordingScanFeedback`.
- `scrollTo` allows 120 steps, because Settings got longer.

### Results (actually executed)

| Command (in `mobile/`) | Result |
|---|---|
| `dart format lib test integration_test` | 143 files, 0 changed |
| `flutter analyze` | **No issues found** |
| `flutter test --timeout 90s` (full suite) | **231 passed, 0 failed** (≈ 1 min 49 s) |

- One existing test failed on the first run: the settings overflow check at
  200% text. Settings got longer, so its scroll helper reached its 50-step
  limit. The limit was raised; no app behaviour changed.
- Performance reads stayed in milliseconds. Barcode lookup took 7 ms during
  the full suite.
- Creating 1,000 products took 26 s during this full-suite run (18–19 s
  earlier). The write path did not change in this enhancement, so this is
  load variance on the PC, not a measured regression.

### Pending owner validation

- How loud and distinct the beeps are on the store phone, at the counter.
- Vibration strength.
- Behaviour with the phone on silent or Do Not Disturb. Sounds play on the
  media stream and follow the media volume.

See checklist section 17.

### Git status (not committed)

- **Modified (26)**:
  - `app_database.dart` + `.g.dart`, `tables.dart`;
  - `home_screen.dart`;
  - `product_repository.dart`, `product_form_drawer.dart`;
  - `scan_coordinator.dart`, `barcode_scan_screen.dart`,
    `scanner_providers.dart`;
  - settings repository, preferences and screen;
  - l10n (2 ARB + 3 generated);
  - `pubspec.yaml` / `.lock`;
  - `migration_test.dart`, `generated_migrations/schema.dart`,
    `test/support/pump_app.dart`;
  - docs: this summary, the checklist, `architecture.md` and `README.md`.
- **New**:
  - `mobile/assets/sounds/` (2 WAV);
  - `drift_schema_v4.json`, `schema_v4.dart`;
  - 6 scanner files;
  - 3 test files.

Proposed commit (**not executed**; awaiting approval):

```text
feat: add dashboard barcode scanning with audio feedback
```

## Acceptance matrix (Revision 3 additions)

| Requirement | Status | Evidence |
|---|---|---|
| §18 Kinds: merchandise / service / charge; stock policy defaults; charge class required for charges | ✅ | `catalog_repository_test` "kinds", `catalog_ui_test` "a charge needs…" |
| §18 Store units with exact conversion, standard units seeded per store, referenced units not changed incompatibly | ✅ | `catalog_domain_test` (units), `catalog_repository_test` "units", `catalog_ui_test` "units…" |
| §18 Migration defaults (existing products become merchandise / tracked) | ✅ | `migration_test` v1→v3 and v2→v3 fixtures |
| §18 Kind filter in the product list | ✅ | `catalog_ui_test` "creates a per-page service…" (Mga Serbisyo chip) |
| §19 Camera adapter (mobile_scanner, bundled model) behind an interface; pure coordinator (lock, re-arm, stale lookup, lifecycle stop, torch) | ✅ code + fakes; ⚠ optical decoding not run on a device | `scan_coordinator_test` (3), `scanner_test` (7) |
| §19 Register: scan fills the barcode field, explicit Save, confirmation before replacing a code | ✅ | `scanner_test` "form scan fills the barcode and confirms a replacement" |
| §19 Lookup: known → details; unknown → search or new product with the code prefilled; deleted → cannot be sold | ✅ | `scanner_test` "unknown code offers…", "a deleted item's code cannot be sold" |
| §19 EAN-13/8, UPC-A/E, Code 128; leading zeros kept; UPC-A ≡ EAN-13 with leading 0 | ✅ | `catalog_domain_test` (barcode forms), `catalog_repository_test` "barcodes" |
| §19 Manual entry fallback; camera denied/unavailable message | ✅ | `scanner_test` "denied camera shows guidance and typing still works" |
| §20 Service pricing modes (fixed, per unit, per duration, manual range) with a live example | ✅ | `catalog_domain_test`, `catalog_ui_test` "Halimbawa: 5 pahina = ₱15.00" |
| §20 Add-on links: required/optional, per unit/per line, bounds, no cycles, no self, no cross-store, no duplicates, inactive target refused | ✅ | `catalog_repository_test` "add-ons" |
| §20 Pancit Canton 15 + paluto 5 + plate 2 = **₱22.00** | ✅ | `catalog_domain_test`, `catalog_ui_test` "preview: Pancit Canton…" |
| §20 Printing 3 × 5 = ₱15; charging ₱10/hr × 30 min = ₱5 | ✅ | `catalog_domain_test` (service pricing), `catalog_ui_test` "preview quotes per-duration and typed-amount services" |
| §20 Packaging charge (sold to the customer) is separate from packaging cost (in the cost); no double counting | ✅ | `catalog_domain_test` (line preview) |
| §20 Deleting a referenced item: confirmation names the dependents; dependents are retired atomically, with outbox entries; rollback on failure | ✅ | `catalog_repository_test` "deleting a linked service retires its links atomically", "an injected outbox failure rolls the whole delete back", `catalog_ui_test` "delete names the add-ons…" |
| §21 Deposits: 2 × ₱15 + ₱5 deposit, 1 empty returned = **₱35.00** (sales ₱30, deposits ₱5) | ✅ | `catalog_domain_test`, `catalog_ui_test` "preview: 2 softdrinks…" |
| §21 Favorites: shared (outbox), ordered, backed up, deleted items hidden and retired, large home shortcut | ✅ | `catalog_repository_test` "favorites", `catalog_ui_test` "favorites…", `app_navigation_test` |
| §22 GCash fee tiers (fixed / percent with min/max), validation (gaps, overlaps), collection modes | ✅ | `fees_test` (9), `catalog_repository_test` "financial", `catalog_ui_test` "overlapping fee tiers…" |
| §22 Cash-in 500 + fee 10 → cash +510, wallet −500, revenue 10 | ✅ | `fees_test`, `catalog_ui_test` "cash-in fee…" |
| §22 Cash-out deducted → cash −490, wallet +500, revenue 10; cash-out separate → cash −490 net | ✅ | `fees_test`, `catalog_ui_test` |
| §22 No postings, wallet balances, API, credentials or OTP | ✅ none built | `financial/domain/financial_contracts.dart` (types only) |
| §23 Migration, outbox, backup and l10n for every new entity | ✅ | `migration_test`, `catalog_repository_test`, `backup_restore_test` "round trip keeps v3…" |
| §23 Filipino terms: Mga Serbisyo, I-scan ang Barcode, Paborito, Dagdag Bayad, Deposito sa Bote, May Dalang Bote, Balot/Lalagyan, Bayad sa Serbisyo, Cash In, Cash Out | ✅ | `app_fil.arb`; widget tests run in Filipino |
| §23 An already-run migration is never rewritten | ✅ v2 untouched; new v3 step | see "Deviation" below |
| §24 Regression matrix | ✅ | below |
| 320 dp + 200% text on new screens; tap-target, label and contrast guidelines | ✅ | `catalog_ui_test` group, `settings_and_accessibility_test` (favorites, scanner) |
| Performance with mixed kinds and barcode lookup | ✅ | `catalog_1000_test` |
| CRUD UI pattern (list landing page, ⋮ menu, drawers, one file per action) | ✅ | `catalog/presentation/units/`, `financial/presentation/` |
| Emulator integration test | ⏭ not run (no emulator; conditional per plan) | — |
| No APK/AAB, signing or device install | ✅ none done | — |

The Revision 2 matrix (categories, product CRUD, pricing calculator, photos,
backup/restore, store setup) still holds. Its tests are all part of the
212 passing tests below.

## Deviation: schema v3 instead of editing v2

The plan describes the new columns and tables as part of "schema v2". Revision
2 already shipped v2, and the owner committed it (`137488c`), so a phone may
already have run that migration. §23 forbids rewriting an executed migration.
The new structures are therefore a **new v2 → v3 step**. A v1 database
upgrades v1 → v2 → v3 in one open.

## Package changes

| Package | Why | Notes |
|---|---|---|
| `mobile_scanner: ^7.5.0` (added with `flutter pub add`) | Offline camera barcode scanning | Android uses the **bundled** ML Kit model `com.google.mlkit:barcode-scanning:17.3.0`, which ships inside the APK. Nothing is downloaded at run time and Google Play services is not needed. The plugin's own manifest declares only `CAMERA`. |

No SDK change and no other upgrades. See known issue 1 about permissions
that ML Kit's dependencies may add to the **merged** manifest.

## What was built

- **Catalog domain** (`features/catalog/domain/`): pure, tested code.
  - `catalog_kinds`: kinds, stock policies, charge classes.
  - `units`: exact rational conversion; cross-dimension, zero and overflow
    are refused.
  - `service_pricing`: fixed, per unit, per duration in integer minutes,
    manual range.
  - `addons`: rules, cycle check, resolution with the variant overriding
    the product.
  - `deposits`: container rules, return checks.
  - `line_preview`: parent + add-ons + deposits → sales, charges, deposits,
    total. A preview records nothing.
- **Financial domain** (`features/financial/domain/`):
  - `fees`: tiers, validation, fee for a principal, previews for each
    direction and collection mode.
  - `financial_contracts`: typed future accounting categories only. No ledger
    tables.
- **Scanner** (`features/scanner/`):
  - `BarcodeCodes`: normalization and equivalent forms.
  - `ScanCoordinator`: pure state machine.
  - `BarcodeCamera` interface and `MobileScannerCamera` adapter. The adapter
    has `autoStart` off; lifecycle is handled by the screen, which stops the
    camera when paused or hidden.
  - Full-screen scan screen: torch, haptic on lock, "I-type ang barcode" (manual entry), and an
    error state.
- **Repositories** (`catalog/data/`, `financial/data/`): units, add-ons,
  deposits, favorites, financial services.
  - Every write runs under the `WriteLock`, in one transaction, with
    version guards.
  - Outbox entries go through `SyncRecorder`; demo stores are skipped.
  - `CatalogDependents` retires add-ons, deposits, favorites and service
    pricing together with a deleted product or size.
- **Product repository**:
  - kind, stock policy and charge class fields, and service pricing per size;
  - `findByBarcode` → active / deleted / unknown;
  - `countDependents`;
  - kind filter;
  - barcode uniqueness across equivalent forms.
- **UI**:
  - Product form: kind selector, charge class, pricing mode, unit and
    manual range, live service example, and a scan button on each barcode
    field.
  - Product details: favorite star, add-on section, deposit section,
    "Silipin ang presyo" (line preview drawer).
  - Price list: scan button.
  - Product list: kind chips.
  - Home: **Paborito** tile, a favorites list with ⋮ (move up/down, remove).
  - Settings: **Mga Unit** list (standard units view-only, custom units
    CRUD) and **Bayad sa Cash In / Cash Out** fee configuration with a live preview.
- **Localization**: about 190 new keys in English and Filipino.

## Configuration decisions

- **Kinds**:
  - Merchandise has no service pricing and keeps a base unit.
  - Services and charges must have exactly one pricing configuration.
  - A charge needs a class: packaging, service fee or other.
  - A charge cannot be priced per duration.
  - Stock policy defaults to *tracked* for merchandise and *not tracked*
    for services and charges. Day 3 uses it; nothing deducts stock today.
- **Units**:
  - Standard units have deterministic UUID v5 IDs per store, so backup and
    sync see the same IDs.
  - Standard units are read-only.
  - A unit in use can be renamed. Its dimension or factor cannot change, and
    it cannot be deleted. Create a new unit instead.
- **Add-ons**:
  - Links point to an existing size of any kind.
  - A variant-level link overrides a product-level link to the same target.
  - Optional add-ons default off unless the owner sets a default quantity.
  - Add-ons do not expand recursively.
  - A plate can be a tracked merchandise size, so Day 4 deducts it once.
- **Packaging**:
  - Packaging **cost** (Revision 2, in the size cost) is the store's cost.
  - A packaging **charge** is a separate charge item that the customer pays.
  - The preview never adds one to the other.
- **Deposits**:
  - Configuration and preview only.
  - No liability, refund or container stock is recorded (Days 3–4).
- **Favorites**:
  - Store-shared: recorded in the outbox, included in backup.
  - Hidden, and retired, when the item or size is deleted.
- **Fees**:
  - Tiers must not overlap or leave gaps. Only the last tier may be open.
  - Percent fees are in basis points, with optional min/max.
  - Fees round up to the centavo.
  - Changing a schedule tombstones the old tiers and inserts new ones, which
    keeps the history clean for future sync.

## Schema diff (v2 → v3)

| Table | Change |
|---|---|
| `products` | + `kind` (default `merchandise`), `stock_policy` (default `tracked`), `charge_class?`, each with CHECKs |
| `unit_definitions` | **new**: store-scoped; standard units (`code`) or owner labels (`label`, unique per store, case-insensitive); `dimension`, `factor` > 0 |
| `service_pricing` | **new**: one per variant; `mode`, `unit_id?`, manual min/max with CHECKs |
| `addon_links` | **new**: parent product or variant → add-on variant, required, charge per, default/min/max quantity CHECKs, order, active |
| `deposit_rules` | **new**: per variant; container label, deposit centavos, containers per unit |
| `favorites` | **new**: per variant, `sort_order` |
| `financial_services` | **new**: provider label, direction (cash in/out), fee collection, currency, active |
| `fee_tiers` | **new**: lower/upper centavos, fee mode, fixed / percent bps / min / max with CHECKs |
| `sync_outbox` | unchanged; new entries use `payload_version` 3 |

All new tables have `store_id`, composite foreign keys to their parents within
the same store, `version`, timestamps and `deleted_at_utc` tombstones. The
exported schema is `mobile/drift_schemas/drift_schema_v3.json`.

## Migration evidence

`test/core/database/migration_test.dart`; all tests passed in the full run.

1. **SchemaVerifier** v1 → v3 and v2 → v3 each produce exactly the fresh v3
   schema.
2. **Fresh install** creates v3 directly.
3. **v1 fixture** keeps identity, settings, prices, tombstones and outbox
   order. Products become merchandise/tracked, and standard units exist.
4. **v2 database** (Revision 2 build, synthetic data) upgrades to v3 and keeps
   categories, costs, photos and the outbox.
5. A **newer** schema is refused, and the file is unchanged.
6. A **failing v1 upgrade** rolls back to intact v1.
7. A **failing v2 → v3 upgrade** rolls back to intact v2.

## Outbox

New entity types: `unit_definition`, `service_pricing`, `addon_link`,
`deposit_rule`, `favorite`, `financial_service`, `fee_tier`.

- Creates are written parent-first and deletes children-first. Each entry is
  in the same transaction as its rows.
- `payload_version` is 3. The product payload adds `kind`, `stock_policy`
  and `charge_class`.
- Demo stores write nothing.
- A delete that fails halfway (injected writer failure) leaves no rows and no
  outbox entries.

## Backup and restore

The format is unchanged: the v3 tables travel inside `database.sqlite`.

- An older (v2) archive is migrated in staging.
- Validation now also rejects any row whose `store_id` differs from the
  archive's store. This covers every store-scoped table, including the new
  ones.
- The round-trip test restores units, service pricing, add-ons, deposits,
  favorites, fee schedules and their outbox entries.

## Expanded regression matrix (§24)

| Area | Covered by |
|---|---|
| Day 1 price lookup, navigation, settings, text size | `price_lookup_test`, `app_navigation_test`, `settings_and_accessibility_test` |
| Revision 2 product/category CRUD, pricing, photos, store setup | `product_crud_test`, `product_repository_test`, `pricing_test`, `product_management_test` |
| Backup/restore, including interrupted restore | `backup_restore_test`, `backup_ui_test` |
| Migration v1/v2 → v3, rollback, newer refusal | `migration_test` |
| Catalog rules (kinds, units, pricing, add-ons, deposits, preview) | `catalog_domain_test`, `catalog_repository_test` |
| Fees and previews | `fees_test`, `catalog_ui_test` |
| Scanner coordinator and screens | `scan_coordinator_test`, `scanner_test` |
| New UI, 320 dp / 200% text, accessibility guidelines | `catalog_ui_test`, `settings_and_accessibility_test` |
| 1,000 products + 100 services | `catalog_1000_test` |

## Test results (actually executed)

| Command (in `mobile/`) | Result |
|---|---|
| `dart format lib test integration_test` | 133 files, 0 changed |
| `flutter analyze` | **No issues found** |
| `flutter test --timeout 90s` (full suite, final run) | **212 passed, 0 failed** (≈ 58 s) |
| `flutter test test/performance/catalog_1000_test.dart` (alone) | passed |
| `integration_test/` on a device | **not run**: no emulator or phone |

Test declarations per file (some are parameterized, so 212 tests run):

| Group | Files (declarations) |
|---|---|
| Core | migration 7, identity/settings 6, centavos 5 |
| Catalog and fees | catalog domain 20, catalog repository 21, fees 9, scan coordinator 3 |
| Products and backup | pricing 18, product repository 20, product CRUD 26, backup/restore 16 |
| Performance | 1 |
| Widgets | navigation 5, price lookup 6, settings/accessibility 7, product management 13, backup UI 4, scanner 7, catalog UI 13 |

The Revision 2 baseline was 133 tests.

Intentional test changes:

- Payload-version and schema-version assertions now use the constants.
- Navigation expects seven tiles, including Paborito.
- The accessibility guideline test also covers Favorites and the scan screen,
  with a fake camera.
- The performance test adds 100 services, barcode lookups and a kind filter.

A bug found and fixed while writing the checklist: the price preview first
multiplied the rate by the quantity for **every** service. A ₱10/hour service
for 30 minutes would have shown ₱300. The preview now quotes per-unit,
per-duration and typed-amount services through `ServiceQuote`, and a new
widget test covers ₱5.00 and the manual range.

## Performance observations

`catalog_1000_test`: file database on the Windows development PC (not a
phone), real store with outbox. 1,000 products × 2 sizes and 100 services.

| Operation | Alone | During full suite (first run) |
|---|---|---|
| Create 1,000 products (separate transactions) | 12,216 ms | 18,250 ms |
| Create 100 services (with pricing rows) | 973 ms | 2,295 ms |
| List all 1,100, first emission | 57 ms | 82 ms |
| Barcode lookup (scan), known code | 3 ms | 5 ms |
| Barcode lookup, unknown code | 0 ms | 1 ms |
| Kind filter (services) | 7 ms | 11 ms |
| Search "produkto 99" | 3 ms | 6 ms |
| Category filter | 6 ms | 12 ms |
| Backup archive (create + verify, 4.1 MB) | 833 ms | 1,010 ms |
| Restore validation | 244 ms | 367 ms |

- Creating products is slower than in Revision 2 (7.7 s then). Each create now
  also validates kind and pricing, checks equivalent barcode forms and writes
  more rows. A future bulk import should use one transaction.
- Reads stayed in the milliseconds.
- New ceilings: barcode lookup < 200 ms, kind filter < 1 s.
- Phone timings will be slower; re-measure them on the target phone.

## Known issues and limitations

1. **Merged-manifest permissions are not verified.** The main manifest
   declares no permission. mobile_scanner declares `CAMERA`, which is needed.
   ML Kit's telemetry transport library (`transport-backend-cct`) is a likely
   transitive dependency. Its manifest, seen in the local Gradle cache,
   declares `INTERNET` and `ACCESS_NETWORK_STATE`, so the **merged release
   manifest may include them**.
   - The app makes no network calls, and scanning works offline.
   - No Gradle/APK build was run, so this was not confirmed.
   - To confirm, after building, run
     `aapt dump permissions build\app\outputs\flutter-apk\app-release.apk`.
   - Proposed fix (not applied): a release-only manifest overlay with
     `tools:node="remove"` for those two permissions.
2. **Optical decoding is not tested by automation.** The tests drive the
   coordinator and screens through a fake camera. Real scans of EAN-13, UPC-A,
   UPC-E, EAN-8 and Code 128 labels, low light, the torch, and camera
   permission prompts need the phone checklist.
3. The bundled ML Kit model **increases APK size**. It was not measured,
   because no APK was built.
4. **Deposits, add-ons, packaging charges and fees are configuration and
   preview only.** Nothing is sold, refunded, deducted or posted.
5. Units in use cannot change dimension or factor. The owner must create a
   new unit and re-point the prices.
6. The Revision 2 items still apply:
   - the pricing example ₱19.00 vs ₱19.50 is unresolved;
   - old photo files are kept until sync exists;
   - restore works only for the same store;
   - backups are not encrypted;
   - deleted SKUs and barcodes stay reserved.

## Unresolved decisions for the owner

- Remove `INTERNET` / `ACCESS_NETWORK_STATE` from the release manifest if they
  appear (known issue 1)?
- Pricing example: ₱19.00 or ₱19.50 (from Revision 2)?
- Store policy for an empty bottle returned without proof of deposit (Day 4).
- Is the GCash fee rounding (always up to the centavo) what the store wants?

## Pending owner validation (on a phone)

See [day-02-manual-test-checklist.md](day-02-manual-test-checklist.md):

- optical scans of real labels, including leading zeros and UPC/EAN pairs;
- camera permission deny/allow;
- the bottle deposit preview;
- the service calculations;
- the fee previews;
- favorites;
- update over a Revision 2 install (v2 → v3);
- backup/restore with v3 data.

## Deferred financial ledger boundaries

| Day | Scope |
|---|---|
| Day 2 (this) | Fee configuration, pure fee maths and previews, typed contracts only. No ledger tables, balances, postings, references, API, credentials or OTP. |
| Day 3 | Container (full/empty) stock and service supplies. |
| Day 4 | Sales with deposit liabilities and refunds, using rate snapshots, refundable quantity, no double refunds and atomic reversal. Manual GCash *payment* recording. |
| Day 6 | GCash cash-in/out transactions with manual confirmation. Snapshots of principal, fee, mode and provider fee. Cash and wallet ledgers with insufficient-funds checks, reversals and reconciliation. Provider fees are expenses. |

## Git status at Revision 3 (since committed by the owner as `32e71f2`)

- **Modified (39)**:
  - database (tables, app_database + generated code, identity);
  - routing and app modules;
  - outbox writer;
  - backup service;
  - home screen;
  - products (repository, payloads, models, errors, price list, form,
    detail, delete dialog, list, providers, error text);
  - settings screen;
  - l10n (ARB + generated);
  - `pubspec.yaml` / `pubspec.lock`;
  - 7 test files;
  - `README.md`, `docs/architecture.md`, `docs/day-02-manual-test-checklist.md`
    and this summary.
- **New**:
  - `lib/features/catalog/`, `lib/features/financial/`,
    `lib/features/scanner/`;
  - `lib/core/database/standard_units.dart`;
  - `drift_schemas/drift_schema_v3.json`;
  - `test/generated_migrations/schema_v3.dart`;
  - tests: `test/features/catalog/`, `test/features/financial/`,
    `test/features/scanner/`, `test/widgets/scanner_test.dart`,
    `test/widgets/catalog_ui_test.dart`, `test/support/fake_camera.dart`;
  - the Revision 3 plan.
- No databases, photos, backups, APKs or keystores are in the working tree.

Proposed commit (**not executed**; awaiting approval):

```text
feat: add offline product and service catalog
```

## Recommendations for Day 3 (inventory), not started

- Run the phone checklist first, especially scanning, the v2 → v3 update and
  backup/restore.
- Build the stock ledger on `stock_policy`: only *tracked* items get
  movements. Use barcode-assisted stock entry through the same
  `BarcodeCamera` adapter.
- Model full/empty containers for deposit items, and service supplies (for
  example, a plate consumed by paluto) as explicit movements, never inferred
  balances.
- Decide the merged-manifest permission question before any real-store build.
