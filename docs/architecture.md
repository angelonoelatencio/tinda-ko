# TindaKo — Architecture (Day 5)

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

Day 3 adds offline **inventory**: stock pools, an append-only ledger with
weighted average costing, stock in by barcode scan, counts, adjustments,
repacking, empty-bottle exchange, service supplies, low-stock status and
valuation (schema **v5**; see [Inventory](#inventory-day-3)).

Day 4 adds an offline **point of sale**: continuous scan-to-cart, search
and favorites, a persisted cart, cash and manually confirmed GCash
payments, refundable bottle deposits, receipt summaries, sales history,
daily totals and full reversals (schema **v6**; see
[Point of sale](#point-of-sale-day-4)).

Day 4.1 stabilizes the POS for store use: full-sale **compensating
returns**, **opening bottle deposits** from before the app, a read-only
day review, a **stock setup queue**, sighting-gap detection for continuous
scanning and **automatic product codes** (schema **v7**, outbox payload
**v6**; see [Point of sale, Day 4.1](#point-of-sale-day-41)).

Day 5 adds the offline **palista** (customer credit): customers, credit
sales with an optional payment now, repayments, opening debt, corrections
and undo on an append-only debt ledger, and safe cancellation of credit
sales (schema **v8**, outbox payload **v7**; see
[Palista, Day 5](#palista-day-5)). There is still no wallet, no GCash
API and no Day 6 cash-in/out.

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

### Schema v5 (diff from v4; Day 3)

Seven **new** tables; no existing table is altered and nothing is seeded.

| Table | Change |
|---|---|
| `inventory_items` | **new**: stock pool. `item_kind` product / finished / supply / container (CHECK: product kinds need `product_id`; supply/container need `label` and no product), `dimension` count / mass / volume, `reorder_threshold ≥ 0`, `active`, `initialized_at_utc?` (NULL = not counted yet), timestamps, version, tombstone. Composite FK `(product_id, store_id)`; unique `(id, store_id)` |
| `inventory_variant_maps` | **new**: size → pool, `quantity_per_unit > 0`; partial unique one live map per size |
| `inventory_balances` | **new**: derived cache per pool: `quantity ≥ 0`, `unknown_cost_quantity ≤ quantity`, `value_centavos ≥ 0` (0 if no known-cost stock), `last_sequence`, version |
| `inventory_documents` | **new**, append-only: `doc_type` (opening, receipt, adjustment, count, repack, container_exchange, cost_correction, reversal), reason, reference, notes, business date, device, `operation_id` (unique per store) + `payload_hash`, `reverses_document_id` (unique; self FK), waste quantity/value, `sequence` |
| `inventory_movements` | **new**, append-only: quantity / unknown-cost / value deltas (not all zero), after-values ≥ 0, size and per-unit snapshot, `sequence` unique per store; indexes (item, sequence), (document), (store, sequence) |
| `inventory_container_links` | **new**: drink size → empty-bottle pool, containers per unit |
| `inventory_supply_links` | **new**: service size → supply pool, quantity per service |

Snapshot: `drift_schemas/drift_schema_v5.json`.

### Schema v6 (diff from v5; Day 4)

Seven **new** tables, and one table rebuilt to widen a CHECK. Nothing is
seeded: there are no opening sales or deposit liabilities.

| Table | Change |
|---|---|
| `inventory_documents` | **rebuilt** (Drift `TableMigration`) so `doc_type` also allows `sale` and `deposit_refund`. Rows, IDs, sequences, payload hashes, the self FK and indexes are copied as-is |
| `sales` | **new**, append-only header. `operation_id` + `payload_hash` (unique per store), `receipt_number` (unique per store, never reused), `business_date` (Asia/Manila), `posted_at_utc`, device, currency `PHP`, merchandise / service / charge / deposit / total centavos (CHECK total = sum), `payment_method` cash/gcash, `line_count`, known cost + `cost_incomplete`, `inventory_document_id?` |
| `sale_lines` | **new**, immutable snapshots: `role` item/addon (`parent_line_id` self FK only for add-ons), name/label/SKU/barcode/kind/charge class, quantity, pricing mode, service quantity, unit price, amount; deposit: rule, container pool, label, rate, required = accepted + charged, deposit = charged × rate; cost known, unknown quantity, `cost_recorded` |
| `deposit_refunds` | **new**: line, containers, original rate, amount = containers × rate, method, business date, its `deposit_refund` stock document |
| `sale_reversals` | **new**: either a sale **or** a refund (unique each), reason (1–200 chars), reversed amounts, method, business date, stock document |
| `sale_payments` | **new**, signed money movements: `kind` sale / deposit_refund / sale_reversal / refund_reversal (sign CHECK per kind), method, tendered and change (cash only), `net_centavos`, reference ≤ 40 chars |
| `deposit_events` | **new**, signed liability per deposit line: collected / refunded / refund_reversed / sale_reversed |
| `sale_drafts` | **new**, local only (never in the outbox): the open cart (`lines_json`), its checkout `operation_id`, status open/completed/discarded; one open draft per store |

Rules SQL cannot express (a sale equals its lines; one sale payment; a line's
liability equals its events and is never negative) are enforced in the
posting transaction. They are also checked by `salesInconsistencySql`, which
runs in tests, `SalesRepository.reconcile()` and backup validation.

Snapshot: `drift_schemas/drift_schema_v6.json`; generated helpers in
`test/generated_migrations/schema_v6.dart`.

### Schema v7 (diff from v6; Day 4.1)

Five **new** tables and three tables rebuilt to widen CHECKs and add a
nullable `return_id`. Nothing is seeded: no opening deposits are invented.

| Table | Change |
|---|---|
| `inventory_documents` | **rebuilt**: `doc_type` also allows `sale_return` |
| `sale_payments` | **rebuilt**: kind `sale_return` (negative), new `return_id` FK; CHECK `(kind = 'sale_return') = (return_id IS NOT NULL)` |
| `deposit_events` | **rebuilt**: kind `sale_returned` (negative), new `return_id` FK with the same pairing CHECK |
| `sale_returns` | **new**, one per sale (unique `sale_id`), `operation_id` + `payload_hash`, reason, returned merchandise / service / charge / deposit / total, original `payment_method`, `original = recovered + unrecovered` cost (CHECK), `cost_incomplete`, business date (Manila), stock document |
| `sale_return_lines` | **new**, one per original sale movement (unique `movement_id`): disposition `restock` / `not_recoverable` / `empties_back`, quantities, value and unknown-cost quantity, the compensating movement |
| `deposit_opening_batches` | **new**, at most one per store: cohort count, totals, notes |
| `deposit_opening_cohorts` | **new**: empty-bottle pool, label snapshot, rate, opening containers, reference, notes |
| `deposit_opening_events` | **new**, signed and append-only: `opening`, `adjustment` (reason), `refund` (method, stock document), `refund_undo` (`reverses_event_id`, unique); amount = containers × rate |

A sale is never both reversed and returned. One unique index cannot span
two tables, so the guard is transactional (one `WriteLock`, one
transaction, both tables re-checked) and is also a rule in
`salesInconsistencySql`, which now checks returns (payment, header, lines
per movement, no deposit left owed) and opening cohorts (never below zero,
one opening event, rates, undo matches its refund).

The return-line FKs to `inventory_movements` are single-column because
movements have no `(id, store_id)` unique key.

Snapshot: `drift_schemas/drift_schema_v7.json`; helpers in
`test/generated_migrations/schema_v7.dart`. v1–v6 snapshots are unchanged.

### Schema v8 (diff from v7; Day 5)

Six **new** tables and three tables rebuilt with `TableMigration` (rows and
IDs copied). Nothing is seeded: the upgrade creates no customer or debt.

| Table | Change |
|---|---|
| `sales` | **rebuilt**: `payment_method` also allows `credit`; new `customer_id` (composite FK to `customers`) and `credit_centavos` (default 0). CHECKs: `credit_centavos <= total − deposit` (deposits are paid now), `(credit > 0) = (customer_id IS NOT NULL)`, `(payment_method = 'credit') = (credit > 0 AND credit = total)` |
| `sale_reversals`, `sale_returns` | **rebuilt**: method also allows `credit`; new `paid_refund_centavos`, `repayment_refund_centavos`, `credit_cancelled_centavos` (default 0; old rows get paid refund = total) |
| `customers` | **new**: name (1–80), optional alias / phone / notes, `credit_limit_centavos` (null = none, 0 = no new credit), `term_days` (1–365), cached `balance_centavos ≥ 0`, `version`, `archived_at_utc` tombstone |
| `customer_debt_events` | **new**, signed, append-only, one per operation: `operation_id` + `payload_hash` unique per store, store-wide `sequence`, kind (`sale_credit`, `opening`, `correction_up`, `correction_down`, `correction_undo`, `repayment`, `repayment_undo`, `sale_cancel`), reason, `reverses_event_id` (unique), business date |
| `customer_debt_obligations` | **new**, immutable: one per positive origin (sale / opening / correction), amount, business date, optional original and due dates; at most one per sale and one opening per customer |
| `customer_repayments` | **new**: amount applied, method, tendered and change (cash), reference (GCash) |
| `customer_debt_allocations` | **new**, append-only: event → obligation amounts; an undo adds negative rows with `reverses_allocation_id` (unique) |
| `customer_repayment_refunds` | **new**: money given back from a repayment, kind `undo` or `sale_cancel`, method, the reversal/return it belongs to |

`salesInconsistencySql` now also checks:
- the sale payment rule with credit (`total = paid now + credit`);
- the reversal and return breakdowns;
- every credit sale has its obligation, and a cancelled one has nothing
  left owed;
- each customer's cache equals Σ events and Σ outstanding, and is never
  negative;
- allocations never exceed an obligation or an event;
- undo pairs match;
- repayment refunds never exceed the repayment.

Snapshot: `drift_schemas/drift_schema_v8.json`; helpers in
`test/generated_migrations/schema_v8.dart`. The v1–v7 snapshots are
unchanged.

Index names are matched by an anchored prefix (`ix_<p>` / `ux_<p>`). A
`contains` match made the v6 `_refunds_` prefix also catch
`ix_repayment_refunds_*` before the table existed; this was found by the
migration tests and fixed.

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
- v4 → v5: `CREATE TABLE` and `CREATE INDEX` for the seven inventory tables
  only. Existing products get **no** pools or balances: stock is never
  invented, and a pool is "not counted yet" until its opening stock.
- v5 → v6: `inventory_documents` is rebuilt with `TableMigration` (inside
  the same transaction, foreign keys off, then `foreign_key_check`), then the
  seven sales tables and their indexes are created. Tested: v1–v5 → v6
  equals a fresh v6; a realistic v5 ledger and outbox are kept; a failing
  step rolls back to v5, including the rebuilt table.
- v6 → v7: `inventory_documents`, `sale_payments` and `deposit_events` are
  rebuilt with `TableMigration` (rows and IDs copied; `return_id` NULL),
  then the five Day 4.1 tables and their indexes are created. Tested: v1–v6
  → v7 equals a fresh v7; a populated v6 store (sale with deposit, refund,
  reversal, payments, events, draft, outbox v4/v5 rows) is kept byte for
  byte apart from the new column, with the ledger checks still clean; a
  failing step rolls back to v6.
- v7 → v8: `sales`, `sale_reversals` and `sale_returns` are rebuilt (old
  sales get `credit_centavos = 0` and keep their method; old cancellations
  get `paid_refund_centavos = total`), then the six palista tables and their
  indexes are created. Tested: v1–v7 → v8 equals a fresh v8; a populated
  v7 store (sales, GCash service sale returned, opening deposits, pending
  outbox) is kept with no invented debt and clean ledger checks; a failing
  step rolls back to v7; a v9 file is refused untouched.
- A database **newer** than the app (`user_version > 8`) is refused with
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
- From Day 3, a product or size that holds stock cannot be deleted. A
  product with a stock pool cannot change kind, stock policy or base unit.
  Deleting a zero-stock product deactivates its pools and keeps their
  history.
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
  `scan_vibration_enabled`). The coordinator lock and a short gate prevent
  repeated sounds. Feedback failures never stop scanning.

### Full-screen scanner and audio (Day 3.1)

**Layout.** One `BarcodeScanScreen` serves Dashboard, Presyo, the product
form and Inventory stock-in.

- The camera preview fills the screen (`BoxFit.cover`) behind a see-through
  app bar (Close, title, torch).
- A rounded **bottom sheet** over the camera holds the hint, **I-type ang
  barcode** and the result panel.
- The sheet fits its content and scrolls beyond a cap: 60% of the height
  when idle or picking, 85% for a result. It sits above the keyboard.

**Audio (TK-SCAN-001).**

- `DeviceScanFeedback` keeps **one `TonePlayer` per tone**.
- `AudioplayersTonePlayer` uses `ReleaseMode.release`, so each beep is a
  fresh prepare and never a stop → seek(0) → start of a finished, shared
  MediaPlayer. Audio focus is a transient duck-others request.
- `warmUp()` (called when a scanner opens) caches both clips.
- `play()` goes through the 300 ms gate. `preview()` (the Settings test
  buttons) skips the gate.
- Failures are logged in debug builds only, naming the tone and error,
  never the code or product.
- `scan_found.wav` has a 60 ms silent lead-in and a 180 ms 1,568 Hz tone,
  so the beep survives output start-up latency. `scan_unknown.wav` (two
  120 ms ≈ 370 Hz tones) is unchanged.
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

## Inventory (Day 3)

Code: `mobile/lib/features/inventory/` (`domain/stock_math.dart`,
`domain/inventory_models.dart`, `data/inventory_ledger.dart`,
`data/inventory_repository.dart`, `presentation/…`).

**Pools.** Stock is kept per **pool** (`inventory_items`), never per product
name. Pool kinds:

- **product**: one or more sizes of a tracked product. Several sizes on one
  pool means a shared bulk stock, such as oil sold by 250 mL and 500 mL from
  5 L. Availability per size is `floor(on hand ÷ size)` and is never added
  across sizes.
- **finished**: packs repacked in the store.
- **supply**: paper or cups used by services.
- **container**: empty returnable bottles.

Only `tracked`, `bulk_shared` and `prepared` merchandise can have pools.
Services, charges and `not_tracked` items never have stock. Quantities are
integer base units (piece, gram, mL) and values are integer centavos, with
`BigInt` intermediates and a 2^50 bound.

**Ledger.** Every change is a posted **document** with one or more
**movements**. Both are append-only and never edited or deleted. The balance
row is a cache: it is updated in the same transaction under its `version`,
and `reconcile()` checks it against the movements. Corrections are new
documents (adjustment, count, cost correction, reversal).

**Costing** (perpetual weighted average on carrying value):

- A receipt adds quantity and its actual total cost.
- An issue of `q` from `Q` takes `round_half_up(V × q ÷ Q)`, or all of `V`
  when `q = Q`.
- Stock with an unknown cost is tracked separately (`unknown_cost_quantity`)
  and never counted as ₱0. Issues take unknown and known stock in
  proportion. Any valuation that includes it is shown as **incomplete**.
- A cost correction is a value-only document with a required note.
- A repack allocates value to outputs by largest remainder.
- Explicit waste removes its share of value; it is not capitalized into the
  packs.
- A repack whose source mixes known and unknown cost is refused.

**Commands** (`InventoryLedger`):

- configuration: `createProductPool`, `createSupplyItem`, `updateItem`,
  `mapVariant` / `unmapVariant`, `linkContainer`, `linkSupply`;
- postings: `postOpening`, `receive`, `adjust`, `count`, `repack`,
  `exchangeContainers`, `correctCost`, `reverse`.

Each posting:

1. checks idempotency (`operation_id` and a SHA-256 of the canonical
   payload; a replay returns the first result, different content is
   refused);
2. re-reads the balances;
3. computes the deltas;
4. inserts the document, then the movements, then the outbox entries;
5. updates the balances under their versions;
6. marks pools initialized.

Any error rolls everything back.

**Locking and transactions.** The ledger takes no lock itself.
`InventoryRepository.post(fn)` holds the `WriteLock` and opens one
transaction. Day 4 checkout should call the ledger inside its own sale
transaction, so there is no nested lock and no second commit.

**Rules:**

- Opening stock is recorded once per pool. A zero opening initializes the
  pool without a movement.
- Before the first count, a pool shows "not counted yet". A receipt into
  such a pool needs an explicit **"the shelf was empty"**, which posts its
  own zero opening.
- Stock never goes below zero.
- A count carries the balance version it was based on, so a stale count is
  refused.
- An undo (reversal) is allowed once, never for openings or reversals, and
  only while the pool has no later movements.
- A product or size with stock cannot be deleted.
- Kind, stock policy and base unit lock once a pool exists.

**Bottles.** Full bottles are counted only in the drink's pool. Empties are
a separate container pool, linked to the drink sizes. A supplier exchange
receives full drinks and issues empties in one document. `deposit_rules`
stays customer-deposit configuration; deposits are not stock.

**Supplies.** A supply link (service size → supply pool, quantity per
service) is part of what one sale takes, together with the size's own pool
and its add-ons' pools. `ConsumptionGuard` (Day 3.1) refuses any
configuration in which one sale would take the same pool twice, whichever
link is created second:

- a supply link;
- an add-on link (`AddonError.duplicateConsumption`);
- a size mapped to a pool.

Inactive add-on links count. `previewConsumption` is the read-only Day 4
contract.

**Status and valuation.**

| Status | Meaning |
|---|---|
| not counted yet | uninitialized |
| out | initialized and 0 |
| low | `0 < quantity ≤ threshold`; a threshold of 0 turns it off |
| in stock | above the threshold |

Valuation sums the known value once per pool, grouped by kind, and flags
pools with unknown cost or not yet counted. It shows **current** value only;
it is not profit.

**UI.**

- Home → **Imbentaryo**, a list landing: scan stock in, multi-line stock in,
  low filter, search, and status and kind chips.
- Each item has a ⋮ menu of drawers.
- History is a paged screen with type filters and undo.
- Cost correction and valuation appear in owner mode only. This is a
  display preference, not authorization.

**Performance** (Windows PC, file SQLite, 10,220 movements):

| Operation | Time |
|---|---|
| Barcode lookup + stock | 11 ms |
| First history page | 4 ms |
| Low-stock filter | 17 ms |
| Valuation | 10 ms |

See the Day 3 summary for the full table.

## Point of sale (Day 4)

```text
features/sales/
  domain/  business_date (fixed UTC+8), sale_models (CartLine, SellableInfo,
           SaleError, limits), sale_quote (pricing + consumption plan),
           payment (cash/GCash settlement), sale_records (views, totals)
  data/    sales_catalog (read-only snapshot of sizes, pools, add-ons,
           deposits), sales_repository (drafts, checkout, refunds,
           reversals, history, totals), sales_integrity (consistency SQL)
  presentation/ pos_screen (/sell), pos_scan (continuous scanner panel),
           cart_line_drawer, product_search_drawer, checkout_drawer
           (+ SaleDoneScreen), sales_history_screen (/sales),
           sale_detail_drawer, deposit_refund_drawer, sale_reversal_drawer
```

**Quote.** `SaleQuote.build(cart, snapshot)` prices every line with the
existing calculators: `ServiceQuote.compute` for per-quantity, per-duration
and manual services, and the add-on rules (required, min/max, per unit or
per line). It also plans consumption:

- own pool × base quantity;
- supplies × quantity / service quantity;
- add-on pools and supplies.

Needs are summed **per pool across all lines**. If one line reaches the
same pool twice, the quote refuses it as `duplicateConsumption`; nothing is
silently reduced. A supply link on a per-duration service is refused as
`ambiguousSupply`. Tracked merchandise needs a counted pool
(`stockSetupNeeded`). A deposit needs a container link whose per-unit
count matches the rule (`depositSetupNeeded`). The cart UI and checkout
use the same function.

**Checkout** (`SalesRepository.checkout`) runs under the app `WriteLock`
in **one** transaction:

1. Replay: a known `operation_id` with the same payload hash returns the
   first result; a different payload is refused.
2. Re-quote from the database. If the total differs from what the
   attendant saw, it is refused as `quoteChanged`.
3. Settle the payment.
4. `InventoryLedger.postSaleStock`: one `sale` document. It issues every
   need with weighted-average cost (unknown-cost stock proportionally) and
   receives accepted empties at unknown cost.
5. Take the next receipt number.
6. Insert the sale, lines and add-ons with their cost snapshots, then the
   deposit events and the payment.
7. Complete the draft.

Every outbox entry is in the same transaction. Any throw, including from
the outbox writer, rolls everything back (tested at each stage).

**Deposits.** At sale: deposit = (required − empties accepted) × rate.
Accepted empties go into the empty-bottle pool. A refund is linked to a
sale line, at its original rate, never more than the bottles still charged
minus refunds in effect. It posts a `deposit_refund` stock receipt, a
negative payment and a `refunded` event together. Deposits are liabilities,
never revenue.

**Reversals.** Full sale only. It needs a reason and two physical
confirmations. It uses `InventoryLedger.reverse(fromSales: true)`, which
keeps the Day 3 rule: refused if any pool moved after the sale. It is
blocked while a deposit refund is in effect; undo the refund first.
Reversals count on their own business date. Sales-owned stock documents
cannot be undone from Inventory history (`ownedBySales`).

**Continuous scanning.** `ScanCoordinator.rearmContinuous()` resumes
scanning at once but ignores the accepted code while it stays in view. It
counts again once it has left the view (Day 4.1: after 1.5 s without a
sighting, since Android sends no empty frames; see below), or after an
explicit rearm or +1. Other codes are accepted immediately.
`ScanResolver.accept` adds the item only if the lookup is still current.
`toneOf` may return null, so items that need choices beep only once added.
The dashboard and inventory scanners do not use these options and behave
as before.

**Cart.** `CartController` (Riverpod) persists every change to
`sale_drafts` and re-prices against the current catalog and stock. Each
line remembers the amount the attendant saw. A changed price is flagged and
blocks Bayaran until accepted. No stock is reserved.

**Business date** is fixed at UTC+8 (Asia/Manila, no DST), whatever the
phone's time zone.

## Point of sale, Day 4.1

**Exact reversal vs return.** *Bawiin* (`reverseSale`) undoes a sale
exactly and is allowed only while none of its stock pools has moved since.
*Ibalik ang Binili* (`SalesRepository.returnSale(ReturnCommand)`) is the
compensating return for when they have. Both use one cancellation
entitlement: a sale is reversed **or** returned, never both. The return
drawer shows Bawiin first when it is still possible.

A return:

- refunds the **whole sale total** (goods, services, charges and deposits)
  with the **original method**, dated today in Manila (the original day keeps
  its sale; the return day's net sales go down);
- needs a reason (1–200 characters) and confirmations: goods received or
  confirmed unusable, money given back, and, when bottles are involved,
  deposits reviewed;
- asks, per **stock pool**, whether stock goes back (*Maibabalik sa Stock*)
  or not (*Hindi na Maibabalik sa Stock*). Supply pools never restock.
  Restock puts back the **exact** quantity, value and unknown-cost quantity
  the sale took (`InventoryLedger.postSaleReturnStock`), never today's price
  or average;
- gives back empties the customer left (issued at the current average) and
  cancels the deposit still owed (`sale_returned` events);
- is refused while a deposit refund of the sale is in effect, or when the
  empties to give back are not in stock (`ReturnPlan.block`).

Everything is one `WriteLock` + one transaction, idempotent by
`operation_id` + payload hash, and rolls back as a whole (tested at six
stages). `returnPlan(saleId)` reads what the drawer needs without writing.

**Opening deposits** (`DepositOpeningRepository`, owner mode, Sales →
Panimulang Deposito). Bottle deposits customers paid before TindaKo are
entered **once per store** as rate cohorts (empty-bottle pool, rate, count,
optional reference). Posting moves **no** cash, revenue or stock. Each cohort
has an append-only trail: signed adjustments with a reason (outstanding never
below zero), refunds (cash or GCash; the empties go into the pool at unknown
cost) and undo of a refund (only while that pool has not moved since).
Example: 12 × ₱5 = ₱60 owed; 3 returned → ₱15 paid out, +3 empties, ₱45
left (*Natitirang Deposito*).

**Daily totals and review.** `DailyTotals` adds returns (count, revenue,
recovered and unrecovered cost, incomplete cost), deposits cancelled by
returns, opening refunds by method (net of undo), opening adjustments, and
the liabilities still owed at the end of the day (sale-linked and opening,
separately). `cashMovementCentavos` is the day's net cash movement, **not**
a drawer count (opening cash and expenses are later scope). *Suriin ang mga
Benta* (`/sales/review`) shows these by day, read-only, with the result of
the sales and stock ledger checks. It never repairs anything.

**Stock setup queue.** `InventoryRepository.setupQueue()` lists tracked
products that cannot be sold yet: no pool, not counted, switched off, or
counted at zero. A shared pool is one row. *I-set ang Stock*
(`/inventory/setup`, from Imbentaryo and from the POS when a line needs
setup) reuses the Day 3 drawers: the pool form (own or shared stock, chosen
explicitly), then the opening count. After setup the scanned item is shown
as ready; it is added only when the seller taps Add. The cart is kept.

**Continuous scanning on phones.** mobile_scanner 7.5.0 on Android never
reports a frame with no barcode (`MobileScanner.kt` returns early when the
list is empty), so "left the view" cannot rely on empty frames. A held code
is re-reported about every 250 ms (`DetectionSpeed.normal`), so
`ScanCoordinator` treats a code as gone after **1.5 s without a sighting**
(`absenceGap`, injected clock). Empty frames and frames with other codes
still count where a platform sends them. Time alone never adds anything: a
new sighting is needed. **+1 pa** and **I-scan ulit** remain the explicit
way to add the same item again, and the added panel says so.

**Product codes.** `DriftProductRepository.createProduct` assigns the next
`TK-000001`-style code inside the create transaction when none is given:
the highest numeric `TK-` code ever used by the store (deleted products
included) plus one, skipping codes still taken. It is not a row count, so
deletes never cause reuse; a rolled-back create uses no number. Every
registration flow goes through it. Codes never change on edit, are not
entered by hand, are searchable, and are shown read-only to the owner as
*Code ng Paninda / Product Code*. UUIDs stay the identity.

## Palista, Day 5

**Code**: `lib/features/credit/`.
- `domain/credit_models.dart`: errors, limits, FIFO and limit math,
  `CreditInput`.
- `domain/customer_records.dart`: views and commands.
- `data/customer_ledger.dart`: lock-free writer used inside transactions.
- `data/customer_repository.dart`: customers, statements and postings
  under the app-wide `WriteLock`.
- `presentation/`: the palista screen, the customer form, detail and debt
  drawers, and the checkout panel.

**Ledger.** Every change to a debt is one signed event.
- A positive origin creates one immutable obligation.
- A reduction (repayment, downward correction, sale cancellation) is
  allocated oldest first: by obligation business date, then sequence.
- `balance = Σ events = Σ (obligation − allocations) ≥ 0`. The cached
  `customers.balance_centavos` is updated in the same transaction.
- Nothing is edited or deleted. An undo is a compensating event with
  negative allocations.

**Postings.** Each posting is one Drift transaction under the `WriteLock`,
idempotent by `(store_id, operation_id)` plus a SHA-256 payload hash (a
replay returns the first result).
- **Credit checkout** is part of `SalesRepository.checkout`. It is
  validated before any write: active customer; paid now ≥ deposit; paid
  now < total; limit `balance + credit ≤ limit`. A payment row is written
  only for money actually received. Revenue is recognized once, at the
  sale.
- **Repayment.** The attendant's FIFO preview is sent as `expected`. If
  the allocation under the lock differs, it is refused with
  `previewChanged`, and the drawer shows the new breakdown. Never more than
  the balance.
- **Undo of a repayment** refunds by its method. It is refused if an
  allocated obligation was cancelled, if part was already refunded, or if
  it was already undone.
- **Corrections**: up = a new obligation; down = a noncash allocation
  (undoable). Owner mode only, reason required.
- **Credit-sale reversal/return** checks
  `total = P (paid now) + R (repaid) + C (noncash) + D (still owed)`:
  - P is refunded by the sale method through the existing payment row;
  - R is refunded per repayment and method in
    `customer_repayment_refunds`;
  - D is cancelled with a `sale_cancel` event;
  - refused while C > 0.

**Reporting.** `DailyTotals`:
- adds credit-sale revenue, credit issued, opening debt, corrections, debt
  cancelled, collections and repayment refunds by method, and receivables
  outstanding at the end of the day;
- cash and GCash movement include collections minus repayment refunds.
  Credit itself is never money.

Sale summaries derive a settlement (`paid`, `credit`, `partlyPaid`,
`settled`) from the obligation; it is never stored.

**Outbox (payload v7).** New entity types:
- customer
- customer_debt_event
- customer_debt_obligation
- customer_repayment
- customer_debt_allocation
- customer_repayment_refund

A credit sale records the sale rows, then the debt event and the
obligation. A repayment records the event, the repayment and the
allocations. The cached `customers.balance_centavos` is not synced (it is
derived from the events, like inventory balances). The demo store writes
none.

**Privacy.** Customer names, phones and notes are never logged and never
printed on the sale receipt. Backups contain them unencrypted.

**UI rules.**
- The list is the landing page; row actions are in a three-dot menu.
- Create, edit and details are drawers.
- Owner mode shows limits, opening debt, corrections and undo (a display
  preference, not security).
- At 320 dp with large text the Cash / GCash / Utang choices stack
  vertically.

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
From v5, the inventory ledger is reconciled too: each cached balance must
equal the sum of its movements and the last movement's after-values, no
value may be negative, and every pool needs a balance row. Otherwise the
archive is refused as corrupt.
From v6, the sales ledger is checked as well (`salesInconsistencySql`).
A sale must equal its lines and have exactly one matching sale payment. A
reversed sale needs its reversal payment. Each deposit line's liability
must equal its events and never go negative. Refunds must use their
line's rate. The seven sales tables are in the store-scope check.
From v7 the five Day 4.1 tables are store-scoped too, and the same SQL
refuses a sale both reversed and returned, a return whose payment, header
or lines disagree, a returned sale that still owes deposits, and an
opening cohort that went below zero or whose events disagree. Older
backups are migrated to v7 in staging before any of these checks run.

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
deposit_rule, favorite, financial_service, fee_tier, and from Day 3
inventory_item, inventory_variant_map, inventory_container_link,
inventory_supply_link, inventory_document, inventory_movement, and from
Day 4 sale, sale_line, deposit_event, sale_payment, deposit_refund,
sale_reversal, and from Day 4.1 sale_return, sale_return_line,
deposit_opening_batch, deposit_opening_cohort, deposit_opening_event, and
from Day 5 customer, customer_debt_event, customer_debt_obligation,
customer_repayment, customer_debt_allocation, customer_repayment_refund).
Entries get a monotonic `sequence`; creates are recorded parent-first and
deletes children-first, so a future server can apply them in order. Deletes
are tombstones. An inventory document is recorded before its movements.
Cached balances are **not** synced; they are derived from movements.
Payloads carry `payload_version` 7 from Day 5 (6 from Day 4.1, 5 from Day
4, 4 from Day 3; older entries keep the version they were written with,
byte for byte).
A sale is recorded as: stock document, movements, sale, lines (parents
before add-ons), deposit events, payment. A return is recorded as: stock
document, movements, return, return lines, deposit events, payment.
Product codes (`TK-000001`) are not sync identifiers: rows are identified
by their UUIDs. Drafts write nothing. There is no retry worker,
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
  tap-target, label and contrast guideline checks. The inventory landing,
  adjustment and stock-in drawers are tested at 320dp with 200% text; the
  landing passes the tap-target and label checks.
- Icons always have text or a tooltip; warnings (below cost, errors) are text,
  not color alone, and are announced as live regions.
- Owner/Simple mode is a **display preference only, not authorization**.
