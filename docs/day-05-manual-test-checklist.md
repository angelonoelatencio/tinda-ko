# Day 5 — Manual Test Checklist: Palista and Pautang

For the owner's own phone testing. Use made-up names and numbers (for example
"Ana Santos", "Ben Cruz"), not real customers, until you have finished the
checklist. Mark each line ✅ or ❌ and write what you saw.

Before you start:
- [ ] Make a backup (Settings → Backup) of the Day 4.1 data.
- [ ] Install the Day 5 debug build over the Day 4.1 build. Do **not**
      uninstall first: an uninstall deletes the data.

## 1. Upgrade keeps everything (schema v7 → v8)

- [ ] The app opens. Products, prices and product codes (owner mode) are
      the same.
- [ ] Inventory counts and stock history are the same.
- [ ] Sales history, receipts, returns, reversals and deposit refunds are
      all still there, with the same totals.
- [ ] Panimulang Deposito (owner) shows the same remaining bottles and
      amounts.
- [ ] Suriin ang mga Benta for an old day shows the same numbers. The new
      Palista section shows ₱0.00 owed.
- [ ] The Palista tile opens an empty list. No customer or debt was
      created by the upgrade.

## 2. Customers

- [ ] Home → **Palista**. The list opens with a search box and the filters
      Lahat / May Utang / Bayad Na / Naka-archive.
- [ ] **Bagong Suki**: save with only a name. The customer appears at once.
- [ ] Save with an empty name: you see "Type the customer's name."
- [ ] Add a second customer with the same name: a warning asks for a
      nickname. Both are kept.
- [ ] Search by part of the name, the nickname and the phone. Each one
      finds the customer.
- [ ] Three-dot menu → Edit: change the phone and save. The change shows.
- [ ] Simple mode: the form has **no** credit limit field. Owner mode: it
      does, with the note that owner mode is not a lock.

## 3. Credit sale (Utang)

- [ ] Ring up 2 items. **Bayaran → Utang**. The complete button stays off
      until a customer is chosen.
- [ ] Type a new name → **Add "…" as a new customer** → the name is
      prefilled → save. The customer is selected.
- [ ] With "Paid now" blank, you see **New debt** = the total and
      **Total debt after**.
- [ ] Type a partial payment in cash (e.g. ₱5 of ₱24). The new debt goes
      down. Type cash received (₱10): the change (₱5) is shown.
- [ ] Complete. The done screen shows the new debt and the change.
- [ ] Mga Benta: the row says "On credit · <name>". The **On credit**
      filter shows only credit sales.
- [ ] Sale detail shows the customer, the amount on credit and what is
      left.
- [ ] Try Utang for a sale with a **bottle deposit** and nothing paid now:
      it is refused, because the deposit must be paid now. Pay at least
      the deposit amount and it goes through.
- [ ] GCash as the payment now: it needs the "I checked my GCash app" tick.

## 4. Credit limit (owner mode)

- [ ] Give a customer a limit of ₱10. Credit sale of ₱12: you see "Can
      still borrow ₱10.00" and the over-limit message, and it is refused.
- [ ] Pay ₱2 now: the sale goes through (₱10 = the limit is allowed).
- [ ] Limit **₱0**: "No new credit for this customer". Credit is refused,
      but receiving a payment still works.
- [ ] Clear the limit (blank): no limit.

## 5. Receive payment

- [ ] Row menu → **Receive payment**. Type an amount smaller than the
      debt. The oldest items are paid first, and you see the remaining debt
      after.
- [ ] **Whole debt** fills in the full balance.
- [ ] An amount larger than the debt is refused ("more than the customer
      owes").
- [ ] Cash with change: the change is shown before and after saving.
- [ ] GCash: needs the confirmation tick. A reference is optional.
- [ ] After saving: "Received ₱X (Cash). Remaining debt ₱Y." and "Not an
      official receipt."
- [ ] The list and the dashboard tile show the new balance at once.
- [ ] Tap the button twice quickly: only one payment is recorded.

## 6. Owner tools

- [ ] Customer detail → **Panimulang Utang**: amount ₱50, optional old
      date, tick "I checked this amount against the old notebook", then
      save. The balance goes up by ₱50.
- [ ] The opening-debt button is gone afterwards (once per customer).
- [ ] **Itama ang Utang → Bawasan** ₱4 with a reason: the breakdown is
      shown and the balance goes down. Without a reason, saving is not
      possible.
- [ ] **Dagdagan** ₱3 with a reason: the balance goes up.
- [ ] History: **Undo this payment** → reason + "I gave back ₱X (Cash)"
      tick → the balance goes back up, and the line says "Undone".
- [ ] Undo a downward correction: the balance goes back up.
- [ ] Simple mode: no Panimulang Utang, no Itama, no Undo.

## 7. Returns and reversals of credit sales

- [ ] An **unpaid** credit sale → Bawiin (exact reversal) → the debt goes
      down by the sale amount, and **no money** is given back.
- [ ] A credit sale with ₱5 paid now and ₱7 on credit → Ibalik ang Binili:
      the drawer says "Give back ₱5.00 (Cash)" and "Debt cancelled (not
      refunded): ₱7.00".
- [ ] A credit sale that was **partly repaid** later (for example by GCash),
      then returned: the GCash part is given back as GCash, and the rest of
      the debt is cancelled.
- [ ] Undoing a payment that paid a returned sale is refused, with a
      plain message.
- [ ] After a downward correction on a sale, returning it is blocked with
      "Undo that correction in Palista first". Undo the correction and the
      return works.
- [ ] Deposits on credit sales are refunded as before (cash/GCash), and the
      debt does not change.

## 8. Due dates and overdue

- [ ] Customer with a usual time to pay of 7 days: the checkout shows
      "Due date: <today + 7>".
- [ ] (Phone date only for testing, then set it back.) After the due date,
      the row says "Past due date" in words, in red.

## 9. Daily review and totals

- [ ] Suriin ang mga Benta (today): the Palista section shows credit sales,
      new debt, payments received, debt cancelled by returns, opening debt,
      corrections, and the total owed at the end of the day.
- [ ] Money section: debt payments (cash / GCash) are included, and credit
      is **not** counted as cash.
- [ ] "No problems found in the records." at the bottom.

## 10. Archive

- [ ] A customer who owes money: the menu has **no** Archive.
- [ ] A customer at ₱0: Archive → confirm. They move to Naka-archive with
      their history kept, and are not offered at checkout.
- [ ] **Bring back to list**: the customer is active again.

## 11. Backup and restore

- [ ] Make a backup after the steps above. Restore it: the customers,
      balances, history and totals are identical.
- [ ] Restore the Day 4.1 backup made at the start: it opens with an empty
      palista and all old sales intact.

## 12. Senior-friendly checks (Filipino, largest text)

- [ ] Phone text size at maximum. Palista list, customer detail, Receive
      payment, Panimulang Utang, Itama and the Utang checkout: nothing is
      cut off, and every button is easy to tap.
- [ ] On a narrow phone the Cash / GCash / Utang choices stack in one
      column and every label is whole.
- [ ] TalkBack reads the balance and the new debt when they change.

## 13. Privacy and offline

- [ ] Airplane mode on for the whole checklist: everything works.
- [ ] Nothing asks for an ID, contacts, SMS or an address.
- [ ] Private notes are not shown on the sale receipt or the done screen.
