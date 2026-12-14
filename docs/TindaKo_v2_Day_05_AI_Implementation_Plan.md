# TindaKo v2 — Day 5 AI Implementation Plan
## Palista / Pautang: Offline Customer Credit Management

**Baseline:** Day 4.1 implementation summary, December 13, 2026; schema v7; outbox payload v6; 467 passing tests; Flutter 3.50.1 / Dart 3.14.0. Day 4 baseline commit reported as `7aa6d64`; Day 4.1 was uncommitted at report time. Verify actual HEAD and working tree before changes.

## 1. Mission and boundaries
Implement customer management, credit checkout, initial payments, subsequent repayments, immutable receivables ledger, statements, corrections and credit-sale cancellations. Keep single-store, single-selling-device, fully offline Flutter/Riverpod/Drift SQLite architecture. Use existing WriteLock, InventoryLedger, sales repositories, scanner, pricing, backup and outbox patterns. No backend, HTTP, cloud, Firebase, GCash API, wallet balance management or Day 6 cash-in/cash-out. No APK/AAB generation, signing, flutter run, device installation or mandatory physical device/emulator testing. Owner handles phone acceptance. Do not commit, push, reset user changes or start Day 6 without approval.

## 2. Preflight and source-derived baseline
Read README, architecture, Day 4 and 4.1 summaries, gap analyses, owner checklists, actual schema snapshots and tests. Run analyzer and baseline tests; record discrepancies before coding. Preserve all 467 existing test behaviors except explicitly justified contract changes. Day 4.1 reports final 467/467, analyzer clean; earlier SKU visibility assertion corrected and performance test timed out on a busy host. Standalone 10,000-sale test passed in 8m44s. Do not claim phone performance or hardware validation.

Existing contracts: sales and payments are atomic/idempotent; exact reversal requires unchanged stock; compensating full-sale return supports subsequent stock movements, original cost restoration per pool, supplies never restock, accepted empties returned to customer, active deposit refund blocks cancellation. Opening bottle deposits are separate liabilities. Manila business date UTC+8. Product codes TK-000001 generated transactionally from highest reserved number including tombstones; no manual SKU. Scanner uses 1.5s absence heuristic, hardware unverified. Owner mode is display preference, not authentication. Existing cash totals are movements, not physical drawer balances. Preserve these contracts unless an explicit Day 5 extension is documented.

## 3. Customer management
Add Palista dashboard tile showing total outstanding and number of indebted customers. Customer list search by name, alias, optional phone; filters May Utang / Bayad Na / Lahat / Archived. Create with required trimmed display name, optional alias, phone, notes, optional credit limit in centavos, optional due-date preference. No government ID, contact permission, SMS, internet or address required. Duplicate names allowed with warning and disambiguation; never silently merge customers. UUID identity, store-scoped references, version guards, UTC timestamps and tombstones. Archive only when balance zero and no unresolved obligations; historical references remain. Reactivation explicit. No hard delete or automatic merge. Limit notes and fields; do not log customer PII. Owner-only display for limits/corrections, with clear warning that PIN is deferred to Day 8.

## 4. Ledger and monetary invariants
All money signed checked integer centavos, no floating point. Customer debt ledger append-only: positive charge/opening debt/repayment reversal/upward correction; negative repayment/credit cancellation/downward correction. Each event has UUID, store/customer, operation ID, sequence, business date, UTC timestamp, device, reason where applicable, source reference, reversal reference and signed amount. No zero events. Balance = sum of events; cached balance optional, transactionally maintained and reconciled. Never negative; no customer wallet or overpayment credit in Day 5. Maintain per-obligation outstanding amounts through immutable allocations and their reversals; FIFO oldest business date then stable sequence, with explicit allocation preview. Never allocate across customers/stores. Customer balance equals sum of outstanding obligations. Do not derive debt from current product prices. Historical sale snapshots immutable. Opening debts and corrections are not sales or cash. Separate customer receivables from bottle deposit liabilities; never net them silently.

## 5. Opening customer debts
Support transition from handwritten palista: owner records opening debt per customer, amount, original date if known, note/reference and explicit confirmation. One opening entry per customer; subsequent changes use reasoned corrections, not another opening. Posting date today, original date metadata only; no backdated daily sales, cash, stock or GCash movement. No fictitious itemized sale. Opening debt creates allocatable obligation. Show separate Panimulang Utang label in statements. Reject duplicate operation, negative/zero amounts and overflow. Opening debt may exceed configured limit with explicit warning; block further credit until within limit. Repayments remain allowed. Preserve old notebooks for reference.

## 6. POS credit checkout
Add Ilista / Utang payment option to existing Bayaran drawer. Select or register customer inline without losing persistent cart. Show total, current debt, initial payment, new debt, resulting balance, optional credit limit and due date. Initial payment optional, zero allowed; if full amount paid use existing paid checkout instead. One initial tender method (cash or manually confirmed GCash), no split cash+GCash. Cash received >= applied amount, change = received - applied; debt = total - applied. GCash requires explicit external confirmation, optional reference, exact applied amount, no credentials. No payment row for zero initial payment. Use existing quote, add-ons, services, bulk/tingi, stock setup, price-change acceptance, consumption guards, barcode and favorites. Revalidate customer active status, limit, balance, price and stock inside posting transaction. Credit limit null = unlimited; zero = no new credit; equality allowed. No silent override; owner may explicitly edit limit separately. Due date optional, Manila date, no automatic interest or penalties. No sale if credit amount <=0. Keep existing cash/GCash checkout behavior unchanged.

### Bottle deposits on credit — proposed conservative policy
Deposit component must be paid upfront in the initial tender; only merchandise/services/charges can be financed. Example: goods ₱30 + deposit ₱5, initial payment ₱5, debt ₱30, sales revenue ₱30, deposit liability ₱5. Reject initial payment below deposit total. Preserve existing accepted-empty inventory and original-rate deposit refund workflow. Deposit refunds are actual cash/GCash outflows, never automatic debt reductions. If a deposit refund is active, credit-sale cancellation remains blocked until refund undone under existing rules. Document this policy for owner review.

## 7. Atomic checkout and idempotency
One WriteLock and one Drift transaction; use transaction-aware InventoryLedger, never nested repository locks. Requote, validate stock and credit, post sale and line snapshots, inventory and empties, actual initial payment, debt obligation/event, deposit events, outbox and draft completion together. Operation UUID + canonical payload hash; same ID/same payload returns existing result; same ID/different payload rejected. Concurrent double taps and simultaneous repayments/checkout cannot exceed limit or produce duplicate receipts. Failure at any stage rolls everything back. Preserve sale receipt sequence and actual payment amounts; never create fake cash payment for financed amount. Add clear settlement status derived from ledger, not mutable sale totals. Draft customer selection and payment intent local only; revalidate on reopen, never persist a claim that GCash transfer occurred without fresh confirmation.

## 8. Repayments and allocation
From customer detail, large Magbayad ng Utang button. Show balance, quick exact/full amount, custom amount, cash/GCash, optional reference, preview FIFO allocation, confirmation and resulting balance. Cash tender/change supported; GCash external confirmation required. Reject applied amount > outstanding, zero/negative, archived customer, stale quote; do not silently clamp. Recompute allocations inside lock; if preview changed require confirmation again. Payment event, allocation rows, debt reduction, financial movement and outbox atomic. No inventory or sales revenue effect. Receipt summary with customer, amount, method, allocation and remaining balance; not BIR invoice. Repayment history immutable. No automatic reminders, interest, collections or Day 6 wallet movements.

## 9. Debt corrections and repayment undo
Owner-mode correction requires reason, amount, direction and explicit preview. Upward correction creates separate obligation (not sale); downward correction allocates against outstanding obligations and cannot exceed balance. Never use correction to conceal a sale return or actual cash payment. Preserve audit trail. Undo repayment through compensating event, original allocations and actual refund by original method; confirm money returned, prevent duplicate undo. Restore debt even if limit exceeded; warn and block new credit. If original obligation has been cancelled or allocation restoration is ambiguous, refuse with explanation rather than creating orphan debt. Initial payments are part of sale settlement, not standalone repayment undo. Opening debt and corrections cannot be edited/deleted; correction reversals must preserve nonnegative balances and allocation integrity. No write-off accounting beyond explicit noncash downward adjustment; report separately for Day 7.

## 10. Credit-sale cancellation and compensating return
Extend both existing exact reversal and compensating full-sale return paths. Never refund unpaid money. Determine original total T, active actual initial payment P, subsequent active repayments allocated to this sale R, noncash reductions C, outstanding D; validate T = P + R + C + D (including paid deposit in P). Cancel remaining D and refund only P+R, preserving original methods per payment source. Noncash reductions C are not refunded. If noncash allocation or prior undo makes safe cancellation ambiguous, block and explain; proposed default is to block credit-sale cancellation with active noncash correction allocations until resolved. No reallocation of other customers' debts. A repayment spanning several sales is refunded only for the amount allocated to the cancelled sale; retain other allocations. Record immutable refund allocation linked to original payment, cap cumulative refunds at original paid amount, prevent later undo of a partially refunded repayment unless explicitly supported; default refuse and explain. Support multiple refund methods only as separate original-source refunds, not new split-tender checkout. Confirm each actual refund; external GCash is manual. No automatic transfers.

Reuse existing exact reversal eligibility and compensating per-pool return at original quantity/value/unknown cost, no supply restock, accepted empties returned, insufficient empties block, active deposit refund blocks. One cancellation across both paths; no partial merchandise returns. Atomic debt cancellation, refund events, deposit cancellation, inventory movements, sales return/reversal and outbox. Record today Manila; original day unchanged. Example: sale ₱100, initial cash ₱20, later GCash repayment ₱30, debt ₱50; return cancels ₱50 debt, refunds ₱20 cash and ₱30 GCash, reverses ₱100 revenue on return date. No refund of unpaid ₱50. Fully unpaid sale returns with zero cash refund. Fully paid credit sale refunds actual paid amounts. Preserve old noncredit cancellation behavior. Test race between repayment and return.

## 11. Financial reconciliation
Extend Suriin ang mga Benta and daily totals with credit sales revenue, new receivables, initial cash/GCash receipts, debt collections by method, repayment refunds, credit cancellation, opening debt, noncash corrections, ending receivables and separate deposit liabilities. Revenue recognized once at sale, net returns on actual return date. Cash/GCash net movement = actual sale receipts + debt collections - actual refunds + existing deposit-related movements (avoid counting deposits twice when included in sale payments). Opening balances and noncash corrections never cash/revenue. Credit sales are not a payment method for cash totals. Existing deposit opening/refund accounting unchanged. Show as-of day ending balances using event sequence/date; no claim of drawer count, profit or wallet balance. Reconcile customer balance vs obligations, allocations vs payments, sale settlement vs total, cancellation vs refunds, store scope, outbox references and inventory linkage. Read-only discrepancy screen; no silent repair.

## 12. Proposed schema v8 and migration
Inspect v7 actual tables before final names. Proposed tables: customers, customer_debt_events, customer_debt_obligations (immutable origin), customer_repayments, customer_debt_allocations (append-only signed allocations/reversals), customer_repayment_refunds (source-linked immutable actual refunds). Optional cached customer balances with integrity checks. Extend sales settlement/customer reference and sale payment/cancellation constraints as required; use additive columns or safe Drift TableMigration rebuild preserving all IDs, rows, sequences, self/child FKs and historical payloads. Do not fabricate debt for old sales; existing sales remain paid under original semantics. All new entities store-scoped composite FKs, integer checks, uniqueness for operation IDs, source event and reversal links, indexes customer/date/sequence, sale/obligation, allocation/payment, active customers. Ensure one opening per customer, one cancellation per sale, allocation/refund caps enforced transactionally. No destructive migration, no rewriting v1–v7, no FK disabling inside transaction. Validate foreign_key_check, integrity, populated v7 fixture and rollback; all v1–v7 upgrade paths equal fresh v8 schema. Newer schema refused unchanged. Generate schema snapshot/helpers. Proposed v8 subject to actual code inspection; document deviations.

## 13. Outbox and offline identity
Propose payload v7 for new/changed contracts; preserve all pending v1–v6 entries byte-for-byte. Add entity types and dependency order (customer before obligation/events, sale before linked debt, repayment before allocation/refund). Same transaction as domain writes; demo profile suppresses outbox, real profile cannot bypass. UUID permanent identity, UTC timestamps, store/device and versions. Drafts local only. No network, sync implementation or pruning unacknowledged events. Preserve automatic product codes TK-000001 across all registration paths, existing immutable SKUs, tombstones and optional barcodes. Do not introduce manual SKU input or change code generation for future multi-device collision handling.

## 14. UI and localization
Filipino-first, English selectable. Dashboard Palista tile, customer list with prominent balance, customer detail statement, Magbayad ng Utang, Ilista ang Benta, Panimulang Utang, Itama ang Utang, Natitirang Utang, Takdang Petsa, Bayad Na, Limitasyon sa Utang. Use familiar words and review Filipino with owner. Large primary controls 56–96dp, minimum 48dp targets, 320dp portrait at 200% text, scrollable drawers, visible errors and confirmations, no color-only status. Keep existing three-dot menus, full-screen scanner and cart. Show customer name and resulting debt before posting; avoid exposing balances on public receipt unless appropriate. Owner mode is not access control; do not imply PIN protection. No new scanner timing/audio behavior unless regression requires it; existing 1.5s heuristic and actual audio remain owner validation items.

## 15. Statements and history
Customer detail shows current balance, total credit purchases, opening debt, repayments, refunds, corrections, optional overdue obligations, date filter and chronological running balance. Compute opening balance before selected date range, then signed events in stable order; show linked receipt/item details and actual payment method. Distinguish original purchase date from posting date. Show remaining obligation amounts, not just total. Search by customer/receipt. Sales history labels Utang / Bahagyang Bayad / Bayad Na / Ibinalik; old paid sales unchanged. No external sharing, printing, SMS or fiscal invoice required. Do not expose private notes on customer-facing summary.

## 16. Backup and recovery
Keep existing archive format and same-store restore rules. Stage v7 and older backups through migrations before replacing live DB; validate new store-scoped tables, customer balances, allocation caps, payment/refund totals, sale linkage, deposits, inventory, outbox and draft integrity. Reject corrupt/cross-store/newer backups without touching live data. Roundtrip v8 including opening debts, credit sale, repayments, corrections, return, tombstones, outbox and cart. Test interrupted restore before/after swap using existing journal and rollback. Preserve automatic codes and original IDs. Backups remain unencrypted unless separately approved; warn owner about customer PII, keep external backup securely. Do not prune pending outbox; archive growth deferred Day 9.

## 17. Scenario acceptance matrix
| Scenario | Expected result |
|---|---|
| Credit sale ₱100, no payment | Revenue 100; debt 100; cash 0; stock deducted |
| Additional credit sale ₱50 | Debt 150; revenue +50 |
| Cash repayment ₱60 | Debt 90; cash +60; revenue unchanged |
| Sale ₱100, initial cash ₱40, tender ₱50 | Debt 60; cash net +40; change 10 |
| GCash repayment ₱30 | Debt -30; GCash +30; no revenue |
| Limit ₱200, balance ₱180, new debt ₱30 | Refused; no writes |
| Same limit, new debt ₱20 | Accepted |
| Opening debt ₱250 | Debt +250; no revenue/cash/stock |
| Deposit sale goods ₱30 + ₱5 deposit | Initial payment >=5; debt <=30 |
| Repayment above balance | Refused, no writes |
| Repayment spans two obligations | FIFO allocations; sum equals actual payment |
| Undo repayment ₱60 | Debt +60; actual refund -60; no revenue |
| Unpaid sale return ₱100 | Debt -100; revenue -100; cash refund 0 |
| Part-paid return 100/20 cash/30 GCash | Debt -50; refund 20 cash +30 GCash; revenue -100 |
| Return after later stock movements | Original-cost compensation; later sale unchanged |
| Return with active deposit refund | Refused until valid undo |
| Return with active noncash reduction | Refused with resolution guidance |
| Duplicate operation/retry | Exactly one posting |
| Crash during checkout/repayment/return | Entire transaction rolled back |
| Cross-midnight repayment | Collection on actual Manila date, no duplicate revenue |
| Archived customer with balance | Archive refused |
| Restore v7 backup | Old data intact, no invented receivables |
| Unknown barcode registration in credit cart | Auto code, cart/customer preserved |

## 18. Automated tests and performance
Preserve 467 baseline tests; add domain tests for centavos, limits, allocation order, opening, due dates, reconciliation, refund caps and overflow. Repository tests for every matrix case, cross-store FKs, concurrent limit checks, repayment/return race, duplicate operations, stale previews, rollback injection at each posting stage, demo isolation, outbox ordering, exact and compensating returns, partial refund of multi-sale repayment, refusal of unsafe undo. Widget tests customer creation/search, duplicate names, credit checkout, cash change, manual GCash, insufficient deposit payment, limit errors, statement, correction/undo, return preview, cart persistence, 320dp/200% EN/FIL, hidden SKU. Migration and backup tests as above. Fake scanner/audio tests preserve prior contracts; no hardware claim.

Host performance: retain 10,000-sale test and add representative 1,000 customers, 10,000 debt events with mixed credit sales/repayments/returns; measure indexed customer search, statement first page, balance, checkout, repayment, daily reconciliation and backup. Proposed targets search <200ms, first page/checkout/repayment <1s on comparable idle host; report actual median/p95 and dataset, not phone estimates. Day 4.1 host baseline scan 8ms, 10-line checkout 89ms, return median54ms, reconciliation479ms, archive ~103MiB. Avoid masking regression by changing assertions/timeouts without explanation. Separate performance run if host busy.

## 19. Implementation sequence and commands
1. Preflight, gap analysis and owner policy review; baseline analyzer/tests.
2. Pure domain money, debt events, allocation and cancellation calculations.
3. Schema v8 migration and outbox contracts; migration tests.
4. Customer/debt repositories, opening balances, repayment and correction transactions.
5. POS credit integration, cancellation/refund paths and reconciliation.
6. UI, localization, statements, backup integrity and regression tests.
7. Performance, documentation and handoff; stop for approval.

From mobile directory, use actual project tooling:
```sh
flutter analyze
flutter test --exclude-tags performance
dart run build_runner build --delete-conflicting-outputs
dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/generated_migrations/
flutter gen-l10n
dart format lib test integration_test
flutter analyze
flutter test --exclude-tags performance
flutter test --timeout 90s
```
Run targeted new tests and standalone performance tests as appropriate. Record actual results, failures and reruns. No build/install/run/signing commands. If baseline fails, investigate without deleting tests or user data.

## 20. Proposed owner decisions and exclusions
Defaults requiring review: one initial tender, no discounts/split tender, deposits paid upfront, FIFO allocation, no overpayments/customer wallet, optional due dates and limits, no interest, one opening debt per customer, full-sale returns only, refund actual paid amounts by original methods, block ambiguous noncash correction cancellation and unsafe repayment undo. Owner mode remains nonsecure until Day 8. No customer reminders, printing, sharing, cloud, multi-device, GCash cash-in/out, cash drawer opening/closing, full expense/profit reporting or Day 6. Existing scanner success beep, 1.5s absence heuristic and merged release manifest INTERNET permission remain unverified. Do not claim production readiness.

## 21. Deliverables and completion gate
Create docs/day-05-gap-analysis.md, docs/day-05-summary.md, docs/day-05-manual-test-checklist.md; update README and architecture with schema, ledger equations, transaction boundaries, examples, decisions, known issues and roadmap. Include generated migration snapshot/helpers, actual test counts, performance results, files changed, proposed commit message `feat(credit): add offline palista and customer debt ledger`. Report deviations, unresolved issues and owner decisions. Owner checklist includes backed-up v7 upgrade, airplane-mode credit sale/repayment/return, duplicate scanner behavior, customer statement, cash/GCash reconciliation, backup/restore and senior usability; owner executes independently, not mandatory agent testing. Do not uninstall existing app. Completion means implemented and host-tested, not production acceptance. Stop without commit/push or Day 6.

**Planning estimate:** 30–36 development hours, subject to source inspection and test runtime; not a deadline. Day 5 completion advances 5 of 10 major milestones (50%), not measured effort or production readiness.
