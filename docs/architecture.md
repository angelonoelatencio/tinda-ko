# TindaKo — Architecture (Day 2, Revision 3)

TindaKo is an **offline-only Android app**. There is no backend, network
client, cloud SDK or Docker, and the main manifest declares **no permissions**
(no INTERNET, no broad storage). Plugins add only what they need: `CAMERA`
from mobile_scanner (and see the Day 2 summary, known issue 1, about the
merged release manifest). The app must launch and work with no internet and
no server configuration.

Day 2 adds product and category management, photos, an exact pricing
calculator, first-run store setup, a manual backup/restore and schema v2.
Revision 3 adds:

- a product **and service** catalog: kinds, units, service pricing, add-ons,
  packaging charges, bottle deposits and favorites;
- offline camera barcode scanning;
- Cash In / Cash Out fee configuration;
- schema v3.

## Layers

```text
mobile/lib/
  main.dart            Resolves data paths, recovers an interrupted restore,
                       opens the session, runs TindaKoRoot.
  root.dart            TindaKoRoot: owns the open session. A ProviderScope keyed
                       by "generation", so a restore can close the DB, swap the
                       files and reopen with every provider rebuilt.
  app.dart             MaterialApp(.router): theme, locale, text-size scaling.
                       Shows StoreSetupScreen until a real store is named.
  core/
    database/          Drift tables, AppDatabase (schema v3 + migrations),
                       StandardUnits (deterministic per-store unit IDs)
    identity/          IdentityService: one store + device, created once
    money/             Centavos: integer money, exact ₱ parsing and formatting
    routing/           GoRouter routes, AppModule (home tiles)
    session/           DataPaths, AppSession, WriteLock, RestoreJournal,
                       SessionController
    sync/              OutboxWriter, SyncRecorder (local outbox; no transport)
    text/              SearchText: normalized search keys
    theme/, widgets/   Theme, ModuleTile, StatusBanner, side drawer, confirm dialog
  features/
    dashboard/         Home screen (seven tiles; Presyo, Paninda, Paborito available)
    products/          domain: models, pricing, quantity units, errors
                       data: product/category repositories, photo storage and
                             picker, demo catalog, sync payloads
                       presentation: product list, form drawer, detail drawer,
                             delete dialog, pricing calculator, category list,
                             category form drawer, category delete dialog,
                             price lookup
    catalog/           domain: kinds, units, service pricing, add-ons, deposits,
                             line preview (pure, exact maths)
                       data: unit, add-on, deposit, favorites repositories;
                             CatalogDependents (retire links with an item);
                             outbox payloads
                       presentation: units (list/form/detail/delete), add-on
                             and deposit sections + drawers, line preview,
                             favorites screen, labels
    scanner/           domain: BarcodeCodes (forms, UPC-A ≡ EAN-13),
                             ScanCoordinator (pure state machine)
                       data: BarcodeCamera interface, MobileScannerCamera
                       presentation: scan screen, manual entry dialog
    financial/         domain: fee tiers and previews; future accounting
                             contracts (types only, no ledger)
                       data: FinancialRepository (services + fee tiers)
                       presentation: list, form with live preview, detail,
                             delete
    store/             StoreRepository (setup, rename), setup screen, rename drawer
    backup/            BackupService (archive, validation), BackupFiles
                       (system document picker), settings section
    settings/          Preferences
    placeholders/      Coming-soon screen for unbuilt modules
  l10n/                app_en.arb, app_fil.arb + generated classes
```

Widgets never run SQL. They read Riverpod providers that call repositories.
CRUD screens follow one pattern: the **list is the landing page**, each row has
a **3-dot menu** with every action (view details, edit, delete), **create/edit
and details open as side drawers**, and each action lives in its own file.

## Packages

| Concern | Package |
|---|---|
| Material widgets | `material_ui` (Flutter 3.50 moved Material out of `package:flutter`) |
| State | `flutter_riverpod` 3.x |
| Navigation | `go_router` |
| Local DB | `drift`, `drift_flutter`, `sqlite3` (SQLite) |
| IDs | `uuid` (v4) |
| Formatting | `intl` |
| Localization | `flutter_localizations` + `flutter gen-l10n` |
| App version | `package_info_plus` |
| Photos (Day 2) | `image_picker` (camera/gallery, no storage permission) |
| Backup file location (Day 2) | `file_picker` (Storage Access Framework save/open) |
| Backup archive (Day 2) | `archive` (zip, STORED entries), `crypto` (SHA-256) |
| Paths (Day 2) | `path`, `path_provider` |
| Barcode scanning (Revision 3) | `mobile_scanner` 7.5 with the **bundled** ML Kit model (offline, no Play services), behind `BarcodeCamera` |
| Scan sounds | `audioplayers` (bundled WAV assets; no permissions) |

## Local database

- One SQLite file per profile in the app documents directory:
  `<documents>/tindako.sqlite` (real) or `tindako_demo.sqlite` (demo). The path
  is **unchanged from Day 1**, so an app update opens the existing file.
- `PRAGMA foreign_keys = ON` on every connection.
- IDs are UUID v4. Timestamps are UTC epoch ms (`…_utc`). Money is integer
  centavos. Quantities are integer base units (piece, gram, milliliter). No
  floating point for business values.

### Schema v2 (diff from v1)

| Table | Change |
|---|---|
| `stores` | + `version` (≥ 1, default 1), `updated_at_utc?`, `setup_completed_at_utc?` |
| `app_settings` | + `last_backup_at_utc?`, `last_backup_file_name?` |
| `categories` | **new**: `id, store_id, name (1–60), normalized_name, created/updated_at_utc, version, deleted_at_utc`. Partial unique `(store_id, normalized_name) WHERE deleted_at_utc IS NULL`; unique `(id, store_id)` |
| `products` | + `category_id?` with composite FK `(category_id, store_id) → categories(id, store_id)`; + `search_text`; index `(store_id, category_id)`. Legacy text column `category` is **kept** (read-only, shown as "old category") |
| `product_variants` | + `cost_mode?` (`unit`/`bulk`), `unit_cost_centavos?`, `bulk_cost_centavos?`, `bulk_quantity?`, `packaging_cost_centavos?` with CHECKs (non-negative, bulk qty > 0, fields consistent with the mode) |
| `product_photos` | **new**: `id, store_id, product_id, relative_path, mime_type, size_bytes > 0, sha256, status (active/replaced/removed), timestamps, version, deleted_at_utc`. Composite FK to products; partial unique "one active photo per product" |
| `sync_outbox` | + `sequence` (unique, monotonic); `payload_version` is now 2 for new entries |

The exported schemas are in `mobile/drift_schemas/` (`drift_schema_v1.json`,
`drift_schema_v2.json`); generated migration helpers are in
`mobile/test/generated_migrations/`.

### Schema v3 (diff from v2; Revision 3)

v2 had already shipped, and an executed migration is never rewritten, so the
Revision 3 structures are a **new v2 → v3 step**.

| Table | Change |
|---|---|
| `products` | + `kind` (`merchandise`/`service`/`charge`, default merchandise), `stock_policy` (`tracked`/`not_tracked`, default tracked), `charge_class?` (`packaging`/`service_fee`/`other`; required iff kind is charge) |
| `unit_definitions` | **new**: standard (`code`) or owner (`label`, unique per store) units with `dimension` (count/mass/volume/time) and integer `factor` to the base unit (piece, gram, mL, minute). Standard units get deterministic UUID v5 IDs per store |
| `service_pricing` | **new**: one row per service/charge variant: `mode` (fixed / per_quantity / per_duration / manual), `unit_id?`, manual min/max |
| `addon_links` | **new**: parent product or variant → add-on variant; required, charge per unit/line, default/min/max quantity, order, active |
| `deposit_rules` | **new**: per variant; container label, deposit, containers per unit |
| `favorites` | **new**: per variant, `sort_order` |
| `financial_services` | **new**: provider label, direction (cash_in/cash_out), fee collection (added/deducted/separate), currency PHP, active |
| `fee_tiers` | **new**: `[lower, upper]` centavos, fixed and/or percent (basis points) with min/max |

All new tables are store-scoped, with composite `(id, store_id)` foreign keys,
`version`, timestamps and tombstones. The exported schema is
`drift_schemas/drift_schema_v3.json`.

### Migration policy

- `onUpgrade` validates the range, turns foreign keys **off**, runs each step in
  **one transaction**, then runs `PRAGMA foreign_key_check` and fails on any
  violation. If anything throws, the transaction rolls back and the file is
  left as it was (tested).
- v2 → v3: additive `ADD COLUMN` (with defaults and CHECKs) and `CREATE TABLE`;
  standard units are inserted for every store. A v1 file runs both steps in
  one open.
- v1 → v2: additive `ADD COLUMN` / `CREATE TABLE` / `CREATE INDEX`, except
  `products`, which is rebuilt with Drift's `TableMigration` (SQLite cannot add
  a table-level composite FK). All rows, IDs, versions and tombstones are
  copied. Outbox `sequence` is backfilled by `ROW_NUMBER()` over
  `(created_at_utc, rowid)`, preserving order. `search_text` is rebuilt.
  Existing real stores get `setup_completed_at_utc = NULL`, so the owner is
  asked to confirm the store name once.
- v3 → v4: three additive `app_settings` columns (scanner preferences)
  with defaults; no outbox rows (device preferences).
- A database **newer** than the app (`user_version > 4`) is refused with
  `UnsupportedSchemaException`; the file is not touched.
- There is **no destructive fallback** (never drop and recreate).

### Search

`watchPriceViews(query, filter, kinds)` normalizes the query with `SearchText`
(lower-case, Latin diacritics folded, e.g. `Ñ → n`, whitespace collapsed),
escapes `%`, `_`, `\`, and matches it against the precomputed
`products.search_text` (name | aliases | SKU | active barcodes). The optional
category filter is all / uncategorized / one category. The kind
filter (Paninda / Mga Serbisyo / Dagdag Bayad) narrows by `products.kind`.
`findByBarcode(code)` matches every equivalent form of a code (UPC-A ≡ EAN-13
with a leading 0; leading zeros kept) and returns *active*, *deleted* or
*unknown*. Soft-deleted rows are
excluded. With 1,000 products, the first list emission took 20 ms and a search
2 ms on the development PC (see the Day 2 summary).

### Writes and integrity

- Every write (product, category, store, photo, restore snapshot) runs under a
  shared async `WriteLock`, so a backup snapshot never sees a half-done edit.
- Product edits are **version-guarded** (`expectedVersion`); a stale edit fails
  with a clear message. Only changed rows are bumped; a no-op edit writes
  nothing.
- A product must keep at least one variant. Removed variants become
  tombstones.
- Deleting a product or size also retires, in the same transaction and with
  outbox entries, the add-on links, deposit rules, favorites and service
  pricing that point to it. The delete dialog names how many there are.
- Units in use may be renamed but not changed in dimension or factor, and
  cannot be deleted.
- SKUs and barcodes of deleted items stay **reserved** (never reused), so a
  future server cannot confuse them.
- Deleting a category that products use requires choosing where they go
  (another category or Uncategorized); products are never deleted with it.

## Pricing

`products/domain/pricing.dart` uses exact rational arithmetic (`BigInt`):

- Portion cost = unit cost, or bulk cost × portion ÷ bulk quantity, plus
  packaging per portion.
- Markup price = ⌈cost × (1 + p)⌉; margin price = ⌈cost ÷ (1 − p)⌉ (p < 100%).
  Rounding options: centavo, whole peso, ₱5, always **up**.
- Displayed costs round half away from zero; profit, margin and markup are
  computed from the exact cost.
- The calculator never writes. "Use this price" fills the form; only **I-save**
  stores it. Saving below cost needs a separate confirmation.
- Costs are shown only in Owner view, which is a display preference, not
  security.

## Catalog: services, add-ons, deposits (Revision 3)

- **Kinds**:
  - *Merchandise* is goods with a base unit. *Services* (paluto, printing,
    charging) and *charges* (plate, packaging, service fee) have a
    `service_pricing` row.
  - Stock policy defaults: merchandise is tracked; services and charges are
    not. Nothing moves stock before Day 3.
- **Service pricing** (`ServiceQuote`, exact rationals, half-up to the
  centavo):
  - *fixed*: rate × sessions;
  - *per quantity*: rate per unit (e.g. ₱3 per page);
  - *per duration*: rate per time unit × minutes (₱10/hour × 30 min = ₱5);
  - *manual*: an amount typed within optional bounds.
- **Add-ons**:
  - A link from a product (all sizes) or one size to another size of any
    kind.
  - A size-level link overrides a product-level link to the same target.
  - Links are not expanded recursively. Cycles, self links, duplicates,
    cross-store targets and deleted targets are refused.
- **Packaging**: the store's packaging **cost** (in the size cost) and a
  packaging **charge** the customer pays are different things. The line
  preview counts each once.
- **Deposits**: a rule per size (container label, deposit per container,
  containers per item). The preview shows sales, deposits held and the total
  after returned containers (2 × ₱15 + 2 × ₱5 − 1 × ₱5 = ₱35).
- **Line preview** (`LinePreview`, *Silipin ang presyo*) is a calculator only.
  POS (Day 4) will reuse the same domain code to build sale lines.
- **Favorites** are store-shared (outbox, backup), ordered by `sort_order`
  and hidden or retired with deleted items.

## Barcode scanning (Revision 3)

```text
scan screen ──> ScanCoordinator (pure) ──> lookup / form field
      │                 ▲
      ▼                 │ detections
BarcodeCamera  ◄── MobileScannerCamera (mobile_scanner, bundled ML Kit)
                   FakeCamera in tests
```

- The coordinator locks on the first valid code, so one vibration and no
  repeats. **I-scan ulit** re-arms it. A lookup that finishes after the user
  moved on is ignored. The torch is tracked.
- The screen stops the camera when the app is hidden or paused, and restarts
  it on resume.
- Formats: EAN-13, EAN-8, UPC-A, UPC-E, Code 128. Codes are digits/text as
  read; leading zeros are kept.
- Permission denied or no camera → a message and **I-type ang barcode**.
- Register (product form): the code fills the field, and replacing an
  existing code asks first. Nothing is saved until **I-save**.
- Lookup (Presyo):
  - active → details;
  - unknown → search, or a new product with the code filled in;
  - deleted → "cannot be sold".
- Automated tests use a fake camera. Optical decoding is validated by the
  owner on a phone.

### Dashboard scanning and feedback (schema v4)

- Home → **I-scan ang Barcode** pushes `BarcodeScanScreen<ScanLookupResult>`
  with a `ScanResolver`: resolve (`findByBarcode` + product), tone, and the
  result panel (known → price; unknown → register / link / scan again;
  deleted → reserved). Closing pops back to the dashboard.
- Without a resolver, the same screen is the code picker used by the product
  form and Presyo. Day 3 and Day 4 add their own resolvers.
- `ScanFeedback` plays one beep (found) or two (unknown) from bundled WAV
  assets via `audioplayers`, plus haptics, following the owner's settings in
  `app_settings` (schema v4: `scan_sound_enabled`, `scan_volume` 0–100,
  `scan_vibration_enabled`). A 600 ms gate and the coordinator lock prevent
  repeated sounds. Feedback failures never stop scanning.
- `ProductRepository.linkBarcode` attaches a scanned code to an existing
  size through the normal version-guarded edit (validation, duplicate
  checks, outbox).

## Cash In / Cash Out fees (Revision 3, configuration only)

- A financial service has a provider label (e.g. GCash), a direction and a
  fee collection mode. Its fee schedule is a list of tiers that must not
  overlap or leave gaps.
- `FeeSchedule.feeFor(principal, tiers)` gives the fee; `FeePreview` gives the
  cash and wallet movement and the fee income:
  - cash-in ₱500, fee ₱10 added → cash +₱510, wallet −₱500;
  - cash-out deducted → cash −₱490, wallet +₱500.
- `financial_contracts.dart` names the future accounting categories
  (merchandise / service / charge revenue, deposit liability, principal
  transfer, cash, wallet, provider fee expense) as types only.
- **Not built**: transactions, balances, ledgers, references, API,
  credentials, OTP, network. Those are Day 6.

## Photos

- Taken or chosen with `image_picker` (resized to ≤ 1200 px, quality 80), then
  checked by magic bytes (JPEG/PNG/WebP), size (≤ 3 MB) and a decode test.
- Stored in app-private storage: `<documents>/photos/<profile>/<uuid>.<ext>`,
  written as `.part` then renamed. Leftover `.part` files are removed at start.
- The database stores only the relative file name. Replacing or removing a
  photo marks the old row `replaced`/`removed` in the same transaction.
- Old files are deleted after commit only when no pending outbox entry refers
  to them. For a real store this means old photo files are kept for now (see
  known issues); demo files are deleted.

## Backup and restore

**Format**: a `.zip` with STORED (uncompressed) entries:

```text
manifest.json     format version, app version, schema version, profile,
                  store id/name, created time, product count, and the
                  SHA-256 + size of every other entry
database.sqlite   consistent snapshot (VACUUM INTO under the write lock)
photos/<uuid>.ext referenced photo files
```

**Backup**: snapshot → copy photos → write manifest → zip → re-open and verify
→ the owner picks where to save it (system document picker; no storage
permission) → `last_backup_at_utc` is recorded.

**Restore validation** (before anything is replaced): size limits, entry names
(no absolute paths, `..`, `\`, `:`, directories or symlinks), no duplicate,
unexpected, encrypted or compressed entries, all listed entries present and
nothing unlisted, SHA-256 match, schema not newer, same profile (demo/real),
same store, and every row of every store-scoped table belongs to that store.
An older snapshot is migrated **in staging**, then
`integrity_check`, `foreign_key_check` and photo references are verified.

**Restore swap**: the owner confirms (shows store, date and product count, and
warns that everything is replaced) → a verified safety backup of the current
data is kept in `<documents>/maintenance/<profile>/safety/` (last two) →
`SessionController.replaceData` closes the database and providers →
`RestoreJournal` moves current files to a "previous" generation and the staged
files in, using renames and a journal file → the app reopens. If the swap or
reopen fails, the previous generation is moved back. On the next start,
`RestoreJournal.recover()` finishes or rolls back an interrupted restore.

Backups are **not encrypted**; the UI says so.

## Demo data isolation

| Build | File | Seeded? |
|---|---|---|
| debug (default) | `tindako_demo.sqlite` | yes, idempotently, demo catalog |
| debug with `--dart-define=TINDAKO_DEMO=false` | `tindako.sqlite` | no |
| profile / release | `tindako.sqlite` | never |

The store row records `is_demo`; a demo file cannot be opened as a real store
or the reverse; demo photos live in their own folder; demo writes never enter
the outbox (`SyncRecorder` is disabled for demo); a demo backup cannot be
restored into a real store or the reverse.

## Sync readiness (no transport)

Every syncable write inserts the business rows **and** their outbox entries in
one transaction (store, category, product, product_variant, product_photo,
and from Revision 3 unit_definition, service_pricing, addon_link,
deposit_rule, favorite, financial_service, fee_tier).
Entries get a monotonic `sequence`; creates are recorded parent-first and
deletes children-first, so a future server can apply them in order. Deletes
are tombstones. Payloads carry `payload_version` 3 (older entries keep the version they were
written with). There is no retry worker,
transport or acknowledgement.

### Future protocol (to design with the backend; not built)

1. **Push** pending operations in `sequence` order; `operation_id` is the
   idempotency key.
2. **Acknowledge** durably before leaving `pending`; failures increment
   `retry_count` and back off.
3. **Pull** with a server-issued opaque cursor, never a device clock.
4. **Conflicts**: server revisions per entity; local `version` is not a server
   revision; tombstones travel as deletes.
5. **Ledgers**: financial and inventory events are immutable; corrections are
   reversals.
6. **Multiple devices**: offline inventory can temporarily diverge.

## Accessibility

- Body text 18sp, primary labels 20sp, prices 30sp; touch targets ≥ 48dp.
- The phone's font size is always respected; the in-app size only enlarges.
- Every screen and drawer scrolls; drawers take the full width under 600dp.
  Product list, form, calculator and detail drawers are tested at 320dp with
  200% text. So are the scan screen, favorites, units, the fee form
  and the price preview. Favorites and the scan screen also pass the
  tap-target, label and contrast guideline checks.
- Icons always have text or a tooltip; warnings (below cost, errors) are text,
  not color alone, and are announced as live regions.
- Owner/Simple mode is a **display preference only, not authorization**.
