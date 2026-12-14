# TindaKo — Day 4.1 Gap Analysis (POS Stabilization and Store Readiness)

**Plan:** [TindaKo_v2_Day_04_1_AI_Implementation_Plan.md](TindaKo_v2_Day_04_1_AI_Implementation_Plan.md)
**Date:** 2026-12-12

## 1. Baseline (inspected, not assumed)

| Item | Found |
|---|---|
| HEAD | `7aa6d64`. The owner committed Day 4 on top of `e232f6f` (Day 3.1) |
| Working tree | Clean apart from the untracked Day 4.1 plan |
| Schema | v6 (`AppDatabase.currentSchemaVersion = 6`), snapshots v1–v6 |
| Outbox | `payload_version` 5 (Day 4) |
| `flutter analyze` | No issues |
| `flutter test --timeout 90s` | Re-run as the baseline (result in the summary) |
| Toolchain | Flutter 3.50.1, Dart 3.14, mobile_scanner 7.5.0, Windows 11 host |

## 2. Findings that change the plan's assumptions

1. **Empty frames never arrive on Android.** In mobile_scanner 7.5.0
   (`MobileScanner.kt`), a frame with no barcode returns before the
   callback (`if (barcodeMap.isEmpty()) return`). Day 4's "count again
   after a frame without the code" therefore never happens on a phone. The
   same item scanned twice in a row needs **+1 pa** or **I-scan ulit**.
   With `DetectionSpeed.normal`, the plugin re-reports a held code about
   every 250 ms. A **gap in sightings** is therefore a reliable sign that
   the code left the view and came back.
2. **Sale lines are not linked to movements.** The sale document has one
   movement per consumption intent, and movements carry only the size. Two
   lines of the same service size, or shared pools, cannot be mapped back to
   a line with certainty. Return dispositions are therefore chosen **per
   stock pool** (all units of a pool restock, or none). This matches the
   plan's MVP rule to block mixed dispositions, and it prevents restocking a
   shared pool twice.
3. **`deposit_events` and `sale_payments` CHECKs** list fixed kinds and
   have no return reference. A return needs new kinds and a `return_id`.
   SQLite cannot alter a CHECK, so both tables are rebuilt with
   `TableMigration`, like `inventory_documents` in v6.
4. **The cancellation guard** across exact reversals and returns can't be a
   single unique index across two tables. It is a transactional guard (one
   `WriteLock`, one transaction, both tables re-checked), plus a rule in
   `salesInconsistencySql` and backup validation that refuses a sale with
   both.

## 3. Requirement map

| § | Requirement | Existing code | Change | Data impact | Tests |
|---|---|---|---|---|---|
| 4 | Full-sale compensating return when exact reversal is unsafe | `reverseSale` + `InventoryLedger.reverse(fromSales)` refuses when pools moved | `SalesRepository.returnSale(ReturnCommand)`, reason, physical / money / deposit confirmations, original method | New `sale_returns`, `sale_return_lines`; payment kind `sale_return`; deposit event `sale_returned` | Repository |
| 4 | One cancellation per sale | `ux_reversals_sale` | Guard in both paths + integrity rule | — | Repository (both orders, replay) |
| 5 | Restock at original cost; no current price/average | Movements hold exact value and unknown deltas | `InventoryLedger.postSaleReturnStock`: restock adds the original issued value and unknown quantity; empties back at current average | `inventory_documents.doc_type += sale_return` (rebuild) | Domain + repository (worked example ₱290/27) |
| 5 | Non-recoverable goods and consumed supplies | — | Disposition per pool; supply pools are always non-recoverable; unrecovered cost recorded | Return lines | Repository |
| 6 | Atomic, idempotent, rollback | Checkout pattern | Same pattern; failure injection through the outbox | — | Rollback stages |
| 7 | Opening deposit liabilities | None (no opening created in v6) | Batch with rate cohorts; adjustments; cohort refunds and undo | `deposit_opening_batches`, `_cohorts`, `_events` | Repository |
| 8 | Schema v7 | v6 | Additive tables + 3 rebuilds; payload v6 | Migration v6 → v7 | Migration (fresh equivalence, populated v6, rollback, newer refused) |
| 9 | Stock setup queue | `pool_form_drawer`, `opening_drawer` | Queue of tracked sizes without a counted pool; POS "I-set ang Stock" | None (reuses Day 3 commands) | Repository + widget |
| 10 | Continuous scanning on real devices | `_inView` cleared only by empty frames | Absence = no sighting for 1.5 s (injected clock) **and** keep +1 pa / I-scan ulit with a hint | — | Coordinator |
| 11 | Reconciliation and daily totals | `dailyTotals`, `reconcile()` | `DailyTotals` extended (returns, opening refunds by method, adjustments, liabilities still owed at the end of the day, recovered and unrecovered cost); read-only **Suriin ang mga Benta** screen with a date filter and the ledger checks (`salesIssuesProvider`) | — | Worked example, Manila midnight |
| 12 | UI / l10n | Sales history ⋮ menu | Return drawer, opening deposits screen, reconciliation screen, setup queue | — | Widget |
| 13 | Backup | v6 checks | New tables store-scoped; sales, return and opening checks | — | Backup round trip + refusal |
| 15 | Performance | 10,000-sale benchmark | Add returns and opening refunds | — | Perf |

## 4. Proposed accounting decisions (defaults, owner may change)

| # | Decision |
|---|---|
| R1 | A return refunds the **full sale total** (goods, services, charges and deposits) with the **original method**; no other method |
| R2 | Disposition is per **stock pool**. Supply pools (consumables) can't be restocked. Untracked lines and labour have nothing to restock |
| R3 | Empties accepted at the sale go **back to the customer**: issued from the empty-bottle pool at the current average. Not enough empties → refused |
| R4 | A sale with a deposit refund still in effect can't be returned (undo the refund first, as for reversals) |
| R5 | The return is dated **today** (Manila). The original day keeps its sale; the return day's net sales go down |
| O1 | Opening deposits: **one batch per store** with one or more rate cohorts. No revenue, no cash and no stock movement at posting. Skipping is simply not creating a batch |
| O2 | Opening corrections are **signed adjustments** with a reason; outstanding can never go below 0 |
| O3 | A cohort refund receives the empties at **unknown cost** into the cohort's empty-bottle pool. An undo is allowed only while that pool has not moved since |

## 5. Addendum: automatic product codes (SKU)

Requested mid-day: generate `TK-000001` codes and remove manual SKU entry.

| Item | Found | Decision |
|---|---|---|
| SKU column | `products.sku` NOT NULL, unique per store among non-deleted products (`ux_products_store_sku`) | Kept as is; **no schema change** |
| Entry points | Every product is created through `DriftProductRepository.createProduct` (manual form, unknown barcode, stock-in scan, POS registration, services and charges; sizes are variants of one product) | Generate the code there, so all flows are covered by one change |
| Generator | None (the form had a "generate" button using `suggestSku`) | `_nextProductCode()` inside the create transaction and the write lock: highest numeric `TK-` code ever used by the store (**deleted products included**), plus 1, skipping any code still taken. Not a row count, so deletes never cause reuse |
| Concurrency | Creates are serialized by `WriteLock` + one transaction | 25 concurrent creates give 25 distinct, consecutive codes (tested) |
| Rollback | A failed create rolls back the transaction | No gap is consumed (tested) |
| Existing data | Products keep their SKUs (typed codes, `DEMO-…`) | A typed `TK-000007` makes the next code `TK-000008`; non-numeric codes are ignored |
| Edit | The form could change the SKU | SKU is **immutable** on update (ignored by `updateProduct`) |
| UI | SKU field visible to everyone | Field and button removed; owner mode shows it read-only in product details as **Product Code / Code ng Paninda**; simple mode hides it |
| Identity | UUID primary keys | Unchanged: the UUID stays the permanent identity. Codes are display and search aids, **not sync identifiers** |
| Search, backup, outbox | SKU is in `search_text`, backups and the product payload | Unchanged; restore continues the numbering from the restored data |

Open point: if several phones ever create products for one store, codes
from different devices could collide when merged. A device prefix or
server-assigned codes should be decided with the sync design (Day 9+).
