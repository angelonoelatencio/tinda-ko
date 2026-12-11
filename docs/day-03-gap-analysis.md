# TindaKo v2 — Day 3 Gap Analysis

**Plan:** [TindaKo_v2_Day_03_AI_Implementation_Plan.md](TindaKo_v2_Day_03_AI_Implementation_Plan.md)
**Date:** 2026-12-11

This file records the baseline as it was before Day 3 started, the gaps
between that baseline and the plan, and how each gap was closed or why it
was deferred.

## 1. Baseline as inspected

| Item | Plan said | Actually found | Effect on Day 3 |
|---|---|---|---|
| Last commit | Day 2 Revision 3.1 | `4d7bf4f feat(scanner): add recording scan feedback…` (dashboard scanning, schema v4) | Matches. The working tree was clean except for the untracked plan file |
| Schema version | v4 | `currentSchemaVersion = 4`; v1–v4 snapshots in `mobile/drift_schemas/` | New step v4 → **v5**. No executed migration was changed |
| Tests | 231 passing | `flutter test --timeout 90s`: **231 passed** (01:27); `flutter analyze`: no issues | Baseline confirmed. There were no failures to report |
| Inventory | none | A disabled Home placeholder, **Dagdag Stock** (`AppModule.addStock`); no tables | The placeholder was replaced by an active **Imbentaryo** module |
| Stock policy | tracked / not tracked | `products.stock_policy` with `tracked`, `not_tracked`, `bulk_shared`, `prepared` | `tracked`, `bulk_shared` and `prepared` keep stock; `not_tracked` and every service or charge do not |
| Deposits | reuse `deposit_rules` | `deposit_rules` (container label, deposit, containers per unit) | Left unchanged as customer-deposit configuration. Empty-bottle **stock** uses its own pools and links (see §12 of the summary) |
| Scanner | reuse | `BarcodeScanScreen<T>` with a `ScanResolver`, `ScanFeedback` (tones and vibration), manual entry, register/link drawers | Reused through a new inventory resolver. No new camera or audio package |
| Outbox | reuse | `SyncRecorder` / `OutboxWriter`, `payload_version` 3, demo stores write nothing | Reused. New entity types; `payload_version` 4 for new entries |
| Backup | reuse | VACUUM INTO snapshot, manifest with checksums, staging migration, a store-scope check per table | Extended with the 7 new tables and a ledger/balance reconciliation check |
| Write lock | reuse | `WriteLock.run` shared by all writes | Inventory posts use it. The ledger itself is lock-free, so Day 4 can call it inside a sale |
| Units | configurable | `unit_definitions` (count, mass, volume, time; integer factors) | Stock uses the product's base unit (piece, gram, mL). Entry units come from the product's sizes and standard units of the same dimension |
| Merged-manifest INTERNET permission | owner verification | Still open (Day 2 known issue) | Not touched; still needs owner verification |

## 2. Requirement-by-requirement

Status codes: **Done** = implemented and covered by automated tests.
**Partial** = implemented with a documented limit. **Deferred** = not built
today, with the reason given. **Owner** = needs the owner's phone or decision.

| Plan § | Requirement | Status | Where / note |
|---|---|---|---|
| 4 | Pools, variant maps, balances, documents, movements, container and supply links | Done | `core/database/tables.dart` (7 tables), [architecture](architecture.md#schema-v5-diff-from-v4-day-3) |
| 4 | Integer base units and centavos, overflow checks | Done | `stock_math.dart` uses `BigInt` intermediates and a 2^50 bound |
| 4 | Unknown cost tracked, never zero | Done | `unknown_cost_quantity` on balances and movements |
| 4 | Store scope, composite FKs, CHECKs, indexes | Done | Every new table; tested by isolation and backup tests |
| 5 | Non-destructive v4 → v5; fresh = migrated | Done | `_migrateV4ToV5`; schema verifier v1–v4 → v5; rollback test |
| 5 | No invented opening balances | Done | Existing products start **not counted yet**; no pools are created automatically |
| 6 | Commands under WriteLock in one transaction, idempotent | Done | `InventoryRepository.post`; operation ID + payload hash; concurrent double tap tested |
| 6 | Injectable clock/IDs | Done | `clock:` parameter; operation IDs come from the caller |
| 6 | History filters, pagination | Done | `movements(itemId, type, from/to, beforeSequence, limit)`; history screen with type chips and **Ipakita pa** |
| 6 | Reversal once, only when safe | Done | Refused for openings and reversals, when already reversed, or when a pool has later movements |
| 7 | Opening once; zero ≠ uninitialized | Done | A zero opening initializes the pool without a movement |
| 7 | Opening batch entry | Partial | The ledger accepts up to 200 lines atomically; the UI opens one item at a time |
| 7 | Suggest catalog cost with confirmation | Deferred | The owner types the cost. Pre-filling it risks a wrong cost being saved by tapping through |
| 8 | Stock in by scan: 1/2 beeps, save never on scan, register/link, Scan Another, Done | Done | `stock_in_scan.dart`; widget tests with the fake camera and `RecordingScanFeedback` |
| 8 | Multi-line stock in, draft kept, discard warning | Done | `stock_in_drawer.dart` (scan or search adds lines; PopScope confirm) |
| 8 | Discounts / allocated acquisition costs | Partial | One **total line cost** (or cost each) after discounts; no separate allocation fields |
| 9 | Weighted average, round-half-up, full depletion | Done | `issueDelta`; the plan's ₱200 / ₱240 / ₱66 example is a unit test |
| 9 | Unknown-cost issues | Done | Issued in proportion, with the residual going to the known part; documented |
| 9 | Cost correction as an audited document | Done | `correctCost` (owner mode only; note required) |
| 10 | Shared bulk, repacked, independent pools | Done | Pool form switches: **shared** and **repacked in the store** |
| 10 | Portions available = floor(on hand / size) | Done | `availableUnits`; shown on each list card and in the item header of every drawer |
| 11 | Repack with conservation, explicit waste, packaging | Done | Oil example: ₱350 + 20 × ₱2 → 20 × ₱19.50 (₱390) |
| 11 | Waste removed, not capitalized | Done | `waste_value_centavos` is kept on the document for Day 7 |
| 12 | Empty bottles separate; supplier exchange atomic | Done | Container pools, container links, `exchangeContainers` |
| 12 | Customer deposits / liability | Deferred (per plan) | Day 4 |
| 13 | Supply links, duplicate-consumption guard, read-only preview | Done | `linkSupply`, `previewConsumption` |
| 13 | A later add-on link vs an existing supply link | Partial | Checked when the supply link is made; an add-on made **after** it is not cross-checked (known issue 4) |
| 14 | Reasons, count with stale check, no negative stock | Done | `adjust`, `count(expectedBalanceVersion)` |
| 14 | Expiry lots / FEFO | Deferred | Manual **Lampas sa Petsa** adjustment only; no date-level tracking is implied |
| 14 | Block delete with stock; lock policy changes | Done | `ProductError.hasStock` / `stockLocked` |
| 15 | Low / out / uninitialized, threshold 0 disables low | Done | `stockStatusOf`; Home tile shows "N mababa o ubos" |
| 15 | Valuation once per pool, incomplete flagged | Done | `valuation()` by kind; owner-mode drawer |
| 15 | As-of valuation | Deferred | Current valuation only |
| 16 | Outbox atomic, parent first, demo none, failure rollback | Done | Repository tests |
| 17 | Backup round trip, cross-store rows, inconsistent cache | Done | `backup_restore_test.dart` |
| 17 | Interrupted restore with v5 data | Partial | The existing journal tests cover the mechanism (table-agnostic); no v5-specific interruption test |
| 18 | Bilingual UI, 56dp targets, 320dp / 200% text | Done | 213 new ARB keys in each language; widget tests at 320dp with 200% text, plus tap-target and label guidelines |
| 18 | Landing: Dagdag Stock, Bilang ng Stock, Galaw ng Stock, Mababang Stock | Partial | Landing has Dagdag Stock (scan and list), Mababang Stock, Galaw ng Stock and owner valuation. **Bilang ng Stock** is in each item's ⋮ menu, because a count needs a chosen item |
| 19 | Performance with ≥ 10,000 movements | Done | `test/performance/inventory_10000_test.dart` |
| 21 | Phone checks | Owner | [day-03-manual-test-checklist.md](day-03-manual-test-checklist.md) |

## 3. Discrepancies found in the plan

- **Oil example.** The plan's corrected example (₱350 for 5 L → ₱17.50 per
  250 mL; + ₱2 bottle = ₱19.50) is what the tests use. The ₱24 price after a
  20% markup and whole-peso rounding is a pricing-calculator result, not
  stored by inventory, so it is not asserted here.
- **Landing actions.** The plan lists four big landing actions. Stock count
  needs an item, so it is reached per item (see §2).
- **Day 4 sale document.** `inventory_documents.doc_type` has a CHECK
  constraint without a `sale` type. Day 4 will need a schema step that adds
  it (a table rebuild in SQLite), or a decision to post sales under a
  different type. This is listed as decision D7 in the summary.
