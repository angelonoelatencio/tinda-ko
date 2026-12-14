# TindaKo — Day 4.1 Manual Test Checklist (Owner, on a phone)

These checks are for the owner after building and installing the app
yourself. They are **not** an agent acceptance gate, and the agent ran none
of them. Use **synthetic test products** first, not real store data.

Before you start:

- [ ] **Make a backup first** (**Settings → Backup → Make a backup**) and
      copy the `.zip` off the phone. Day 4.1 upgrades the database to
      **schema v7**.
- [ ] Install over the existing Day 4 app, with the **same app ID, signing
      and profile**. **Never uninstall** to fix an install error.
- [ ] After the update, open **Mga Benta**: every sale, refund, reversal and
      the daily totals from before are unchanged. Open **Imbentaryo** and
      **Paninda**: stock and products are unchanged.

Test setup (as for Day 4): item **A** (untracked, barcode), item **B**
(tracked, counted, barcode), item **C** (softdrink with a ₱5 deposit and an
empty-bottle pool), a service with a supply (e.g. printing with paper).

## 1. Continuous scanning on the phone (the Day 4 limit)

- [ ] **Magbenta → I-scan ang paninda**, hold item **B** under the camera
      for 10 seconds: it is added **once**, one beep.
- [ ] Move **B** fully away for about **2 seconds**, bring it back: it is
      added again (× 2), one beep.
- [ ] Move it away for less than a second and back: **not** added again.
- [ ] Scan **A** right after **B**: added at once.
- [ ] The added panel says how to add the same item again; **+1 pa** adds one
      more without scanning.
- [ ] Note how long "away" must be on your phone. If 1.5 s feels wrong (too
      slow, or items added twice), tell the agent the phone model and what
      you saw: the gap is one constant.

## 2. I-set ang Stock (items that cannot be sold yet)

- [ ] Add a new tracked product **D** with a barcode but no stock pool.
      Scan it in Magbenta: the panel says stock is not set up and shows
      **I-set ang Stock**.
- [ ] Tap it: the stock form opens on **D**. Save (own stock), then enter
      the counted stock (e.g. 6) and save. The panel now shows **D** ready
      with **Add**; nothing is added until you tap Add.
- [ ] With **D** in the cart from before and its pool switched off in
      Imbentaryo, the POS shows **I-set ang Stock** above the cart. Your
      cart is still there after you come back.
- [ ] **Imbentaryo → I-set ang Stock** (top bar) lists items with no stock,
      not counted, switched off, or at zero, with the reason. A shared pool
      (e.g. oil in two sizes) is **one** row.

## 3. Ibalik ang Binili (Return Sale)

- [ ] Sell **B** × 2. Right away, **Mga Benta → ⋮ → Ibalik ang Binili**: the
      drawer first explains that **Bawiin ang benta** is still possible and
      offers it.
- [ ] Sell **B** again (so stock moved), then return the earlier sale:
      **Bawiin** is not offered (or refuses); the return is allowed.
- [ ] The drawer shows the amount and the **original method** (cash or
      GCash). **Ibalik ang Binili** stays disabled until you choose, for
      each item, **Maibabalik sa Stock** or **Hindi na Maibabalik sa
      Stock**, type the **Dahilan ng Pagbabalik**, and tick both
      confirmations.
- [ ] After saving: the row is crossed out and says **Ibinalik**; the daily
      card shows **Mga ibinalik −₱…**; stock is back only if you chose
      Maibabalik.
- [ ] A printing service: its paper cannot be put back (the choice is
      disabled).
- [ ] Item **C** with an empty bottle left at the sale: the drawer says to
      give the empty back and that the deposit is cancelled; you must tick
      that you checked the bottles. If you refunded a bottle of that sale
      first, the return is refused until you undo that refund.
- [ ] A returned sale's ⋮ menu offers no more refunds, reversals or
      returns. Tapping the row shows the return, the reason, and (owner
      mode) the cost put back and the cost lost.
- [ ] Return a sale from yesterday: **today's** totals go down; yesterday's
      are unchanged.

## 4. Panimulang Deposito (owner mode)

- [ ] Switch to owner mode. **Mga Benta → Panimulang Deposito** (top bar).
      Simple mode does not show it.
- [ ] Enter: empty bottle **Bote**, ₱5, **12** bottles (and optionally a
      second rate). The total shows **₱60.00**. Tick the confirmation and
      save. **No** sale, cash or stock appears anywhere.
- [ ] The add button is gone: opening deposits are entered **once**.
- [ ] ⋮ → **Isauli ang deposito**: 3 bottles → "Ibalik ang ₱15.00", cash;
      tick both, save. **Natitirang Deposito: 9 · ₱45.00**. The empty-bottle
      stock went up by 3.
- [ ] ⋮ → **Itama ang bilang**: removing more than are left is refused;
      a reason is required.
- [ ] Tap the row: the history of the group. **Bawiin ang pagsauli** on the
      refund works while the empties are untouched; after exchanging or
      adjusting those empties it is refused.

## 5. Suriin ang mga Benta (Review Sales)

- [ ] **Mga Benta → Suriin ang mga Benta**: today's sales, undone sales,
      returns and net sales; cash and GCash; opening refunds; bottle
      deposits collected, refunded, cancelled, and **still owed** (from
      sales and from opening, separately).
- [ ] The cash line says it is the net cash movement, **not** a count of
      the drawer. Check it against your own count anyway and note any
      difference (opening cash and expenses are not in the app yet).
- [ ] Pick an earlier date: its numbers match that day's history.
- [ ] The last card says **no problems found**. If it ever shows records to
      check, make a backup and tell the agent; do not delete anything.

## 6. Product codes

- [ ] Add a product without typing any code: there is no SKU field. In
      owner mode, its details show **Code ng Paninda** like `TK-000012`.
      Simple mode does not show it.
- [ ] Edit the product: the code does not change. Search `TK-000012`
      in Paninda: it is found.
- [ ] Register an unknown barcode from the scanner and from Magbenta: each
      gets the next code. Existing products keep their old codes.

## 7. Backup, offline and display

- [ ] Airplane mode: everything above works.
- [ ] Make a backup after the tests, restore it, and check that returns,
      opening deposits and their history are back. **Suriin ang mga Benta**
      still says no problems.
- [ ] Filipino and English; largest text size: the return drawer, opening
      deposits and review screens scroll and nothing is cut off.
- [ ] The beep (Day 3.1/4 carry-over) is still **unverified** until you
      hear it on the phone.
