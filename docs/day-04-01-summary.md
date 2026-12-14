# TindaKo — Day 4.1 Summary (POS Stabilization and Store Readiness)

**Plan:** [TindaKo_v2_Day_04_1_AI_Implementation_Plan.md](TindaKo_v2_Day_04_1_AI_Implementation_Plan.md)
**Gap analysis:** [day-04-01-gap-analysis.md](day-04-01-gap-analysis.md)
**Owner checklist:** [day-04-01-manual-test-checklist.md](day-04-01-manual-test-checklist.md)
**Baseline:** HEAD `7aa6d64` (Day 4), schema v6, 398 passing tests.
**Status:** not committed. No APK, signing, device install or Day 5 work.

## 1. What was built

- **Ibalik ang Binili (Return Sale)**: a full-sale compensating return for
  when the exact reversal (Bawiin) is no longer safe because stock moved.
  It refunds the whole total with the original method, dated today
  (Manila). Per stock pool, the seller chooses **Maibabalik sa Stock**
  (exact original quantity, value and unknown-cost quantity) or **Hindi na
  Maibabalik sa Stock**; supplies never restock. Empties left at the sale go
  back to the customer and the deposit still owed is cancelled. One
  cancellation per sale across reversal and return. Atomic and idempotent,
  with rollback tested at six stages. Reached from the sales history ⋮ menu;
  the drawer offers Bawiin first when still possible.
- **Panimulang Deposito (opening bottle deposits)**, owner mode: one entry
  per store with up to 20 rate cohorts. No cash, revenue or stock at
  posting. Cohort refunds (cash or GCash; empties in at unknown cost), signed
  adjustments with a reason (never below zero), and undo of a refund while
  the bottle pool has not moved. List screen, entry, refund, adjust, detail
  and undo drawers.
- **Suriin ang mga Benta (Review Sales)**: a read-only day view (date
  filter) of sales, reversals, returns, net sales, cash and GCash, opening
  refunds, deposits collected, refunded, cancelled and still owed (sales and
  opening separately), return costs (owner), and the ledger checks. The
  cash figure is labelled as net movement, not a drawer count.
- **Daily totals** include returns and opening-deposit activity; the
  history shows **Ibinalik** and the sale detail shows the return.
- **I-set ang Stock**: a queue of tracked products that cannot be sold yet
  (no pool, not counted, off, zero stock), from Imbentaryo and from the POS
  (scan panel and cart banner). It reuses the Day 3 pool and opening
  drawers. After setup the item is ready and added only on Add; the cart is
  kept.
- **Continuous scanning on Android**: a held code is treated as gone after
  **1.5 s without a sighting**, because mobile_scanner 7.5.0 never sends
  empty frames on Android (gap analysis §2.1). +1 pa / I-scan ulit stay, with
  a hint on the added panel.
- **Automatic product codes** (addendum): `TK-000001` codes generated in the
  create transaction for every registration flow, skipping existing and
  deleted codes; no manual SKU entry; immutable; owner-only **Code ng
  Paninda / Product Code** in details. No schema change.
- **Schema v7** and outbox **payload v6**; backup validation and store-scope
  checks for the new tables.

## 2. Schema v7 (diff from v6)

Rebuilt (rows and IDs copied): `inventory_documents` (doc type
`sale_return`), `sale_payments` (kind `sale_return`, `return_id`),
`deposit_events` (kind `sale_returned`, `return_id`). New: `sale_returns`,
`sale_return_lines`, `deposit_opening_batches`, `deposit_opening_cohorts`,
`deposit_opening_events`. Details:
[architecture](architecture.md#schema-v7-diff-from-v6-day-41). Snapshot
`drift_schemas/drift_schema_v7.json`; v1–v6 snapshots unchanged (verified
with git). Earlier migrations were not rewritten.

## 3. Decisions (defaults implemented; owner may change)

| # | Decision |
|---|---|
| R1 | A return refunds the **full total** (incl. deposits) with the original method only |
| R2 | Back-to-stock choice is **per stock pool**, not per line (sale movements are per pool); supply pools never restock |
| R3 | Empties accepted at the sale go back to the customer; not enough empties → refused |
| R4 | A deposit refund in effect blocks the return until undone |
| R5 | A return is dated today (Manila); the original day is unchanged |
| O1 | Opening deposits: one batch per store; no cash, revenue or stock at posting |
| O2 | Corrections are signed adjustments with a reason; never below zero |
| O3 | Opening refunds take empties in at unknown cost; undo only while the pool has not moved |
| S1 | Scan absence = 1.5 s without a sighting (one constant, `ScanCoordinator.defaultAbsenceGap`) |
| S2 | After stock setup from the POS, the item is shown ready, never added automatically |
| P1 | Product codes: highest `TK-` number ever used + 1 (deleted included), not a row count; no persistent sequence table needed |

## 4. Files

New: `deposit_opening_repository.dart`, `sale_return_drawer.dart`,
`opening_deposits_screen.dart`, `opening_batch_drawer.dart`,
`opening_action_drawers.dart`, `opening_detail_drawer.dart`,
`sales_review_screen.dart`, `stock_setup_screen.dart`, the v7 snapshot and
helpers, and the tests `sale_return_test`, `deposit_opening_test`,
`daily_reconciliation_test`, `stock_setup_test`, `product_code_test`.

Changed: schema (`tables.dart`, `app_database.dart` + generated), outbox
(payload v6, new entity types), inventory ledger / repository / models
(return stock posting, setup queue), sales repository / integrity / models
/ records (returns, totals, summaries), backup validation, router, POS,
history, sale detail, product form and detail, scanner coordinator, EN/FIL
ARB, and the tests listed in §5. Docs: this summary, the gap analysis, the
owner checklist, README and architecture.

## 5. Commands and results (Windows 11, Flutter 3.50.1, Dart 3.14)

| Command | Result |
|---|---|
| `dart run build_runner build`; `drift_dev schema dump` / `generate` | OK (v7 snapshot and helpers) |
| `dart format lib test integration_test` | Formatted (1 file changed on the last pass) |
| `flutter analyze` | **No issues** (after removing 3 unused test imports and 1 unused variable) |
| `flutter test --timeout 90s`, run 1 (full suite, 6 min 24 s) | **466 passed, 1 failed**: `price_lookup_test` expected the SKU in simple mode, which the addendum now hides. The assertion was updated to expect it hidden; that file and every other edited test file then passed (64 tests) |
| `flutter test --timeout 90s`, run 2 (full suite, 32 min 32 s) | **466 passed, 1 failed**: `sales_10000_test` hit its 20-minute test timeout. The host was about 5× slower than run 1 (the whole run took 32 min), and the same test passed in run 1 and on its own. No app code changed between run 1 and run 2 |
| `flutter test --timeout 90s`, run 3 (full suite, 13 min 4 s) | **467 passed, 0 failed** |
| `flutter test test/performance/sales_10000_test.dart` | **Passed** (8 min 44 s) |

Total: **467 tests** (398 Day 4 baseline + 69 new), all passing in run 3
on the final code. On a busy machine the 10,000-sale performance test can
exceed its 20-minute timeout (run 2); skip it with
`--exclude-tags performance` if that happens.

New or extended tests (all run): migration v1–v6 → v7, populated v6
upgrade, rollback, newer file refused; 23 return tests (worked example
₱290 / 27, unknown cost, replay and conflicts, reversal/return race,
shared pools, supplies, GCash, Manila day boundary, empties and deposits,
active refunds, six rollback stages, outbox order, demo store); 11 opening
tests (plan example 12 × ₱5 → refund 3 → ₱15 out, +3 empties, ₱45 left;
cohorts, duplicates, adjustments, undo, concurrency, restart, demo); 3
reconciliation tests (plan §11 example across Manila midnight, opening
refunds by method with undo, live updates); 2 stock setup queue tests; 6
scanner tests for the no-empty-frame contract; 9 product code tests and 3
product UI tests; 6 POS widget tests (setup from scan, setup queue at
320 dp / 200 %, return drawer, opening deposits and review, simple mode,
Filipino at 320 dp / 200 %); 2 backup refusal tests and a v7 round trip.
Payload-version expectations in two Day 4 tests moved from 5 to 6 (an
intended change). Nothing was run on a phone or emulator.

## 6. Performance (host PC, file SQLite, not a phone)

Same dataset as Day 4 (1,000 tracked products, 10,000 sales), plus **200
returns**, 20 opening cohorts and **100 opening refunds** before the
history, totals and backup measurements.

| Measure | Day 4.1 | Day 4 | Target |
|---|---|---|---|
| Scan lookup | **8 ms** | 2 ms | < 200 ms |
| Checkout 10 lines | **89 ms** | 35 ms | < 1 s |
| Checkout 1–3 lines, median / p95 | 38 / 52 ms | 16 / 23 ms | — |
| Return, median / p95 | **54 / 65 ms** | — | < 1 s (guard) |
| Opening batch (20 cohorts) / 100 refunds | 119 ms / 3.4 s | — | — |
| First history page | **30 ms** | 11 ms | < 1 s |
| History search receipt / item | 102 / 106 ms | 31 / 31 ms | — |
| Daily totals today / busy day | **10 / 5 ms** | 2 / 1 ms | < 1 s |
| Sales ledger reconciliation | 479 ms | 102 ms | — |
| Backup create + verify / restore validation | 16.2 / 9.9 s | 5.4 / 3.4 s | — |
| Posting 10,000 sales | 443 s | 194 s | — |
| Archive size | ≈ 103 MiB | ≈ 99 MiB | — |

All targets are met. Every timing, including code paths Day 4.1 did not
change (scan lookup, sale posting), was about 2–4× slower than the Day 4
run, so the host was likely busier (OneDrive sync, Smart App Control
scanning). It is worth a re-run on an idle machine before comparing. In full run 1 the same test was faster (returns 33 / 46 ms, 10,000 sales
in 291 s, backup 10.3 s), which supports the host-load explanation. The
added integrity rules (returns, opening cohorts) do add work to the ledger
check and backup validation. The archive grew about 4 MiB for 200 returns
and the opening events.

## 7. Known issues and open decisions

1. **Merged-manifest INTERNET** (Day 2): **still unresolved**. No APK was
   built, so the merged release manifest was not checked.
2. **Success beep audibility**: still **unverified** on hardware.
3. **Scan absence gap (1.5 s)** comes from reading the plugin source, not
   from a phone. Verify it on your device (checklist §1). If a phone reports
   a held code less often than every 1.5 s, the item would be added twice.
   It is one constant to tune.
4. **Back-to-stock is per pool**, not per line or unit: mixed dispositions
   within one pool (half damaged) are not supported. Partial returns are
   out of scope.
5. **Cash figure is not a drawer count**: opening cash and expenses are
   later scope (plan §11).
6. **Product codes and future multi-device sync**: codes from two phones
   could collide when merged; a device prefix or server-assigned code must
   be decided with sync (Day 9+). UUIDs stay the identity.
7. **Opening deposits are not linked to a customer**: the optional reference
   is free text. Anonymous refunds of sale-linked deposits remain
   unsupported, as planned.
8. **Owner mode is not security** (PIN is Day 8). Anyone can switch to
   owner mode and enter opening deposits.
9. **Filipino wording** of new strings: please review, especially "Isauli
   ang deposito" next to "Ibalik ang Binili", "Itama ang bilang" and "Netong
   galaw ng cash".
10. **Backup size** keeps growing with history (outbox JSON); pruning needs
    the future sync acknowledgement.
11. Nothing was tested on a phone: camera timing, audio, text scaling,
    airplane mode and a real v6 → v7 upgrade are in the owner checklist.

## 8. Proposed commit message (not executed)

```
feat(pos): stabilize returns, opening deposits and reconciliation

- Full-sale compensating returns (Ibalik ang Binili) sharing one
  cancellation with exact reversals; per-pool restock at original cost,
  original payment method, Manila business date; atomic and idempotent.
- Opening bottle deposit liabilities with rate cohorts, adjustments,
  refunds and undo (Panimulang Deposito).
- Read-only Suriin ang mga Benta and extended daily totals.
- I-set ang Stock queue from Imbentaryo and the POS.
- Continuous scanning: absence after 1.5 s without a sighting (Android
  sends no empty frames).
- Automatic TK-000001 product codes; manual SKU entry removed.
- Schema v7 (3 rebuilt, 5 new tables), outbox payload v6, backup checks.
- Docs: Day 4.1 gap analysis, summary, owner checklist; README and
  architecture updated.
```
