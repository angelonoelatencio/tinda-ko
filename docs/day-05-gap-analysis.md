# Day 5 — Gap Analysis: Palista / Pautang (customer credit)

Source: `docs/TindaKo_v2_Day_05_AI_Implementation_Plan.md`. Baseline: Day 4.1
(uncommitted on top of `7aa6d64`), schema v7, outbox payload v6, 467 tests.

## 1. Preflight findings (actual source, not the plan's assumptions)

| Area | What the code does today (v7) | Day 5 impact |
|---|---|---|
| `sales` | `payment_method` CHECK `IN ('cash','gcash')`; exactly one `sale` payment of the **whole total** (`salesInconsistencySql`) | A credit sale with no initial payment has no method and no payment row; the integrity rule must accept `total = paid + financed`. Needs a table rebuild (CHECK change + composite customer FK). |
| `sale_reversals`, `sale_returns` | Store `payment_method` (`cash`/`gcash`) and refund the **whole total** with one `sale_reversal`/`sale_return` payment | A credit-sale cancellation refunds only the paid part `P` through `sale_payments`, plus repayments `R` through a new refund table. Rebuild to widen the method CHECK (`credit`) and add the breakdown columns. |
| `sale_payments` | One `sale` payment per sale, signed rows, `sale_reversal`/`sale_return` minus the total | Unchanged table. For a credit sale the `sale` row is the actual initial payment (`net = P`), absent when `P = 0` (plan §6: no zero payment row). |
| `SettledPayment.settle` | Cash ≥ total, GCash exact total, no partial | New `SettledPayment.settleApplied` for the initial payment (cash tendered ≥ applied, change = tendered − applied; GCash exact applied). Existing behaviour unchanged. |
| `WriteLock` | One app-wide instance (`writeLockProvider`), used by every repository | Credit checkout, repayment, undo and cancellation all serialize on it: no limit race, no repayment/return race. |
| `InventoryLedger` | Lock-free, transaction-aware helper used inside repository transactions | Same pattern: new lock-free `CustomerLedger` used by `SalesRepository` (checkout/cancel) and `CustomerRepository` (opening/repay/correct/undo). |
| Outbox | Payload v6; `SyncRecorder` skips the demo store | Payload v7 adds six entity types. Pending v1–v6 rows are never rewritten. |
| Backup | `_storeScopedTables` + `salesInconsistencySql` on the staged copy | Add the new tables; credit rules are appended to `salesInconsistencySql` so `reconcile()`, backup validation and tests all check them. |
| Dashboard | Tiles for POS, Benta, Imbentaryo, … | New Palista tile (total owed, customers with debt). |
| Product codes | `TK-000001` generated in `ProductRepository`; quick registration from POS uses the same path | No change. The credit checkout uses the same cart, so a product registered from a scan gets its auto code too. |

The baseline was checked before coding: `flutter analyze` and
`flutter test --exclude-tags performance` were run in the background on
the unchanged Day 4.1 tree. Their results are recorded in the summary.

## 2. Decisions (proposed defaults — owner review)

1. **Ledger model.** Every change to a customer's debt is one immutable,
   signed `customer_debt_events` row (no zero events, store-wide
   sequence). Each positive origin (credit sale, opening debt, upward
   correction) creates one immutable `customer_debt_obligations` row.
   Reductions (repayment, downward correction, sale cancellation) are spread
   over obligations with append-only `customer_debt_allocations`; an undo
   writes negative allocation rows that reference the originals.
   Invariant: `balance = Σ events = Σ (obligation.amount − Σ allocations) ≥ 0`.
   The `customers.balance_centavos` cache is updated in the same transaction
   and checked by the integrity query.
2. **FIFO** by obligation `business_date`, then store `sequence`. Opening
   debts use their posting date, with the original date kept only as
   metadata (plan §5). Because opening debt is usually entered first, it is
   usually the oldest.
3. **Credit sales.** `sales.credit_centavos` is the financed part and
   `sales.customer_id` the customer. `payment_method` is the initial tender
   method, or `credit` when nothing was paid (`credit` is not a money
   method: no payment row, and cash/GCash totals ignore it). Revenue is
   recognized once, at the sale.
4. **Initial payment** uses one tender (cash with change, or confirmed
   GCash). A zero payment is allowed. Paying in full is refused with
   "use Cash/GCash": the existing checkout stays the only paid path.
5. **Bottle deposits** must be fully paid up front: `paid ≥ deposit total`,
   which is also a table CHECK (`total − credit ≥ deposit`). Deposit
   refunds stay cash/GCash outflows and never reduce debt.
6. **Credit limit.** `null` means unlimited and `0` means no new credit.
   The check is `balance + new credit ≤ limit` (equality allowed), done
   inside the lock. Opening debt and an undone repayment may exceed the
   limit (with a warning). New credit is then blocked; repayments are not.
7. **Due dates.** Optional per sale (Manila date). The customer's optional
   "payment term" (days) gives the default. No interest or penalties.
   Overdue means an outstanding obligation past its due date.
8. **Repayment** is refused above the balance (no wallet, no overpayment
   credit, no silent clamp). The FIFO preview is recomputed under the lock;
   if it changed, the posting is refused with `previewChanged` and the
   drawer shows the new preview.
9. **Undo repayment** writes a compensating event and negative allocations,
   and refunds by the original method. It is refused when:
   - any allocated obligation was cancelled (a sale reversed or returned);
   - the repayment was already partly refunded by a cancellation;
   - it was already undone.
10. **Corrections** (owner mode, reason required):
    - an upward correction is a new `correction` obligation;
    - a downward correction is allocated FIFO, never more than the balance;
    - a downward correction can be undone (that is the resolution path for
      the cancellation block). An upward correction is corrected by a
      downward one.
    - Opening debt is never edited or deleted.
11. **Credit-sale cancellation** (exact reversal and compensating return)
    checks `T = P + R + C + D`:
    - it cancels `D` with a `sale_cancel` event and allocation;
    - it refunds `P` with the existing `sale_reversal`/`sale_return` payment
      in the original method (no row when `P = 0`);
    - it refunds `R` per repayment and per method in
      `customer_repayment_refunds`, only the part allocated to this sale.
    - It is refused while `C > 0` (an active downward correction), with
      guidance to undo the correction first. Fully unpaid sales refund ₱0.
12. **Customers.** Names are required (1–80). Alias, phone and notes are
    optional, with length limits. Duplicate names are allowed with a
    warning and are never merged. Customers are archived only at a zero
    balance and reactivated explicitly. There is no hard delete.
    The archive timestamp is the tombstone, and `version` is bumped on
    every edit.
13. **Privacy.** Customer names, phones and notes are never logged. Notes
    are not shown on the sale receipt, and balances are not printed
    anywhere. Backups contain customer data unencrypted (as before), so the
    owner must keep them private.
14. **Owner mode** shows limits, corrections and undo. It is a display
    preference, not security; the PIN comes on Day 8.

## 3. Schema v8 (final names)

New tables:
- `customers`
- `customer_debt_obligations`
- `customer_debt_events`
- `customer_repayments`
- `customer_debt_allocations`
- `customer_repayment_refunds`

Rebuilt tables (`TableMigration`, all rows and IDs kept):
- `sales`: adds `customer_id` and `credit_centavos` (default 0), plus the
  CHECKs.
- `sale_reversals` and `sale_returns`: add `paid_refund_centavos`,
  `repayment_refund_centavos` and `credit_cancelled_centavos`, and widen
  the method CHECK to include `credit`.

Old rows get `credit = 0` and their old method, so no debt is invented.

## 4. Deviations from the plan

- There is no separate corrections table. A correction is a
  `customer_debt_events` row whose operation ID, hash and reason live on
  the event (one event per operation, `UNIQUE (store_id, operation_id)`).
- `customer_repayment_refunds` holds both kinds of refund: the refund from
  an undo and the refund from a credit-sale cancellation (`kind`).
- An upward correction cannot be undone directly; a downward correction
  offsets it.
- Opening debt FIFO uses the posting date (plan §5: "original date
  metadata only").

## 5. Changes found during implementation

- **Index prefix matching.** The migration's index helper used
  `contains`, so the v6 prefix `_refunds_` also matched the new
  `ix_repayment_refunds_*` before that table existed. It now matches an
  anchored `ix_<p>` / `ux_<p>` (v6, v7 and v8).
- **Customer validation** errors are returned in the Future (`create` and
  `update` are `async`), so the form shows them as plain text.
- **Settlement label.** "Partly paid" means part of the *debt* was
  collected or reduced. A payment made at checkout is shown in the sale
  detail, but the label stays "On credit" until a later payment. The
  owner decided to keep this behaviour (summary, known issue 2).
- **Due date** defaults from the customer's usual time to pay. A per-sale
  picker is not in the checkout yet (the repository accepts a date).
- **Narrow screens.** At 320 dp with 200 % text the three payment choices
  stack vertically. Side by side, "Utang" could not be tapped (found by the
  widget test).
- **List default filter** is "Lahat", so a new customer with no debt is
  visible at once.
- **Localization.** Three keys collided with the Day 4.1 opening-deposit
  keys (`openingTitle`, `openingConfirm`, `openingSave`) and were added as
  `debtOpening*` instead. The English dashboard tile keeps its existing
  label "Credit".
- **Outbox.** The cached `customers.balance_centavos` is never synced
  (derived from events, like inventory balances). A customer row is
  recorded on create and on edit, archive and reactivate.
