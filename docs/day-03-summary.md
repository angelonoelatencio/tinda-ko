# TindaKo — Day 3 Summary (Offline Inventory)

**Plan:** [TindaKo_v2_Day_03_AI_Implementation_Plan.md](TindaKo_v2_Day_03_AI_Implementation_Plan.md)
**Gap analysis:** [day-03-gap-analysis.md](day-03-gap-analysis.md)
**Manual checks (owner):** [day-03-manual-test-checklist.md](day-03-manual-test-checklist.md)
**Date:** 2026-12-11.
**Status:** implemented and tested on the development PC. **Not committed.**
Waiting for owner review. Day 4 has not been started.

Everything stays offline. There is no backend, HTTP, cloud, Firebase,
PostgreSQL or Docker. No APK or app bundle was built, nothing was signed or
installed, and `flutter run` was not used. SDKs, the application ID, the
manifest and security settings are unchanged.

**Environment:** Windows 11, Flutter 3.50.1, Dart 3.14.0 (unchanged); host
tests only, with no Android emulator.

## 1. What was built

**Home.** The disabled **Dagdag Stock** placeholder became an active
**Imbentaryo / Inventory** tile. When stock needs attention it shows
"N mababa o ubos" ("N low or out"), counting a shared stock once. The 96dp
**I-scan ang Barcode** price scanner stays first and unchanged.

**Inventory landing** (a list, with no description text):

- **Dagdag Stock sa Pag-scan / Stock In by Scan**: the large primary button.
- **Dagdag Stock**: a multi-line receipt.
- **Mababang Stock**: a quick filter.
- Search by name, alias, SKU or barcode.
- Status chips (not counted yet / in stock / low / out) and kind chips
  (products / repacked / supplies / empty bottles).
- App-bar actions: **Galaw ng Stock** (history) and, in owner mode,
  **Halaga ng Imbentaryo** (valuation).
- A **+** button for a new stock item.
- Each card shows the name, a large quantity, a status chip with text and an
  icon, the portions available per size, and a **⋮** menu.

**⋮ menu per item.** Each action opens a drawer. Actions appear only when
they apply:

- Details;
- Panimulang Stock (opening stock), only before the first count;
- Dagdag Stock;
- Bilang ng Stock (stock count);
- Pagwawasto ng Stock (adjustment);
- Paghahati at Pagbabalot (repack);
- Palit-bote (bottle exchange), for empty-bottle items;
- linked items, for empty-bottle and supply items;
- Pagwawasto ng Halaga (cost correction), in owner mode only;
- Galaw ng Stock;
- Edit.

**Stock in by scan.** This reuses the existing scanner screen, tones,
vibration, duplicate-frame lock and manual entry.

- **Known tracked size**: one beep, then the name, current stock, quantity
  with a unit (sizes and units of the same dimension), cost (total, cost
  each, or "I don't know the cost"), optional supplier reference, and a
  preview of the new stock and average cost. **Nothing posts until Save and
  the confirmation.** Afterwards: **I-scan ang Susunod** and **Tapos na**.
- **Unknown code**: two beeps, then register (the product form with the code
  prefilled) or link to an existing size. It then continues to stock setup
  and entry.
- **Deleted code**: two beeps and an explanation; it cannot be stocked.
- **Service, charge or not-counted item**: an explanation; no receipt.
- **Size without stock set up**: **I-set ang stock** opens the pool form for
  that product.
- **No opening stock yet**: the receipt needs either a count first or
  **"The shelf was empty before this"**. That choice posts a separate
  zero-opening document.

**Stock models.**

- **Shared bulk**: one pool, several sizes (oil 250 mL and 500 mL from 5 L).
  Availability per size is `floor(on hand ÷ size)`, never added up.
- **Repacked**: finished-goods pools filled by **Paghahati at Pagbabalot**
  from a bulk pool, with optional tracked packaging and explicit waste.
- **Independent**: one pool per size.
- **Supplies**: supply-only items (paper, cups) linked to service sizes, with
  a read-only consumption preview for Day 4.
- **Empty bottles**: separate pools linked to the drinks that come in them.
  A supplier exchange receives full drinks and returns empties in one
  document.

## 2. Schema v5 (diff from v4)

Additive only. v1–v4 migrations were not changed, and no rows are seeded.
Existing products start as **not counted yet**.

| Table | Purpose and key constraints |
|---|---|
| `inventory_items` | A stock pool. `item_kind` is product / finished / supply / container; product kinds need `product_id`, supply and container kinds need a `label` and no product. `dimension` is count / mass / volume. `reorder_threshold ≥ 0`, `active`, `initialized_at_utc?` (NULL = not counted yet), version, tombstone. Composite FK `(product_id, store_id)`; unique `(id, store_id)` |
| `inventory_variant_maps` | Size → pool with `quantity_per_unit > 0`. Partial unique: one live map per size |
| `inventory_balances` | Cache per pool: `quantity ≥ 0`, `unknown_cost_quantity ≤ quantity`, `value_centavos ≥ 0` (0 when all stock has unknown cost), `last_sequence`, version |
| `inventory_documents` | Append-only header: type (opening, receipt, adjustment, count, repack, container_exchange, cost_correction, reversal), reason, reference ≤ 80, notes ≤ 500, business date, device, `operation_id` (unique per store) + `payload_hash`, `reverses_document_id` (unique, self FK), waste quantity and value, sequence |
| `inventory_movements` | Append-only lines: quantity, unknown-cost and value deltas (not all zero), after-values ≥ 0, size and per-unit snapshot, per-store unique `sequence`. Indexes by item + sequence, document, and store + sequence |
| `inventory_container_links` | Drink size → empty-bottle pool, containers per unit |
| `inventory_supply_links` | Service size → supply pool, quantity per service |

Snapshots: `mobile/drift_schemas/drift_schema_v5.json`,
`mobile/test/generated_migrations/schema_v5.dart`. A database newer than v5
is refused.

## 3. Decisions and deviations

| # | Decision | Why |
|---|---|---|
| D1 | **Waste value is removed** from inventory value, not added to the packs. The amount is kept on the repack document | Plan default; Day 7 can post it as an expense |
| D2 | **Unknown cost is issued in proportion** to the quantity; the rounding residual goes to the known part | Value stays conserved and unknown stays visible |
| D3 | **A repack whose source has both known- and unknown-cost stock is refused**; correct the cost first | Avoids a made-up cost on the outputs |
| D4 | **Expiry is a manual adjustment** (Lampas sa Petsa). There are no lots or FEFO, and no expiry alerts | Plan's allowed alternative; nothing implies date tracking |
| D5 | **Bottles**: full bottles are counted only in the drink's own pool; empties are a separate pool. Customer deposits are not recorded | No double counting; deposits come with sales on Day 4 |
| D6 | `payload_version` is **4** for all new outbox entries (catalog included); pending entries keep their version | One version per write; readers handle 3 and 4 |
| D7 | **Day 4 sales**: the doc-type CHECK has no `sale`. Day 4 needs a v5 → v6 step (a table rebuild) or an owner decision on how to post sales | Found while preparing the handoff |
| D8 | Opening stock is entered **one item at a time** in the UI. The ledger accepts batches of up to 200 lines | Simpler for seniors; batch kept for later |
| D9 | Catalog purchase cost is **not pre-filled** into openings or receipts | Avoids saving a wrong cost by tapping through |
| D10 | **Stock count** is in each item's ⋮ menu, not on the landing | A count needs a chosen item |
| D11 | Product **kind, stock policy and base unit lock** once a pool exists. A product or size with stock **cannot be deleted** | Keeps the ledger consistent |
| D12 | Undo (**Bawiin**) is refused when the pool moved afterwards; use an adjustment instead | Exact reversal only |

## 4. Day 4 handoff

`InventoryLedger` holds every command and is **lock-free and
transaction-aware**. `InventoryRepository.post(fn)` takes the `WriteLock`
and opens one transaction. Day 4 checkout should call the ledger inside its
own sale transaction, so stock, sale and payment commit together, with no
nested lock. `previewConsumption([(variantId, quantity), …])` returns, per pool, the
stock that selling those sizes would use: their own pool plus linked
supplies. It is read-only. Also see D7.

## 5. Commands and results

Run in `mobile/` on 2026-12-11:

| Command | Result |
|---|---|
| `flutter analyze` (baseline) | No issues |
| `flutter test --timeout 90s` (baseline) | **231 passed** (01:27) |
| `dart run build_runner build --delete-conflicting-outputs` | OK |
| `dart run drift_dev schema dump …` / `schema generate …` | v5 snapshot and helpers generated |
| `flutter gen-l10n` | OK (213 inventory keys + 2 product-error keys, EN and FIL) |
| `dart format lib test` | 0 files changed |
| `flutter analyze` | **No issues found** |
| `flutter test --timeout 90s` | **296 passed, 0 failed** (01:30) |

New and changed tests:

| File | Tests | Covers |
|---|---|---|
| `test/features/inventory/stock_math_test.dart` (new) | 17 | Plan costing example, fractional averages, depletion, random walk, zero and unknown cost, overflow, reversal, largest-remainder allocation, conversions, oil repack ₱19.50, waste, conservation, status boundaries |
| `test/features/inventory/inventory_repository_test.dart` (new) | 29 | Pools, opening once and zero, batch atomicity and limit, receipts and costing, idempotency (incl. concurrent double tap), unknown-cost correction, adjustments, stale count, repack, containers, reversal, supplies and duplicate consumption, status and valuation, outbox order, payload v4, outbox-failure rollback, demo, store isolation, catalog guards |
| `test/widgets/inventory_ui_test.dart` (new) | 12 | Pool form → opening; scan: known (one tone, repeats ignored, no post until Save), unknown (two tones, register, set up, start at zero), untracked, deleted; manual entry with camera denied; count, adjust, history and undo; low filter, Home status and valuation; Simple mode hides cost; multi-line stock in with discard warning; English; 320dp at 200%; tap-target and label guidelines |
| `test/performance/inventory_10000_test.dart` (new) | 1 | See §6 |
| `test/core/database/migration_test.dart` | 13 (+3) | v1–v4 → v5 schema equality, fresh v5, v4 data kept with no inventory, failed upgrade rolls back |
| `test/features/backup/backup_restore_test.dart` | 18 (+2) | v5 round trip (ledger, links, outbox); rejects foreign-store inventory rows and a cache that disagrees with the ledger |
| `test/widgets/app_navigation_test.dart` | 6 (+1) | Inventory tile opens the list; 3 modules left "coming soon" (was 4) |

The navigation test no longer lists **Dagdag Stock** as unavailable,
because the tile is now the active **Imbentaryo** module. No assertion was
weakened.

## 6. Performance (host PC, file SQLite)

The data set had 1,000 products (2,000 sizes, 1,000 shared pools), 100
services and **10,220 movements**. These are Windows development-PC
numbers, not phone numbers.

| Measurement | Time | Plan target |
|---|---|---|
| Barcode lookup + stock (`BX512`) | 11 ms | < 200 ms ✔ |
| First history page (all, 50 rows) | 4 ms | < 1 s ✔ |
| First history page (one item) | 3 ms | < 1 s ✔ |
| Low-stock filter | 17 ms | < 1 s ✔ |
| Valuation | 10 ms | < 1 s ✔ |
| Stock list (all 1,000) | 13 ms | — |
| Search by barcode | 8 ms | — |
| Reconcile ledger vs balances | 10 ms | — |
| Receipt of 200 lines (median of 46) | 111 ms | — |
| Single adjustment (median of 20) | 7 ms | — |
| Backup create + verify (19.9 MB) | 1,050 ms | — |
| Restore validation incl. inventory check | 497 ms | — |

## 7. Known issues and open decisions

1. **Merged-manifest permissions** (Day 2 known issue): the merged manifest
   may still contain INTERNET / ACCESS_NETWORK_STATE from plugins. This is
   **not resolved**; the owner needs to verify it.
2. **Waste cost policy (D1)**: please confirm that waste should reduce
   inventory value and not be spread over the packs.
3. **Bottle accounting (D5)**: confirm that full bottles live only in the
   drink's stock and empties are separate. Customer deposits wait for Day 4.
4. **Supply vs add-on double deduction**: checked when a supply link is
   created. An add-on link created **later** for the same item is not
   cross-checked. Day 4 should check both directions at sale time.
5. **Expiry scope (D4)**: no lot or expiry tracking. Confirm that this is
   acceptable for now.
6. **Day 4 sale document type (D7)** needs a schema step or a decision.
7. **Filipino wording**: new strings follow the plan's terms. Please review
   the rest for natural wording (for example "Palit-bote", "Nirepack",
   "Gamit sa serbisyo").
8. **Opening batch UI and catalog-cost suggestion** are deferred (D8, D9).
9. **As-of valuation** is not built; current valuation only.
10. **Interrupted restore** has no v5-specific test. The journal mechanism is
    table-agnostic and is covered by the existing tests.
11. Nothing was tested on a phone: camera, audio, vibration, real text
    scaling, and the migration of a real v4 file are in the
    [owner checklist](day-03-manual-test-checklist.md).

## 8. Git status (not committed)

Modified (23): `README.md`, `docs/architecture.md`, `app_database.dart` and `.g.dart`, `tables.dart`,
`app_module.dart`, `app_router.dart`, `outbox_writer.dart`,
`backup_service.dart`, `catalog_dependents.dart`, `home_screen.dart`,
`product_repository.dart`, `product_errors.dart`, `product_error_text.dart`,
the l10n ARB and generated files, `migration_test.dart`,
`backup_restore_test.dart`, `generated_migrations/schema.dart`,
`app_navigation_test.dart`.

New:

- `drift_schemas/drift_schema_v5.json`;
- `lib/features/inventory/` (domain, data, presentation);
- `test/features/inventory/`;
- `test/generated_migrations/schema_v5.dart`;
- `test/performance/inventory_10000_test.dart`;
- `test/widgets/inventory_ui_test.dart`;
- the Day 3 docs and plan.

No APKs, keystores, databases, photos or secrets.

**Proposed commit (not executed):**

```text
feat: add offline inventory management

- Schema v5: stock pools, size maps, cached balances, append-only
  documents and movements, container and supply links (additive
  v4 -> v5 migration; no seeded stock)
- Ledger with weighted average costing, unknown-cost tracking,
  idempotent operations, reversal and reconciliation
- Opening stock, barcode stock-in, multi-line receipts, counts,
  adjustments, repack with waste, bottle exchange, cost correction
- Low-stock status, valuation, history; Home Imbentaryo tile
- Backup validation of the ledger; outbox payload v4
- EN/FIL strings; widget, migration, backup and performance tests
```
