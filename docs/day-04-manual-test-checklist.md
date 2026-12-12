# TindaKo — Day 4 Manual Test Checklist (Owner, on a phone)

These checks are for the owner after building and installing the app
yourself. They are **not** an agent acceptance gate, and the agent ran none
of them. Use **synthetic test products** first, not real store data.

Before you start:

- [ ] **Make a backup first** (**Settings → Backup → Make a backup**) and
      copy the `.zip` off the phone. Day 4 upgrades the database to
      **schema v6**.
- [ ] Install over the existing Day 3.1 app, with the **same app ID,
      signing and profile**. **Never uninstall** to fix an install error.
- [ ] After the update, open **Imbentaryo** and **Paninda**: every product,
      stock amount and history entry from before is still there.

Test setup (in the demo profile, or with test products in the real store):

- Item **A**: a simple item, e.g. a candy, not tracked, with a barcode.
- Item **B**: a tracked item with a counted stock pool (e.g. 5 pieces) and a
  barcode.
- Item **C**: a softdrink with a **₱5 bottle deposit**, a counted stock
  pool, and an **empty-bottle pool** linked to it in Imbentaryo (Palit-bote).
- A service with an add-on (e.g. Pancit Canton + paluto + plato), a printing
  service per page with paper as a supply, and a charging service per hour.

## 1. Sounds (carried over from Day 3.1, still unverified)

- [ ] **Settings → Scanner → Subukan ang Tunog ng Nakita**: one clear high
      beep. **Hindi Kilala**: two low beeps.
- [ ] If the success beep is still silent on your phone, note the debug line
      `scan feedback: found sound failed …` (Day 3.1 known issue).

## 2. Continuous scanning (Magbenta → I-scan ang paninda)

- [ ] The camera fills the screen. The sheet shows the cart total while
      scanning.
- [ ] Scan **A** once: **one high beep**, "Added: A", × 1.
- [ ] Keep **A** under the camera for 5 seconds: **no more beeps**, still × 1.
- [ ] Move **A** away (the camera sees nothing), then scan it again: beep,
      × 2. If your phone does not report "nothing in view", the same code
      waits instead. Use **+1 pa** or **I-scan ulit**.
- [ ] Scan **A**, then **B** quickly: both are added, each with one beep.
- [ ] **+1 pa** adds one more of the item on screen, with one beep.
- [ ] Scan **B** more times than it has stock: once stock runs out, **two
      low beeps**, "Not enough stock", and nothing more is added.
- [ ] Scan **C**: **no beep yet**; the sheet asks for choices. Set the
      quantity to 2 and empty bottles to 1, then tap **Idagdag sa cart**:
      one beep. The line shows ₱35.00.
- [ ] Scan an **unknown** code: two low beeps; **I-rehistro**, **I-link** and
      **Hanapin na lang** are shown. Register it, then tap **Idagdag sa
      cart**: it is added only then.
- [ ] Scan the code of a **deleted** product: two low beeps, "cannot be
      sold".
- [ ] Torch on/off, the camera-permission denied screen, and manual code
      entry all still work.
- [ ] Switch to another app and back: the camera restarts and the cart is
      unchanged.
- [ ] The **dashboard Scan Barcode** button still only looks up prices and
      never adds to the cart.

## 3. Cart

- [ ] Search by name, SKU and barcode; each result shows its price and
      stock left ("5 left", "Ubos na", "Wala pang stock").
- [ ] Favorites appear as chips on the POS. Tapping one adds it.
- [ ] **+ / −** change the quantity. Use **⋮ → Baguhin** to change add-ons
      or empty bottles, and **⋮ → Alisin** to remove a line.
- [ ] Close the app completely (swipe it away) with items in the cart, then
      reopen **Magbenta**: the cart is still there.
- [ ] In **Paninda**, change the price of an item that is in the cart, then
      go back to the POS: the line shows "Nagbago ang presyo", and
      **Bayaran** is disabled until you tap **Gamitin ang bagong presyo**.
- [ ] **Burahin ang cart** asks first. Afterwards nothing is sold and stock
      is unchanged.
- [ ] A tracked product **without** stock set up cannot be added. The message
      says to set up stock in Imbentaryo.

## 4. Payment

- [ ] Cart ₱35: **Bayaran → Cash**, enter ₱20: "Kulang pa ng ₱15.00", and
      the sale cannot be completed.
- [ ] Tap **₱100**: **Sukli ₱65.00**. **Tapusin ang benta**: Receipt 000001,
      "Ibigay ang sukli: ₱65.00", and the "not an official receipt" note.
- [ ] **Tingnan ang detalye** shows the store name, items, deposit, cash
      received and change.
- [ ] **GCash**: completing without ticking the confirmation is refused.
      Tick "Tiningnan ko sa GCash app…", optionally enter a reference, then
      complete. No change is shown. The app makes **no** connection to GCash.
- [ ] Tap **Tapusin ang benta** twice quickly: only **one** sale appears in
      Mga Benta, and stock goes down only once.
- [ ] A ₱0.00 item needs the "libreng benta" tick.

## 5. Services, bulk and repack

- [ ] Pancit Canton + paluto + plato = **₱22.00**. The plate stock goes down
      by 1, not 2.
- [ ] Printing 3 pages × ₱5 = **₱15.00**, and paper goes down by 3.
- [ ] Charging ₱10/hour for 30 minutes = **₱5.00**.
- [ ] Shared oil: 2 × 250 mL + 1 × 500 mL takes **1,000 mL** from the pool.
- [ ] Repacked oil: the bote is sold from the repacked stock, and the bulk
      container does not change.

## 6. Deposits, refunds and reversal (Mga Benta)

- [ ] The daily card shows net sales, Cash (neto), GCash (neto) and
      "Hawak na deposito".
- [ ] On a sale with bottles: **⋮ → Isauli ang deposito**. It shows how many
      bottles can still be refunded at the original rate. Refund 1: both
      ticks are needed. The deposit held goes down by ₱5, the empty-bottle
      stock goes up by 1, and net sales do not change.
- [ ] Refunding more bottles than remain is refused.
- [ ] **⋮ → Bawiin ang benta** on a sale with a refund: refused ("Bawiin
      muna ang mga pagsauli"). In the detail, **Bawiin ang pagsauli**, then
      reverse the sale: stock, money and deposit go back.
- [ ] Sell item B, sell B again, then try to reverse the **first** sale:
      refused (stock moved since). Nothing changes.
- [ ] In **Imbentaryo → History**, a Benta document cannot be undone there.
- [ ] Make a sale just before midnight and reverse it after midnight: the
      reversal counts on the new day, and the old day keeps its sale.

## 7. Offline, backup and display

- [ ] **Airplane mode on**: every flow above still works.
- [ ] Make a backup with sales, refunds and reversals. Restore it, and check
      that sales, receipt numbers, deposits held and the open cart are back.
- [ ] Restore an **older (Day 3.1) backup**: it opens, and Mga Benta is
      empty.
- [ ] Phone text size at maximum, in Filipino and English: no cut-off
      buttons on the POS, checkout or history. TalkBack reads the total,
      Bayaran and Sukli.
- [ ] Simple mode: no cost is shown anywhere in Mga Benta. Owner mode: the
      sale detail shows "Alam na puhunan".

## 8. Upgrade of a real v5 store

- [ ] After the update, every product, stock pool, balance and inventory
      history entry is unchanged.
- [ ] (Optional; needs a desktop SQLite viewer on a copy of the backup)
      The `sync_outbox` rows from before the update are unchanged and keep
      `payload_version` 4.
