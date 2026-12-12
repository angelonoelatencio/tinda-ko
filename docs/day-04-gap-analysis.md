# TindaKo v2 — Day 4 Gap Analysis

**Plan:** [TindaKo_v2_Day_04_AI_Implementation_Plan.md](TindaKo_v2_Day_04_AI_Implementation_Plan.md)
**Date:** 2026-12-12

This file records the baseline as it was before Day 4 started, the gaps
between that baseline and the plan, and how each gap was closed or why it
was deferred.

## 1. Baseline as inspected

| Item | Plan said | Actually found | Effect on Day 4 |
|---|---|---|---|
| Last commit | Day 3 `aafa139`; Day 3.1 uncommitted | `e232f6f feat(scanner): enhance scan feedback with preview and warm-up features`: the owner had **committed Day 3.1**. Working tree clean | Matches the Day 3.1 code. Nothing was overwritten |
| Schema version | v5 | `currentSchemaVersion = 5`; v1–v5 snapshots in `mobile/drift_schemas/` | New step v5 → **v6**. No executed migration was changed |
| Tests | 315 passing | `flutter test --timeout 90s`: **315 passed** (01:44); `flutter analyze`: no issues | Baseline confirmed |
| Outbox payload | v4 | `OutboxWriter.payloadVersion = 4` | Bumped to **5** for new entries (see summary §3). Pending entries keep their version byte for byte |
| Inventory document CHECK | lacks `sale` | `doc_type IN (opening, receipt, adjustment, …, reversal)`; no `sale` | Rebuilt with `TableMigration` in v6 to add `sale` and `deposit_refund` |
| Ledger | lock-free, transaction-aware | `InventoryLedger` with `_post`, `_replay`, `reverse` (refuses after a later movement) | New `postSaleStock` for sale issues plus empty-bottle receipts. `reverse(fromSales: true)` for sales-owned documents |
| Scanner | reuse | `BarcodeScanScreen<T>`, `ScanResolver`, `ScanCoordinator` (lock and rearm), `ScanFeedbackGate` (300 ms) | Reused. Added an opt-in **continuous** mode (`rearmContinuous`, `accept`, `autoContinue`, `idle`). Non-POS behaviour is unchanged and its tests pass as before |
| Pricing | reuse calculators | `ServiceQuote.compute`, `AddonResolver`, `DepositPreview`, `ConsumptionGuard`, `LinePreview` | `SaleQuote` uses the same calculators and rules. A test reproduces each plan example |
| Backup | reuse | Staged validation, store-scope list, `inventoryInconsistency` | 7 new tables added to the store-scope list; new `salesInconsistencySql` check |
| Home modules | Magbenta / Mga Benta placeholders | `AppModule.sell` and `AppModule.sales` with `available: false` | Both made available. Two navigation-test assertions were updated as a result (summary §5) |
| Merged-manifest INTERNET | unresolved | Not touched | **Still unresolved.** No APK was built, so the merged manifest could not be inspected |
| Day 3.1 success beep | owner verification | Host tests check that the tone is invoked; nothing was heard on hardware | **Still unverified on a phone** |

## 2. Requirement-by-requirement

Status codes: **Done** = implemented and covered by automated tests.
**Partial** = implemented with a documented limit. **Deferred** = not built
today, with the reason given. **Owner** = needs the owner's phone or decision.

| Plan § | Requirement | Status | Where / note |
|---|---|---|---|
| 3 | Magbenta tile; price scanner kept separate | Done | `app_module.dart`, `home_screen.dart`; the Scan Barcode button still opens the price lookup |
| 3 | Today's sales on Home, no cost in Simple mode | Done | The **Mga Benta** tile shows today's net sales. Costs appear only in the sale detail and only in Owner mode |
| 3 | One draft per store, persisted, recovered, revalidated; no reservations; no outbox | Done | `sale_drafts` (unique open draft per store); `CartController.refresh` re-prices on entry and before payment |
| 3 | Completed sale not re-submitted after restart | Done | Draft `operation_id` = checkout key; replay returns the first sale (`drafts` tests) |
| 4 | Continuous full-screen scanning, add on scan, rearm | Done | `pos_scan.dart` + `ScanCoordinator.rearmContinuous` |
| 4 | Same stationary code needs absence or explicit rearm/+1; different code at once; not a timer | Done | Coordinator unit tests + `pos_test.dart` (held code ×5, empty frame, distinct codes) |
| 4 | Success tone only after an accepted addition | Done | `toneOf` may return null; panels call `controls.feedback` after an explicit add |
| 4 | Unknown: double beep, register/link/search/scan again/close; explicit add | Done | Unknown panel; the cart is kept in the database throughout |
| 4 | Deleted barcode: warning, no sale | Done | `pos-scan-deleted` panel (unknown tone) |
| 4 | Configurable item pauses for choices | Done | `SellableInfo.needsChoices` (quoted service, deposit, optional add-ons) → line drawer |
| 4 | Missing/uninitialized pool blocks; insufficient stock refused | Done | `stockSetupNeeded`, `insufficientStock` (no addition, double beep) |
| 4 | Torch, permission fallback, lifecycle, manual entry | Done | Unchanged shared scanner. Manual entry goes through the same resolver |
| 5 | Search by name/alias/SKU/barcode with stock hints | Done | Reuses `watchPriceViews`; hints from `SalesCatalog.stockHints` |
| 5 | Favorites, no duplicate storage | Done | Existing `favoritesProvider` (chips on the POS and in search) |
| 5 | Merge identical configurations only; +/−, edit, remove; confirm clear | Done | `CartLine.sameConfiguration`; quoted services never merge |
| 5 | Integer centavos, checked bounds; no discounts | Done | `SaleLimits`; total ≤ ₱10,000,000.00 |
| 5 | Stale price shown and must be confirmed | Done | `seenAmountCentavos`; Pay is disabled until **Use new prices**; the ledger also refuses `quoteChanged` |
| 6 | Services, add-ons, charges via existing calculators; plan examples | Done | `sale_domain_test.dart` / `sales_repository_test.dart` (₱22, ₱15, ₱5) |
| 6 | Ambiguous duration-based supply blocked | Done | `ambiguousSupply` |
| 7 | Shared pools aggregated across lines; alternatives not additive | Done | `SaleQuote.need` per pool; the shared-oil test |
| 7 | Repacked portions take finished stock only | Done | Repacked-oil test: ₱24 − ₱19.50 = ₱4.50 |
| 7 | Weighted-average cost; unknown cost kept separate | Done | Per-line `cost_known_centavos`, `cost_unknown_quantity`; `sales.cost_incomplete` |
| 8 | Double deduction rejected, not silently reduced | Done | Same pool reached twice in one line → `duplicateConsumption`. Two lines legitimately using one pool add up |
| 8 | Reuse `ConsumptionGuard` | Partial | The guard still validates links when they are configured (Day 3.1). Checkout applies the equivalent per-line rule to the actual consumption plan instead of calling the guard |
| 9 | Exchange at sale: deposit = (required − accepted) × rate; full −n, empty +k | Done | ₱35 / ₱30 / ₱5 test; empties are received at unknown cost |
| 9 | Matching container pool required | Done | `depositSetupNeeded` |
| 9 | Linked, partial refunds at the original rate; no over or double refund | Done | `refundDeposit`; repeat-refund, replay and over-refund tests |
| 9 | Sale reversal blocked by an active refund; refund reversal | Done | `hasRefunds`; `reverseRefund` |
| 10 | Cash tender ≥ total, change, quick buttons | Done | `SettledPayment`, `quickTenders`; checkout drawer |
| 10 | GCash: manual confirmation, optional reference, exact amount | Done | No network, API or credentials |
| 10 | Zero total needs explicit confirmation | Done | `zeroTotalNotConfirmed` |
| 10 | Single tender, no credit | Done | Owner decision D1 |
| 11 | One WriteLock + one transaction; idempotent by operation and hash | Done | `SalesRepository.checkout`; concurrent double-tap test |
| 11 | Rollback at every write stage incl. outbox | Done | 6 injected-failure tests (document, movement, sale, line, deposit event, payment) |
| 11 | Asia/Manila business date | Done | `BusinessDate` (fixed UTC+8) |
| 12 | Schema v6 tables, CHECKs, composite FKs, indexes | Done | 7 tables (summary §2) |
| 12 | Inventory document CHECK rebuilt safely | Done | `TableMigration`. Test: v5 data kept, FK check clean, `sale` accepted, rollback keeps v5 |
| 12 | `sale_line_charges` table | Partial (deviation) | Add-ons are `sale_lines` rows with `role = 'addon'` and `parent_line_id` (summary §3) |
| 12 | v1–v5 → v6 verified against fresh | Done | Schema verifier loop |
| 13 | History search: receipt, item, date, method | Done | Search, Today / Pick a date / All dates, Cash / GCash chips |
| 13 | Receipt summary labelled "not an official receipt" | Done | Sale-done screen and detail drawer (with store name) |
| 13 | Daily totals: gross, reversals, net, deposits, cash/GCash net, counts | Done | `DailyTotals`; cross-day reversal test |
| 13 | Share/copy receipt | Deferred | No safe existing share capability |
| 14 | Full reversal only, reason and confirmations, blocked after later stock moves | Done | `reverseSale`; `reversalUnsafe` test |
| 14 | Correction workflow for blocked reversals | Deferred | Needs an owner policy (D6) |
| 15 | Outbox order, demo suppression, no secrets | Done | Order test, demo test |
| 16 | Backup includes v6, validates sales; round trip and interruption | Done | `backup_sales_test.dart` (4 tests) |
| 16 | Duplicate operation IDs / receipt sequence | Done | Unique indexes (`ux_sales_operation`, `ux_sales_receipt`) and the integrity check during restore |
| 17 | EN/FIL, 320 dp at 200 %, large targets, semantics | Done | 124 new strings; narrow-phone widget test; 56–80 dp targets |
| 18 | Scenario matrix | Done | Every row has an automated test except "Airplane mode" (Owner). The app makes no network calls |
| 19 | Performance with 10,000 sales | Done | `test/performance/sales_10000_test.dart` (summary §6) |
| 21 | Beep audibility, merged manifest | Owner | Not verifiable without a device or an APK build |

## 3. Discrepancies reported

1. The plan said Day 3.1 was uncommitted. It was already committed as
   `e232f6f`. No action was needed.
2. The plan's illustrative `sale_line_charges` table was folded into
   `sale_lines`. Each add-on still has its own price, quantity, kind and
   cost snapshot, and the CHECKs tie it to its parent line.
3. **Upgraded stores**: tracked products without a counted stock pool
   cannot be sold until the owner sets up stock in Inventory. The POS
   explains this, as the plan requires ("not treated as unlimited"). It may
   surprise an owner on the first day after updating.
