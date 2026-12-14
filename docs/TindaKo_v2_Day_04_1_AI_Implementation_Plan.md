# TindaKo v2 --- Day 4.1 AI Implementation Plan

## POS Stabilization and Store Readiness

**Date:** 2026-12-12 \| **Status:** proposed for owner approval \| **Phase:** Functional Alpha

### 1. Mission and baseline

Use `docs/day-04-summary.md`, the Day 4 plan, gap analysis and owner checklist as the source of truth. Day 4 report: baseline commit e232f6f (Day 3.1), schema v6, 398 passing tests (315 + 83), analyzer clean, Flutter 3.50.1 / Dart 3.14, Windows 11 host tests. Day 4 was uncommitted at report time; inspect actual HEAD and working tree, do not assume it is still uncommitted. Existing sales, sale_lines, sale_payments, sale_reversals, deposit_refunds, deposit_events, sale_drafts and InventoryLedger are authoritative. Outbox payload v5; business date Asia/Manila. Existing POS uses one payment method, no discounts, receipt-linked deposit refunds, full reversal only when stock has not subsequently moved. Dashboard scan remains price lookup. No hardware verification of success beep yet. Merged release manifest permissions unresolved. Owner mode is a display preference, not authentication.

Goal: preserve every existing capability while enabling safe full-sale compensating returns, legacy deposit opening balances, easier inventory setup, reliable scanning and reconciliation. This is stabilization, not Day 5. All policy choices below are proposed defaults; document deviations and seek approval for materially different accounting behavior.

### 2. Non-negotiable constraints

-   Offline Android Flutter/Riverpod/Drift SQLite; no backend, HTTP, Firebase, cloud, PostgreSQL, Docker, external payment integration or credentials.
-   No APK/AAB generation, signing, device installation, flutter run or mandatory physical-device/emulator tests. Owner handles hardware validation. No SDK upgrades without necessity and approval.
-   No commit, push, reset, stash, destructive cleanup or Day 5 without approval. Never delete or replace live databases, backups or photos. Preserve application ID, database profile and demo/real separation.
-   No Pautang, split tender, discounts, partial merchandise returns, anonymous deposit refunds, fiscal invoice or printer integration. Partial bottle refunds remain supported.
-   Integer centavos and integer base stock units; checked arithmetic, UTC timestamps plus Manila business dates, UUIDs, store-scoped composite keys, immutable financial and stock events. Never use floating point for money.

### 3. Preflight and gap analysis

Inspect git status/diff/log, actual schema and migrations, generated snapshots, sales and inventory repositories, quote engine, reversal and refund constraints, scanner camera adapter/coordinator, outbox and backup integrity checks. Read existing tests before changing them. Run `flutter analyze` and `flutter test --timeout 90s` in mobile; record actual baseline and any pre-existing failure. If baseline differs from 398, explain; do not weaken assertions. Write `docs/day-04-01-gap-analysis.md` mapping each requirement to existing code, proposed change, data impact and tests. Preserve unrelated owner edits. Use fake clock, IDs, camera and audio in tests; no production data.

### 4. Compensating returns --- accounting policy

Retain exact reversal for eligible sales. Add a separate full-sale compensating return when later stock movements prevent exact reversal. Original sale, prices, costs, payments, stock documents and outbox entries remain immutable. Both paths share a single effective cancellation entitlement: no sale can be reversed and returned twice, including concurrent attempts. A return is dated today in Manila, not backdated. Require original receipt, reason, confirmation that goods are physically returned (or service/consumables are not recoverable), confirmation money was actually returned, and explicit review of deposit consequences. Refund using original payment method by default; GCash is manually confirmed, never initiated by app. No automatic cash fallback. Reject unresolved mismatches, active deposit refunds, already cancelled sales or unsupported physical container situations; explain corrective steps. No partial merchandise return in this milestone. Owner mode can expose actions but is not a security boundary; clearly label this until Day 8.

### 5. Stock compensation and costing

Build a transaction-aware `InventoryLedger` command for compensating returns; reuse WriteLock once in SalesRepository. Read original issue movements and immutable sale snapshots, never current selling price or current average cost as the refund basis. For recoverable goods, add original base quantities and original issued known carrying value and unknown-cost quantity to their original pools; combine with current balance to derive weighted average. Preserve original pool mappings even if catalog changed; reject missing/incompatible pools, never silently remap. For damaged goods or consumed supplies, do not invent restock: explicitly classify nonrecoverable quantities and retain original cost as loss/consumed cost. Require a disposition for every original consumption component; no double restock of shared pools or add-ons. For MVP block unsupported mixed dispositions rather than guessing. Track original issued cost, recovered cost and unrecovered cost separately, including unknown quantities. Never restore old balance snapshots over subsequent movements. Preserve sequence and nonnegative quantity/value invariants. For empties accepted at sale, require actual return of those empties to customer and sufficient stock before subtracting; use current ledger issue costing for physical empties and record any variance separately. If physical exchange cannot be reversed safely, refuse full return and provide a clear explanation; no stock-only workaround presented as financial correction.

Example: opening 20 units at ₱10; A sells 2 at ₱15; B sells 3; stock 15. A returns 2 after B: stock 17, refund ₱30, recover ₱20 original issued cost; B unchanged. If 10 units were subsequently received at ₱12, current value is ₱270 for 25 units; return adds ₱20 and 2 units =\> ₱290 / 27 units. Preserve integer total value, not rounded average multiplied back. If A's goods are unusable, no stock increase; refund ₱30, retain ₱20 unrecovered cost. Unknown cost remains unknown, never assumed zero profit.

### 6. Atomic return transaction

Under one lock and SQLite transaction: validate operation ID + canonical payload hash; load sale and effective cancellation/refund status; revalidate physical disposition, payment and inventory; reserve cancellation entitlement; post compensating inventory document and movements; append return header/lines and payment refund event; append deposit cancellation events for outstanding original liability; write outbox in dependency order; reconcile affected balances; commit. Any error rolls back all writes. Repeated same operation returns original result; same ID with changed payload fails. Concurrent exact reversal/return/refund must serialize and recheck. Inventory UI must refuse independent undo of sales-owned documents. Do not call a repository that acquires another lock from inside transaction. Keep existing exact reversal and refund undo tests.

### 7. Opening bottle deposit liabilities

Existing bottles already with customers must not be fabricated as sales. Add owner-facing opening deposit setup: container type/pool, original rate per bottle, outstanding integer count, optional customer/reference and notes, effective Manila date. Multiple rate cohorts allowed; each has immutable ID and original rate. Preview count × rate; require explicit confirmation of pre-existing obligation. No sale revenue, no cash receipt, no full/empty stock movement on opening. One opening batch per store (multiple cohorts in batch); corrections via append-only audited adjustment with reason, never edit/delete a posted cohort or reduce below refunded count. Prevent double import by operation ID and batch uniqueness. Allow opening setup to be skipped explicitly if no legacy liabilities. If store already has sales, opening balances remain separately identified; never count sale-linked deposits again.

Refund against a selected opening cohort (not an anonymous refund): require matching physical empty bottle, count \<= outstanding, original rate, actual refund confirmation, payment method cash by default or explicitly confirmed manual GCash. Atomically receive empties into linked pool at unknown cost, reduce liability, record refund payment/outbox. No sales revenue impact. Example: 12 legacy bottles × ₱5 = ₱60 opening liability, no cash movement; return 3 =\> ₱15 cash out, +3 empties, ₱45 remaining. Opening adjustments/refunds must have audited reversal policy and prevent negative balances; undo refund only when physical and money effects can be safely reversed, otherwise block with explanation. Never allow deposit liability to be used as inventory value. Existing sale-linked partial refunds retain original rate and proof rules.

### 8. Proposed schema v7 and migration

Inspect actual v6 DDL before choosing names. Proposed additive tables: `sale_returns` (unique store/sale, operation ID, payload hash, reason, business date, original payment snapshot, inventory document reference), `sale_return_lines` (original line/movement references, dispositions, recovered quantity/value/unknown quantity, unrecovered cost), `deposit_opening_batches`, `deposit_opening_cohorts`, `deposit_opening_events` (opening/adjustment/refund/undo, signed count/liability and payment reference). Use existing payment/deposit event tables where their constraints safely permit; otherwise add dedicated immutable refund events and a unified read model. Add cross-path cancellation guard (shared unique entitlement table or transactional guard with integrity validation). Widen inventory document CHECK for `sale_return` and legacy deposit refund types only if needed. Preserve v1--v6 migrations; use Drift TableMigration for required rebuild, preserve indexes/FKs/sequences and rows. No synthetic openings or seeded real data. Schema v7 proposed because persistent new records are required; document final version. New payload version proposed v6 for new entity semantics, pending v3--v5 entries unchanged. Maintain store isolation, tombstone rules for catalog, immutable ledgers, checked bounds and unique operation IDs. Generate schema snapshot and migration helpers. Test fresh schema equivalence v1--v6 upgrades, populated v6 fixture with sales/refunds/reversals/drafts/inventory/outbox, failure rollback, newer schema rejection. No destructive fallback.

### 9. Simplified inventory setup

Add a POS missing-stock action and Inventory `Set up stock` queue for tracked variants without a counted pool. Show reason: no pool vs uninitialized vs zero stock. Reuse existing pool form, opening command and stock-in flows; prefill product/variant, offer independent/shared/repacked model explicitly, correct units and cost unknown option. Never infer shared mapping or use selling price as cost. Zero opening requires explicit empty-shelf confirmation; opening quantity and cost preview before posting. For multiple variants sharing a pool, count once; update queue after save. Existing initialized pools must not be reset. Offer search, barcode and next item; keep cart intact when navigating away and re-quote after setup. No auto-sale after setup; seller explicitly adds product. A zero-counted pool remains out of stock until receipt. Test double taps, cancellation, stale mapping, unknown cost, shared stock and restart recovery.

### 10. Continuous barcode scanning

Reuse BarcodeScanScreen, ScanCoordinator, ScanResolver, ScanControls and DeviceScanFeedback. Full-screen camera remains; POS overlay shows last accepted product, quantity, cart count/total, +1 pa, review cart, torch, manual entry and close. Success beep only after durable draft mutation succeeds; rejected item uses existing warning tone. Same code held in frame adds once; different code accepted immediately when idle; same code accepted after reliable absence/re-entry or explicit +1. Inspect real mobile_scanner callback contract: empty frames may not arrive. Do not use a timer alone to repeatedly add a held barcode. If absence cannot be detected, retain explicit +1/I-scan ulit fallback with clear hint. Handle multiple codes in one frame deterministically (one accepted at a time); no silent queued additions. Lock while lookup/choices/save pending, ignore stale async results after navigation or rescan, rearm after cancel and resume, stop camera on background/permission loss. Unknown registration/link preserves draft, requires explicit add. Services/deposits/options pause and beep only on accepted add. Manual input preserves leading zeros and equivalent UPC/EAN rules. Keep audio settings, separate test sounds and debug-only diagnostics. Investigate any owner-reported beep issue if supplied; host tests cannot establish audibility. No network or new camera permission beyond existing behavior.

### 11. Financial reconciliation and daily totals

Provide a read-only reconciliation service and owner-visible summary with date filter and explicit discrepancies. Compute gross merchandise/service/add-on/packaging sales, exact reversals, compensating returns, net sales, cash/GCash receipts and refunds by method, deposit collections/refunds/adjustments/opening liabilities separately. Cash tender minus change equals actual cash collected; do not count tender as revenue. Daily cash movement includes deposit cash flows; do not label it physical drawer balance without opening cash and expenses (later scope). GCash payment recording is not wallet balance or cash-in/out. Liability = opening + collections + signed adjustments − refunds − cancelled outstanding deposits, with undo events signed appropriately. Reconcile per cohort/line and total; prevent negative outstanding quantities or centavos. Return on later day reduces that day's net sales, original day remains unchanged. Cost report distinguishes recovered and unrecovered costs and incomplete unknown-cost sales; never assert complete profit where cost is unknown. Do not double count refund events and original payment rows. Reconcile inventory documents to sales/refunds/returns, ledger/cache, store IDs, payment amounts, cancellation entitlement and outbox presence for real writes. Do not auto-repair or rewrite history; show actionable discrepancy and block affected posting/restore when integrity fails. Day 7 comprehensive reports and expenses excluded.

Worked example: day 1 sale ₱30 + ₱10 deposits, cash tender ₱50/change ₱10 =\> cash inflow ₱40, sales ₱30, liability ₱10. Day 2 one bottle refund ₱5 =\> cash out ₱5, sales ₱0, liability ₱5. A separate ₱30 merchandise return on day 2 =\> net sales −₱30 and additional cash out ₱30. Opening liability ₱60 increases outstanding liability only, not daily cash or sales. Test cash and GCash separately and Manila midnight boundary.

### 12. UI and localization

Filipino-first with complete English ARB equivalents. Suggested labels (owner review): Ibalik ang Binili / Return Sale; Dahilan ng Pagbabalik; Naibalik ang Pera; Maibabalik sa Stock; Hindi na Maibabalik sa Stock; Panimulang Deposito; Natitirang Deposito; I-set ang Stock; Suriin ang mga Benta. Distinguish Bawiin (exact reversal) from compensating return with explanation. Sales history shows original receipt, return/refund references, dates, statuses and net effects; no official invoice claim. Large totals and confirmation buttons, \>=48dp targets (primary 56--64dp), 320dp at 200% text, scrolling sheets, keyboard safe insets, accessible semantic labels, text/icons not color alone, no gesture-only action. Preserve simple mode, avoid showing cost to simple mode where existing behavior hides it; explicitly document lack of authentication. No automatic financial posting on scan or drawer open.

### 13. Backup, restore and outbox

Extend backup integrity validation for all new tables, store-scoped relationships, cancellation uniqueness, opening/refund liability reconciliation and inventory/payment references. Migrate old backups in staging before atomic swap; reject foreign store, newer schema, corrupted ledgers, missing references, negative balances and duplicate cancellations. Preserve current backup format if compatible, photos, identity, settings, drafts, pending outbox versions and existing restore journal. Test interrupted swap before/after commit and rollback with v7 data. Keep demo no-outbox behavior and real outbox mandatory. New events written atomically with stock/payment changes; parent before child, immutable event IDs, no secrets. Never prune unacknowledged outbox. Day 4 benchmark \~99 MiB/10k sales mostly JSON; measure incremental growth, document Day 9 optimization rather than deleting records. Backups remain unencrypted unless existing implementation says otherwise; warn owner to store safely.

### 14. Regression and acceptance matrix

-   Baseline 398 tests retained; record new total and failures, no invented target count. Domain tests for centavo arithmetic, original-rate refunds, known/unknown cost, weighted average residuals, nonrecoverable disposition, date boundaries, overflow.
-   Repository tests: later receipt/sale then return; exact reversal still works; return after price change; shared bulk and repacked items; service supplies; mixed add-ons; bottle exchange and insufficient empties; active deposit refund blocks return; duplicate return/exact reversal race; operation retry and changed hash; failure injection at stock/payment/deposit/outbox stages rolls back; cross-store rejection; demo no outbox.
-   Opening tests: multiple rate cohorts, no revenue/cash/stock on opening, duplicate batch, partial/full refund, over-refund rejection, unknown-cost empties, correction/undo and concurrency, restart persistence.
-   Reconciliation tests: gross/net sales, tender/change, cash vs GCash, opening liability, returns next day, refund undo, unknown costs, corrupted references and cache mismatch.
-   Scanner tests: held code, different code, empty frame, no-empty-frame fallback, explicit +1, multiple codes, stale result, rejected item, unknown registration, background/foreground, manual input, sound settings and successful draft write before beep.
-   Widget tests: missing stock setup and cart preservation, return confirmation and blocked states, opening deposit preview, refund and reconciliation views, EN/FIL, 320dp/200% text, tap target and semantics.
-   Migration and backup tests as above, including existing v6 sales and outbox byte-equivalent payload preservation.

### 15. Performance and commands

Use existing 10,000-sale file SQLite benchmark (Day 4: scan 2 ms, 10-line checkout 35 ms, history 11 ms, daily totals 2 ms, backup 5.4 s, restore validation 3.4 s on host). Add representative compensating returns and legacy refunds; report dataset, median/p95, backup size and reconciliation time. Targets scan \<200 ms, checkout/return and first history page \<1 s on comparable host; explain regressions, not phone guarantees. Index store/date/status and original sale/cohort references; avoid N+1 and full history loads in POS. Tag performance tests consistently.

``` bash
cd mobile
flutter analyze
flutter test --timeout 90s
# after changes, if schema/codegen required:
dart run build_runner build --delete-conflicting-outputs
dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/generated_migrations/
flutter gen-l10n
dart format lib test integration_test
flutter analyze
flutter test --exclude-tags performance
flutter test --timeout 90s
```

Use actual project command conventions; run focused tests during development and full suite at completion. Do not run build APK/AAB, signing, flutter run or device tests. Report commands actually executed and elapsed times.

### 16. Implementation order and estimate

1.  Preflight/gap analysis and accounting design --- 2h.
2.  Schema/migrations and transaction contracts --- 3h.
3.  Compensating returns and cost handling --- 5h.
4.  Opening deposits/refunds --- 4h.
5.  Inventory setup and scanner stabilization --- 4h.
6.  Reconciliation, history and localized UI --- 4h.
7.  Backup, regression/performance and documentation --- 4h. Total planning estimate 26h; not a deadline. Stop for approval if accounting ambiguity or migration risk cannot be safely resolved.

### 17. Owner-only acceptance checklist (not agent execution)

Back up outside phone; use same application ID/signing/profile, never uninstall. Verify v6 upgrade, actual audio at normal media volume, consecutive identical/different scans, manual fallback, camera lifecycle, offline airplane mode, inventory setup and cart preservation. Test cash and GCash returns after later stock movements, damaged goods, legacy deposits at multiple rates, partial refunds, daily totals and backup/restore using test data first. Verify merged release manifest permissions when owner builds; do not claim resolved from source manifest alone. Maintain manual fallback during controlled pilot. No production readiness claim until owner acceptance. Owner may defer phone testing during development; document unverified hardware behavior.

### 18. Deliverables and stop condition

Create `docs/day-04-01-gap-analysis.md`, `docs/day-04-01-summary.md`, `docs/day-04-01-manual-test-checklist.md`; update README and architecture, schema snapshots, migration helpers and tests. Summary must list changed files, actual schema/payload versions, accounting decisions, examples, test commands/results, performance, backup impact, known issues and proposed commit. Suggested commit (do not execute): `feat(pos): stabilize returns, opening deposits and reconciliation`. Explicitly disclose unsupported cases, hardware verification and manifest status. No APK, signing, install, commit, push or Day 5. Stop for owner review. Day 5 remains Palista/Pautang and must integrate with immutable sales/payment contracts only after approval.
