# Day 5 — Summary: Palista and Pautang (offline customer credit)

Plan: `docs/TindaKo_v2_Day_05_AI_Implementation_Plan.md`. Design and
decisions: [day-05-gap-analysis.md](day-05-gap-analysis.md). Phone checks:
[day-05-manual-test-checklist.md](day-05-manual-test-checklist.md).

Baseline: Day 4.1 (uncommitted on top of `7aa6d64`), schema v7, outbox
payload v6, 467 passing tests. Day 5 is **not committed**, as you asked.

## What was built

The app now has an offline **palista**: a customer list and a debt ledger.
There is still no backend, no HTTP, no cloud, no GCash API, no wallet and no
Day 6 cash-in/out.

- **Palista screen** (dashboard tile "Palista" in Filipino, "Credit" in
  English). The tile shows "₱X utang · N suki".
  - The list is the landing page: search by name, nickname or phone, with
    four filters (Lahat, May Utang, Bayad Na, Naka-archive).
  - Each row shows the balance in words: "May utang na ₱24.00", "Lampas
    na sa takdang petsa", "Lampas sa limitasyon". Status never relies on
    colour alone.
  - Every row action is in a three-dot menu: View, Receive payment, Edit,
    Archive / Bring back.
  - Create, edit and detail views open as drawers.
- **Customer form**:
  - only the name is required; nickname, phone, private notes and usual
    time to pay (none/7/15/30 days) are optional;
  - owner mode adds the credit limit (blank = no limit, ₱0 = no new credit);
  - a duplicate active name shows a warning. Duplicates are never merged.
- **Customer detail**:
  - balance (large), limit (owner) and time to pay;
  - unpaid items oldest first, with what is left and the due date or
    overdue status;
  - history with a running balance (All or Last 30 days, with the balance
    before the period) and lifetime totals.
- **Credit checkout ("Utang")**: a third payment choice in Bayaran.
  - Pick a customer, or quick-add one with the typed name prefilled.
  - Shows the current debt, the limit left or "no new credit", and an
    optional payment now (cash with change, or confirmed GCash).
  - Shows "New debt" and "Total debt after".
  - A bottle deposit must be paid now. The limit is checked under the
    write lock.
  - The done screen shows the new debt. History labels the sale "On
    credit / Partly paid / Paid" with the customer name, and has a credit
    filter.
  - Sale detail shows the customer, the financed amount and what is left.
- **Receive payment**:
  - amount or "Whole debt";
  - cash with change, or confirmed GCash;
  - an oldest-first breakdown and the balance after;
  - a confirmation screen ("not an official receipt").
  - The preview is re-checked under the lock: if the debt changed, the new
    breakdown is shown and the attendant confirms again.
- **Owner tools** (owner mode only):
  - **Panimulang Utang**: opening debt from the old notebook, once per
    customer. The amount must be confirmed and the old date is optional.
    It may exceed the limit (with a warning).
  - **Itama ang Utang**: add or reduce, reason required. A reduction is
    allocated oldest first and moves no cash.
  - **Undo** of a payment or downward correction: reason required. For a
    payment, the money is confirmed given back by the original method.
- **Returns and reversals of credit sales**:
  - money comes back by each method it came in: the paid part by the sale
    method, later payments by their own methods;
  - the unpaid part is cancelled, never refunded;
  - the return drawer shows this split;
  - blocked while a downward correction applies to the sale (undo it
    first).
- **Daily review** (Suriin ang mga Benta), new Palista section:
  - credit-sale revenue, new debt from sales, payments received, debt
    cancelled by returns, opening debt, corrections, and total owed at the
    end of that day;
  - Money section: debt payments and payments given back by cash and GCash.
  - Cash/GCash movement now includes collections minus repayment refunds.
  - Credit itself is never cash.
- **Backup and restore**: the six new tables are store-scoped.
  `salesInconsistencySql` checks the whole palista, so a tampered balance
  or an excessive refund is refused at backup and at restore.
- Filipino and English labels: 161 new keys in each language.

## Schema v8 (migration snapshot `mobile/drift_schemas/drift_schema_v8.json`)

New tables:
- `customers`
- `customer_debt_events` (signed, append-only, store-wide `sequence`, one
  per operation)
- `customer_debt_obligations`
- `customer_repayments`
- `customer_debt_allocations` (an undo adds negative rows via
  `reverses_allocation_id`)
- `customer_repayment_refunds`

Rebuilt with `TableMigration`, all rows and IDs kept:
- `sales`: `customer_id`, `credit_centavos` and three CHECKs;
- `sale_reversals` and `sale_returns`: method `credit`, plus
  `paid_refund_centavos`, `repayment_refund_centavos` and
  `credit_cancelled_centavos`. Old rows are backfilled with
  paid refund = total.

No customer, debt or obligation is invented for existing data. Migration
helpers are in `mobile/test/generated_migrations/schema_v8.dart`. The v1–v7
snapshots are unchanged.

Outbox **payload v7** adds six entity types: customer, debt event,
obligation, repayment, allocation and repayment refund. Pending v1–v6 rows
are never rewritten. The demo store writes no outbox, as before.

## Financial rules (as implemented)

- `customers.balance_centavos = Σ events = Σ (obligation − allocations)
  ≥ 0`. Every posting is one Drift transaction under the app-wide
  `WriteLock`, and is idempotent by `(store_id, operation_id)` plus a
  SHA-256 payload hash.
- Credit sale: `credit ≤ total − deposit`; `payment_method = 'credit'`
  exactly when nothing was paid now (then no payment row). Revenue is
  recognized once, at the sale.
- Limit: null = unlimited, 0 = none; `balance + new credit ≤ limit`.
- Repayments never exceed the balance (no overpayment, no wallet). FIFO is
  by obligation business date, then sequence.
- Cancellation: `total = paid now + repaid + noncash + still owed`, checked
  in code and in the integrity SQL.
- Undo of a payment is refused when:
  - it paid a sale that was later cancelled;
  - part of it was already given back;
  - it was already undone.

## Tests (executed)

| Check | Result |
|---|---|
| `flutter analyze` | No issues found |
| `flutter test --exclude-tags performance` | **513 passed, 0 failed** (baseline 464 non-performance; +49) |
| `flutter test --timeout 90s` (all, incl. 4 performance tests) | **517 passed, 0 failed** (7 min 45 s) |

New and changed tests:
- `test/features/credit/credit_ledger_test.dart` (34). Covers:
  - FIFO, limits, the equation and dates;
  - every credit-sale and cancellation case: unpaid, partly paid, repaid
    across sales, exact reversal, return, noncash block;
  - opening debt, corrections and undo rules;
  - duplicates and idempotency, rollback injection at 6 stages,
    concurrent limit and repayment races, cross-midnight;
  - outbox order, demo store with no outbox, statement.
- `test/core/database/migration_test.dart` (23):
  - v1–v7 → v8 equals a fresh v8;
  - a populated v7 store keeps every row with no invented debt;
  - a failing v7 → v8 step rolls back to v7;
  - a v9 file is refused.
- `test/features/backup/backup_sales_test.dart`: the round trip now
  includes a full palista. New refusals for a tampered balance and for an
  excessive repayment refund.
- `test/widgets/palista_test.dart` (10):
  - tile; quick-add credit checkout; history/detail; limit block;
  - repayment with change and undo; simple mode hides owner tools;
  - opening debt and correction; duplicate warning;
  - Filipino at 320 dp / 200 % text for the palista, detail, repayment,
    form and credit checkout.
- `test/widgets/app_navigation_test.dart`: Palista opens the list; the
  coming-soon page still works.
- `test/performance/credit_10000_test.dart` (new, file database).

### Performance (Windows desktop test host, file database; not a phone)

1,000 customers and **10,000 debt events**: 500 opening debts, 6,000 credit
sales, about 3,000 repayments, 300 corrections and 200 credit-sale returns.

| Measure | Time |
|---|---|
| Palista first page (all) | 14 ms |
| Customer search (nickname / phone) | 1 ms / 3 ms |
| Palista totals | 3 ms |
| Statement of the busiest customer | 3 ms |
| Credit checkout median / p95 | 13 / 16 ms |
| Repayment (preview + post) median / p95 | 10 / 13 ms |
| Daily totals (busy day) | 13 ms |
| Reconcile the whole ledger | 1,292 ms |
| Backup archive (create + verify) | 4,610 ms |
| Restore validation incl. palista check | 3,304 ms |

The archive was 63 MB with 6,000 sales and 10,000 events. Ceilings in the
test: search < 300 ms; statement, checkout p95, repayment p95 and daily
totals < 1 s.

### Full run

The complete suite (517 tests: 513 + 4 performance) passed in 7 min 45 s.
In that run the credit performance test was slower (checkout median 29 ms)
because it ran alongside the other suites, but stayed well under every
ceiling. The timings in the table above are from its standalone run.

## Usability changes made while testing

- At 320 dp and 200 % text, the three payment choices (Cash, GCash, Utang)
  did not fit side by side, and "Utang" could not be tapped. The choices
  now stack vertically on narrow screens with large text.
- The palista opens on **Lahat** (All), so a customer added with no debt
  is visible at once. "May Utang" is one tap away.

## Not done (by instruction)

- No APK/AAB, no signing changes, no `flutter run`, no device or emulator
  install. Phone testing is yours (checklist).
- No commit and no push. Day 6 was not started.
- SDK, application ID, build config and manifest were not changed (no
  INTERNET permission added).

## Known issues and unresolved decisions (please review)

1. **Owner mode is not a lock.** Limits, corrections and undo are hidden in
   simple mode only. Anyone can switch modes until the PIN (Day 8). The
   form says so.
2. **"Partly paid" meaning (decided: keep as is).** Settlement is derived from the *debt*:
   - "On credit" means nothing collected on the debt yet;
   - "Partly paid" means part of the debt was collected or reduced;
   - "Paid" means fully settled.

   A sale with a payment at checkout and the rest on credit shows "On
   credit" until a later payment. The detail drawer shows both amounts.
   The owner decided to keep this: a payment at checkout does not make
   the sale "Partly paid".
3. **Due date** comes from the customer's usual time to pay. There is no
   per-sale date picker at checkout yet (the repository accepts one).
4. **Upward corrections cannot be undone directly.** Reduce instead. A
   downward correction can be undone.
5. **A credit-sale return is blocked** while a downward correction is
   applied to that sale. The owner must undo the correction first. This
   keeps the cancellation equation exact.
6. **Undoing a payment is refused** if it paid a sale that was later
   returned, or part of it was already given back. Use a correction
   instead.
7. **The list shows up to 200 customers** per filter (biggest debt first);
   search reaches the rest. Fine for a sari-sari store, but noted.
8. **Customer data in backups** (names, phones, notes, balances) is
   unencrypted, like the rest of the backup. Keep backup files private.
   Nothing is logged.
9. **Carried over and still unverified:**
   - merged-manifest INTERNET from plugins (Day 2 known issue 1);
   - the scanner beep on a real phone.

   Neither is claimed resolved.
10. The English dashboard label stays "Credit" (existing key); the screen
    title is "Palista" in both languages.

## Proposed commit message (not committed)

```
feat(credit): add offline palista and customer debt ledger

- schema v8: customers, debt events/obligations/allocations, repayments,
  repayment refunds; sales/reversals/returns rebuilt with credit columns
- outbox payload v7 (six new entity types); v1–v6 rows untouched
- credit checkout (Utang) with limit, deposit-paid-now rule, optional
  initial payment and due date from the customer's term
- repayments (FIFO preview re-checked under lock), opening debt,
  corrections and undo, with idempotency and atomic postings
- safe credit-sale reversal/return: refund paid part and repayments by
  method, cancel the unpaid part; integrity SQL covers the palista
- Palista screen, customer drawers, statement, dashboard tile, review
  rows, sales history settlement labels and credit filter (EN/FIL)
- tests: ledger, migration v7→v8, backup, widgets at 320 dp/200 %,
  1,000-customer / 10,000-event performance
```
