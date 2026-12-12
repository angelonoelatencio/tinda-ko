# TindaKo — Day 4 Summary (Offline POS and Checkout)

**Plan:** [TindaKo_v2_Day_04_AI_Implementation_Plan.md](TindaKo_v2_Day_04_AI_Implementation_Plan.md)
**Date:** 2026-12-12 · **Baseline:** `e232f6f` (Day 3.1), schema v5, 315 tests
**Gap analysis:** [day-04-gap-analysis.md](day-04-gap-analysis.md) ·
**Owner checklist:** [day-04-manual-test-checklist.md](day-04-manual-test-checklist.md)

Nothing is committed or pushed. No APK, app bundle, signing, `flutter run`
or device install was done. Day 5 was not started.

## 1. What was built

- **Magbenta (`/sell`)**: a large **I-scan ang paninda** button, **Hanapin ang
  paninda** (search with stock left) and favorite chips. Cart cards have
  +/−, a ⋮ menu (Baguhin / Alisin) and the line total. A sticky total and
  **Bayaran** sit at the bottom, and **Burahin ang cart** asks first. The
  cart lives in `sale_drafts`, so it survives restarts. It is re-priced on
  entry and before payment, and changed prices must be accepted.
- **Continuous scanning**: each simple item is added as it is scanned, with
  one beep, and scanning continues at once. A code held in view is ignored
  until it leaves the view or the attendant taps **+1 pa** / **I-scan ulit**.
  A different code is accepted immediately. Items that need choices
  (services with an amount, deposits, optional add-ons) pause for a choices
  drawer and beep only once added. Out-of-stock, missing setup, unknown and
  deleted codes give two low beeps and add nothing. Unknown codes offer
  register, link or **search instead**, and the item is added only after an
  explicit tap.
- **Checkout**: one method per sale.
  - Cash: amount received, quick buttons (exact amount, then ₱20–₱1,000),
    "Kulang pa ng …", and a large **Sukli**.
  - GCash: the attendant ticks "Tiningnan ko sa GCash app…"; a reference
    is optional. There is no network, API or credentials.
  - A ₱0 total needs an explicit tick.
  - The sale-done screen shows the receipt number, the change to give, the
    "not an official receipt / BIR invoice" note, and **Tingnan ang
    detalye** (an itemized summary with the store name).
- **Deposits**: at the sale, "Ilang bote ang ibinalik?" (default 0). Deposit
  = (required − accepted) × rate. Accepted empties go into the empty-bottle
  pool. **Isauli ang deposito** refunds part or all of a sale line's bottles
  at the original rate, and needs both physical confirmations.
- **Mga Benta (`/sales`)**:
  - The list is the landing page, with search (receipt number or item),
    date chips (Today / Pick a date / All dates) and Cash / GCash chips.
  - Each row has a ⋮ menu: View details, Refund deposit, Reverse sale. Each
    opens a drawer.
  - A daily card shows net sales (gross and reversals when there are any),
    Cash (net), GCash (net) and deposits held.
  - The detail drawer shows the refunds and **Bawiin ang pagsauli** (undo
    refund).
- **Reversal**: full sale only. It needs a reason plus "items back" and
  "money returned". It is refused if stock moved after the sale, or while a
  deposit refund is in effect.
- **Home**: Magbenta and Mga Benta are available. The Mga Benta tile shows
  today's net sales. The dashboard **Scan Barcode** button is still the
  price lookup only.
- **Ledger** (`SalesRepository`): one `WriteLock` plus one transaction per
  posting, idempotent by `(store_id, operation_id)` + payload hash, with a
  re-quote and stock re-check inside the transaction. Business date is
  Asia/Manila (fixed UTC+8). See [architecture](architecture.md#point-of-sale-day-4).

## 2. Schema v6 (diff from v5)

Seven new tables: `sales`, `sale_lines`, `deposit_refunds`,
`sale_reversals`, `sale_payments`, `deposit_events` and `sale_drafts`.
`inventory_documents` was rebuilt so its type CHECK allows `sale` and
`deposit_refund`. Nothing is seeded. Full column list:
[architecture § Schema v6](architecture.md#schema-v6-diff-from-v5-day-4).
Snapshot: `mobile/drift_schemas/drift_schema_v6.json`; helpers:
`mobile/test/generated_migrations/schema_v6.dart`. Migrations v1–v5 are
unchanged.

## 3. Decisions and deviations

| # | Decision | Why |
|---|---|---|
| 1 | **Add-ons are `sale_lines` rows** (`role = 'addon'`, `parent_line_id`) instead of a separate `sale_line_charges` table | They need the same snapshots: price, quantity, kind, cost. CHECKs tie the role to its parent, and history groups them under the item |
| 2 | **Outbox `payload_version` 5** for every new entry, sales and inventory alike | New entity types plus a widened inventory document type. Pending entries are not rewritten; the v5 → v6 test checks that they keep version 4 |
| 3 | **Empties received at a sale or refund have unknown cost** | The deposit is a liability, not the bottle's value. No artificial profit |
| 4 | **Tracked items need a counted pool** to be sold | Plan §4/§7: never treat stock as unlimited. Upgraded stores must set up stock first (see known issue 3) |
| 5 | **Supplies on per-duration services are refused** (`ambiguousSupply`) | Plan §6: block instead of guessing a per-minute consumption |
| 6 | **A line that consumes nothing** (labour, untracked) has `cost_recorded = 0`, which marks the sale's cost **incomplete** | Its profit is never claimed as complete |
| 7 | **Sales-owned stock documents cannot be undone from Inventory** (`ownedBySales`) | Undoing them there would leave the money and deposits behind |
| 8 | **Reversals count on their own business date**; the original day keeps its sale | Plan §13 |
| 9 | **Double deduction** is detected per line on the actual consumption plan (same pool reached twice), not by calling `ConsumptionGuard` | The guard validates configuration (Day 3.1). Checkout must also catch conflicts already stored. Two lines that legitimately share a pool still add up |
| 10 | **Scan of a deposit item always pauses** for "how many empties" | Plan §9 says default 0 unless the seller confirms. Pausing makes the choice explicit |
| 11 | `ScanResolver.toneOf` may now return **null** (no sound yet), and panels can play a tone through `ScanControls.feedback` | So the success tone means "added". Existing resolvers are unaffected |

## 4. Files

**New** (`mobile/`):
- `lib/features/sales/domain/{business_date, sale_models, sale_quote, payment, sale_records}.dart`
- `lib/features/sales/data/{sales_catalog, sales_repository, sales_integrity}.dart`
- `lib/features/sales/presentation/{sales_providers, sales_format, pos_screen, pos_scan, cart_line_drawer, product_search_drawer, checkout_drawer, sales_history_screen, sale_detail_drawer, deposit_refund_drawer, sale_reversal_drawer}.dart`
- `drift_schemas/drift_schema_v6.json`, `test/generated_migrations/schema_v6.dart`
- Tests: `test/features/sales/sale_domain_test.dart`,
  `test/features/sales/sales_repository_test.dart`,
  `test/features/backup/backup_sales_test.dart`, `test/widgets/pos_test.dart`,
  `test/performance/sales_10000_test.dart`, `test/support/sales_fixture.dart`
- Docs: this file, `day-04-gap-analysis.md`, `day-04-manual-test-checklist.md`

**Changed**:
- Database: `core/database/tables.dart`, `app_database.dart`
  (+ regenerated `.g.dart`).
- Sync: `core/sync/outbox_writer.dart` (entity types, version 5).
- Routing: `core/routing/app_router.dart`, `app_module.dart`.
- Home: `features/dashboard/presentation/home_screen.dart`.
- Backup: `features/backup/data/backup_service.dart`.
- Inventory:
  - `inventory_ledger.dart`: `postSaleStock`, `reverse(fromSales:)`;
  - `inventory_models.dart`: sale document types, `ownedBySales`,
    `SaleStockLine`;
  - `inventory_format.dart`.
- Scanner:
  - `scan_coordinator.dart`: `rearmContinuous`;
  - `barcode_scan_screen.dart`: `accept`, `autoContinue`, `idle`, `title`,
    `scanNext`, `feedback`.
- l10n: ARB files and generated files (124 new EN/FIL strings).
- README and `docs/architecture.md` (the repository has no separate roadmap
  file; the README status block was updated).

**Tests updated for the version bump** (no assertion weakened):
- `migration_test.dart`: the verifier targets v6, and the v1 fixture
  expects `currentSchemaVersion`.
- `backup_restore_test.dart`: three v5 interruption tests expect
  `currentSchemaVersion`.
- `inventory_repository_test.dart`: inventory entries carry payload
  version 5.
- `app_navigation_test.dart`: Magbenta and Mga Benta are no longer "Hindi
  pa available"; a new test opens both. Palista is still checked as
  unavailable.
- `fake_camera.dart`: `emitNone()` for an empty frame.

## 5. Commands and results (Windows 11, Flutter 3.50.1, Dart 3.14)

| Command | Result |
|---|---|
| Baseline `flutter analyze` / `flutter test --timeout 90s` | No issues / **315 passed** (01:44) |
| `dart run build_runner build --delete-conflicting-outputs` | 278 outputs written |
| `dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/` | `drift_schema_v6.json` |
| `dart run drift_dev schema generate drift_schemas/ test/generated_migrations/` | 7 files |
| `flutter gen-l10n` | OK |
| `dart format lib test integration_test` | 201 files, 4 changed |
| `flutter analyze` | **No issues found** |
| `flutter test test/features/sales` | 25 domain + 35 repository = **60 passed** |
| `flutter test test/core/database/migration_test.dart` | **16 passed** (incl. v5 → v6 data and rollback) |
| `flutter test test/features/backup/backup_sales_test.dart` | **4 passed** |
| `flutter test test/widgets/pos_test.dart` | **9 passed** |
| `flutter test test/performance/sales_10000_test.dart` | **1 passed** (03:38) |
| `flutter test --timeout 90s` (full) | **398 passed** (05:23), 0 failed: 315 baseline + 83 new. In that run the 10,000-sale check took 249 s to post; median checkout 19 ms, 10-line checkout 36 ms |

Not run, as instructed: APK/AAB builds, signing, `flutter run`, installs,
emulator or device tests.

## 6. Performance (host PC, file SQLite, not a phone)

Dataset: 1,000 tracked products with barcodes, 1,000 pools with opening
stock, then **10,000 posted sales** (1–3 lines each, ¾ cash and ¼ GCash,
over 100 business days). That is about 20,000 sale movements plus 1,000
openings, and outbox on.

| Measure | Result | Target |
|---|---|---|
| Scan lookup (barcode → sellable, stock, deposits) | **2 ms** | < 200 ms |
| Quote 10 lines | 2 ms | — |
| Checkout 10 lines (one transaction) | **35 ms** | < 1 s |
| Checkout 1–3 lines, median / p95 | 16 / 23 ms | — |
| First history page (100 rows) | **11 ms** | < 1 s |
| History search by receipt / by item | 31 / 31 ms | — |
| Daily totals (today / a busy past day) | **2 / 1 ms** | < 1 s |
| Sales ledger reconciliation | 102 ms | — |
| Backup archive (create + verify) | 5.4 s | — |
| Restore validation incl. sales check | 3.4 s | — |
| Posting 10,000 sales in total | 194 s | — |

The archive for this dataset is about **99 MiB**: the outbox holds a full
JSON row for every sale entity. That is fine on a phone, but restore will
grow with history (see known issue 7). The test adds about 3.5 minutes to
the full suite; use `--exclude-tags performance` to skip it.

## 7. Known issues and open decisions

1. **Merged-manifest permissions** (Day 2 known issue): **not resolved**.
   The source `main` manifest declares no permissions. Only the `debug` and
   `profile` manifests add INTERNET, for Flutter tooling. No APK was built,
   so the merged release manifest could not be checked. The owner must
   verify it.
2. **Success beep audibility** (Day 3.1): still **unverified on hardware**.
   Tests check only that the tone is requested.
3. **Upgraded stores**: tracked products with no counted pool cannot be sold
   until stock is set up in Imbentaryo. The POS says so, but expect this on
   day one.
4. **Discounts, split payments and credit** are not built (D1, D2). Credit
   is Day 5 and needs approval.
5. **Correction workflow** when a reversal is refused (stock moved): the
   owner can only adjust stock by hand. A policy is needed (D6).
6. **Receipt sharing or printing**: not built, and there is no fiscal
   invoice.
7. **Backup size** grows with sales (about 10 KiB per sale, mostly outbox
   JSON). Outbox pruning needs the future sync acknowledgement.
8. **Owner mode is not security**: anyone can switch modes (PIN is Day 8).
9. **Filipino wording** of the new strings follows plan §17 where given.
   Please review the rest, for example "Hanapin na lang ang paninda" and
   "Hawak na deposito".
10. **Absence detection** depends on the phone's scanner reporting frames
    with no code. If it does not, the same code simply waits for **+1 pa**
    or **I-scan ulit** (checklist §2).
11. Nothing was tested on a phone: camera, audio, vibration, real text
    scaling, airplane mode and a real v5 upgrade are in the
    [owner checklist](day-04-manual-test-checklist.md).

**Owner decisions requested** (proposed defaults are implemented):

| | Decision | Default implemented |
|---|---|---|
| D1 | Split tender | One method per sale |
| D2 | Discounts or price overrides | None |
| D3 | Deposit refunds without a receipt | Not allowed (linked to a sale line) |
| D4 | Opening deposit liability for bottles already out | None created |
| D5 | Business day | Asia/Manila calendar day (midnight) |
| D6 | Reversal after later stock movement | Refused; owner adjusts stock |
| D7 | Container cost | Empties at unknown cost |

## 8. Git status (not committed)

Modified: 27 tracked files (listed in §4). New: the `lib/features/sales/`
and `test/features/sales/` folders, `drift_schema_v6.json`,
`schema_v6.dart`, `backup_sales_test.dart`, `pos_test.dart`,
`sales_10000_test.dart`, `sales_fixture.dart`, and the three Day 4 docs.
No APKs, keystores, databases, photos or secrets were added.

**Proposed commit message** (for the owner to use; not run):

```text
feat(pos): add offline checkout, payments and refundable bottle deposits

- Schema v6: sales, sale lines (with add-ons), payments, deposit events,
  deposit refunds, reversals and local cart drafts; inventory documents
  rebuilt to allow sale and deposit_refund (non-destructive TableMigration)
- Atomic, idempotent checkout under one write lock and transaction:
  re-quote, stock issue (weighted average), empties receipt, receipt
  number, payment and outbox; rollback on any failure
- Continuous POS scanning (held code ignored until it leaves the view;
  success beep only once added), search, favorites, persistent cart
- Cash with change and manually confirmed GCash (no network)
- Refundable bottle deposits: exchange at sale, linked partial refunds at
  the original rate, refund and full sale reversal with ledger safeguards
- Sales history, receipt summary (not an official invoice), Asia/Manila
  daily totals; backup validation of the sales ledger
- Outbox payload version 5; EN/FIL strings; tests and 10,000-sale perf check
```
