# TindaKo — Day 3 Manual Test Checklist (Owner, on a phone)

These checks are for the owner after building and installing the app
yourself. They are **not** an agent acceptance gate. Use **synthetic test
products** first, not real store data.

Before you start:

- [ ] Install over the existing Day 2 app, with the **same app ID, signing
      and profile** (demo or real). **Never uninstall** to fix an install
      error.
- [ ] Make a backup first (**Settings → Backup → Make a backup**) and copy
      the `.zip` off the phone.

## 0. Day 3.1 — sounds and full-screen scanner (TK-SCAN-001)

Turn the phone's **media volume** up. Silent mode and Do Not Disturb can
mute media on some phones.

- [ ] **Settings → Scanner → Subukan ang Tunog ng Nakita**: one clear, short
      **high** beep. Tap it 3 times quickly: each tap beeps.
- [ ] **Subukan ang Tunog ng Hindi Kilala**: two distinct **low** beeps.
- [ ] Turn **Tunog** off: both test buttons are silent (they still vibrate
      if vibration is on).
- [ ] Turn Tunog on with the volume at 20% and then 100%: the beep gets
      louder.
- [ ] Vibration on: one pulse for success, two for not found.
- [ ] Play music in another app, then test a sound: the music dips briefly
      and keeps playing.
- [ ] **Dashboard → I-scan ang Barcode**:
  - [ ] The camera fills the whole screen, with the controls in a sheet at
        the bottom.
  - [ ] A known code gives **one high beep**, and the result sheet appears
        without cutting the beep.
  - [ ] Holding the code in view gives no more beeps.
  - [ ] **I-scan ulit**, then another known code: it beeps again.
  - [ ] Scan 5 known items one after another (I-scan ulit each time): every
        one beeps.
  - [ ] An unknown code gives two low beeps.
  - [ ] A deleted product's code gives two low beeps and the "cannot be
        sold" message.
- [ ] **I-type ang barcode** with a known code: one high beep; with an
      unknown code: two low beeps.
- [ ] **Presyo → scan** and **Paninda → new product → barcode scan button**:
  - [ ] the camera is full-screen;
  - [ ] **Gamitin ito** fills the code as before;
  - [ ] a known code beeps once.
- [ ] **Imbentaryo → Dagdag Stock sa Pag-scan**:
  - [ ] The camera is full-screen.
  - [ ] A known code gives one high beep.
  - [ ] The bottom sheet shows the quantity, **unit** (choose another size
        or piraso), cost and the stock preview.
  - [ ] With the largest font, the sheet scrolls and the keyboard does not
        hide the fields.
  - [ ] Nothing changes until **Save** and the confirmation.
  - [ ] **I-scan ang Susunod** beeps for the next item.
- [ ] Lock the phone while scanning and unlock it: the camera restarts and
      the sounds still play.
- [ ] If a success beep is still silent, note the phone model and Android
      version. In a debug run, look for a `scan feedback: found sound
      failed …` line in the log.

**Supply / add-on guard:**

- [ ] Link a supply item to a service (for example, plates for "Paluto").
      Then try to add the same plate product as an add-on of that service.
      It is refused with an explanation.
- [ ] Add a plate as an add-on of another service, then try linking the
      plate stock as that service's supply. It is refused.

## 1. Upgrade from v4

- [ ] The app opens with no error after the update.
- [ ] Products, sizes, prices, photos, categories, favorites, units, fee
      settings and scanner settings are all still there.
- [ ] Home shows **Imbentaryo** (it replaced "Dagdag Stock") and the big
      **I-scan ang Barcode** button still works as before.
- [ ] Imbentaryo is empty: no stock was invented for existing products.

## 2. Set up stock and opening counts

- [ ] **+** → Paninda → search a product → choose its sizes → Save. The item
      shows **Hindi pa nabibilang**.
- [ ] ⋮ → **Panimulang Stock** → enter a count and total cost → the preview
      shows the new stock → confirm. The status becomes **May stock**.
- [ ] A **0** opening shows **Ubos na**, not "Hindi pa nabibilang".
- [ ] A second opening for the same item is not offered.

## 3. Stock in by scan (airplane mode on)

- [ ] **Dagdag Stock sa Pag-scan** opens the camera.
- [ ] Known barcode: **one beep** (and a vibration if it is on). The name
      and current stock show; **nothing changes until you tap Save and
      confirm**.
- [ ] Holding the code in view does not beep again.
- [ ] After saving: **I-scan ang Susunod** scans the next item; **Tapos na**
      returns to Imbentaryo.
- [ ] Unknown barcode: **two beeps** → register it → set up the stock → tick
      **"Walang laman ang istante bago nito"** → save.
- [ ] Unknown barcode → link to an existing size works too.
- [ ] A deleted product's barcode is refused; a service or plastic-bag
      charge says it is not counted.
- [ ] Deny the camera permission once: **I-type ang barcode** works.
- [ ] Sound and volume follow **Settings → Scanner**, with the phone's media
      volume up.

## 4. Multi-line stock in

- [ ] **Dagdag Stock** → add 3 items (by search and by scan) → enter
      quantities and costs → the total is correct → save once.
- [ ] Closing with lines asks **"Itapon ang listahang ito?"**; **Ituloy**
      keeps the lines.
- [ ] One line with **"Hindi ko alam ang halaga"** marks the value as
      incomplete (kulang).

## 5. Bulk oil and repack

- [ ] Product "Mantika" with base unit mL and sizes 250 mL and 500 mL →
      one **shared** stock.
- [ ] Receive 5 L (5,000 mL) for ₱350. The card shows 250 mL: 20 ·
      500 mL: 10, not 30.
- [ ] Supply "Bote 250 mL" with 20 pieces at ₱2 each.
- [ ] A repacked stock item for the bottled 250 mL → **Paghahati at
      Pagbabalot**: 5,000 mL → 20 packs + 20 bottles → value ₱390 (₱19.50
      each).
- [ ] Unbalanced amounts are refused; entering the waste makes it balance.

## 6. Bottles, supplies, adjustments

- [ ] Empty bottles item "Bote 8oz", linked to a softdrink → **Palit-bote**:
      receive 24 full drinks, give back 24 empties → both change in one
      save.
- [ ] Giving back more empties than you have is refused.
- [ ] Supply "Bond paper" linked to "Print 1 page" (1 each) → the link shows
      under ⋮ → Mga kaugnay.
- [ ] **Pagwawasto ng Stock** → **Sira** and **Lampas sa Petsa** remove
      stock; "Iba pa" requires a note; more than on hand is refused.
- [ ] **Bilang ng Stock** with a different count posts only the difference.

## 7. History, low stock, value

- [ ] **Galaw ng Stock** lists the movements newest first; type chips
      filter; **Ipakita pa** loads more.
- [ ] **Bawiin** (undo) works on the latest entry and is refused once later
      movements exist.
- [ ] A low-stock level of 10 with 5 on hand → **Mababang Stock**; Home
      shows "1 mababa o ubos".
- [ ] Owner mode: **Halaga ng Imbentaryo** shows the totals by kind and
      "Kulang" when some cost is unknown. Simple mode hides it.

## 8. Senior use

- [ ] The phone's largest font size: every inventory screen and drawer still
      scrolls and nothing is cut off.
- [ ] Buttons are easy to tap; statuses are readable without color.
- [ ] English language: all labels are in English.

## 9. Backup, restore and reopen

- [ ] Close and reopen the app: the quantities and values are the same.
- [ ] Make a backup, change stock, restore the backup → the stock is back to
      the backup's values.
- [ ] Copy the backup off the phone. Treat it as private: it is not
      encrypted.

## 10. Manifest (open from Day 2)

- [ ] Check the merged release manifest for INTERNET /
      ACCESS_NETWORK_STATE. This is still owner verification.

Record any problem with the steps, what you expected and what happened.
Keep manual sales records until selling (Day 4) exists.
