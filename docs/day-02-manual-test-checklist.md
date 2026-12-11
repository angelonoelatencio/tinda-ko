# TindaKo — Day 2 Manual Test Checklist (Revision 3)

Sections 0–8 cover the Revision 2 features. Sections 9–16 cover the Revision 3
additions (scanner, services, add-ons, deposits, favorites, fees). Run
section 9 first on a phone that has the Revision 2 build installed.

Run on an Android emulator or phone with a **debug build** (demo database)
unless a step says otherwise. Use synthetic data only. Do **not** uninstall
the app or clear its storage during these checks.

Mark each item ✅ / ❌ and note the phone model, Android version and app
version.

## 0. Update over Day 1 (do this first, on a phone that has Day 1 data)

- [ ] Before updating: open Day 1, note 3 product names and prices.
- [ ] Install the Day 2 build **over** Day 1 (`adb install -r`, no uninstall).
- [ ] App opens; the same products and prices are there.
- [ ] Real store only (release, or debug with `--dart-define=TINDAKO_DEMO=false`):
      the "I-set up ang tindahan" screen asks for the store name once; after
      saving it never appears again (close and reopen the app to confirm).
- [ ] A Day 1 product with an old text category shows "Lumang kategorya: …"
      in its details and edit form.

## 1. First run (real store, fresh install on a test phone/emulator only)

- [ ] Setup screen appears; saving a blank name shows an error.
- [ ] Saving a name opens Home. Settings → Tindahan shows the name.
- [ ] Change the name in Settings; it updates immediately.

## 2. Products (Paninda)

- [ ] Home → **Paninda** opens the product list (no "Hindi pa available").
- [ ] Each row has a ⋮ menu with Tingnan/I-edit/Burahin.
- [ ] **Dagdag Paninda**: enter name, tap "Gumawa ng SKU", one size with
      label/amount/price → I-save. It appears in the list and in Presyo search.
- [ ] Add a product with 3 sizes (e.g. 100 mL, 250 mL, 500 mL with the
      mL/L picker). Remove one size before saving.
- [ ] The last remaining size has no remove button.
- [ ] Duplicate SKU → clear error; duplicate barcode (also against a deleted
      product) → clear error; two sizes with the same barcode → clear error.
- [ ] Type something, press Kanselahin or Back → "Itapon ang mga binago?";
      "Ituloy ang pag-edit" keeps your text.
- [ ] Tap I-save twice quickly → only one product is created.
- [ ] Edit a price; open the product again → new price shown.
- [ ] Open a product, change nothing, I-save → no error, nothing changes.
- [ ] Burahin → confirmation; Kanselahin keeps it; confirming removes it from
      the list and from Presyo search.
- [ ] Search by name, alias, SKU and barcode; search "nino" finds "Niño".
- [ ] Category chips: Lahat / Walang kategorya / each category filter the list.

## 3. Categories (Mga Kategorya)

- [ ] Product list → category icon opens Mga Kategorya.
- [ ] Add, rename; a duplicate name (any capitalization) is refused.
- [ ] Delete an unused category → simple confirmation.
- [ ] Delete a used category → must choose where its products go; afterwards
      the products show the chosen category (or Walang kategorya). No product
      is deleted.
- [ ] Add a category from inside the product form ("Dagdag Kategorya").

## 4. Photos

- [ ] Take photo with the camera: Android asks for camera permission only.
      Deny it → readable message, the form keeps working.
- [ ] Choose from gallery (system photo picker; no storage permission prompt).
- [ ] Photo shows in the form preview, list row and details after saving.
- [ ] Replace the photo; remove the photo.
- [ ] Cancel the picker → nothing changes.
- [ ] Rotate the phone / switch apps while the camera is open → the photo is
      recovered or the form is intact.

## 5. Pricing calculator (Owner view: Settings → Mode → Owner)

- [ ] Simple view: no cost fields, no calculator.
- [ ] Owner view, Cooking Oil 250 mL: details show cost ₱19.50.
- [ ] Calculator, Maramihan: ₱350 for 5 L, ₱2 packaging, 20% markup →
      **₱23.40**; 20% margin → **₱24.38**; whole-peso rounding → **₱24.00**
      (markup) / **₱25.00** (margin).
- [ ] With ₱1.50 packaging (cost ₱19.00): 20% markup → ₱22.80, 20% margin →
      ₱23.75; at ₱23.00 profit ₱4.00, margin 17.39%.
- [ ] Closing the calculator without "Gamitin ang presyong ito" changes nothing.
- [ ] "Gamitin…" fills the price; it is saved only after I-save.
- [ ] Price below cost: red text warning; I-save asks "Ibenta nang lugi?".
- [ ] Margin 100% or more → message, no price.

## 6. Backup and restore

- [ ] Settings → Backup shows "Wala pang backup."
- [ ] Gumawa ng backup → system "save" screen → choose Downloads/Drive folder
      → message "Na-save ang backup: …"; "Huling backup" shows the time.
- [ ] Cancel the save screen → "Hindi na-save ang backup."
- [ ] Copy the `.zip` to a computer. Open it: `manifest.json`,
      `database.sqlite`, `photos/`.
- [ ] Add a product **after** the backup. Restore the backup → confirmation
      shows store, date, product count and the replacement warning.
      Kanselahin → nothing changes.
- [ ] Confirm → "Naibalik na ang backup."; the product added after the backup
      is gone; photos from the backup show.
- [ ] Pick a non-backup file (e.g. a photo) → "Hindi ito TindaKo backup file…".
- [ ] Demo build: restoring a backup from the real store is refused, and the
      reverse.
- [ ] Close the app with the task switcher right after confirming a restore;
      reopen → either the restored data or the previous data, never a mix
      or a crash.

## 7. Language, text size, small screens

- [ ] Switch to English: product, category, calculator and backup screens are
      in English; switch back to Filipino.
- [ ] Phone font size at maximum + in-app "Pinakamalaki": product form,
      calculator, details and backup section scroll and nothing is cut off.
- [ ] TalkBack: form fields, ⋮ menus, photo buttons and warnings are read
      with meaningful labels.

## 8. Offline

- [ ] Airplane mode on for all the steps above: everything works.

## 9. Update over Revision 2 (schema v2 → v3)

- [ ] On a phone with the Revision 2 build, note 3 products, a category and
      the last backup time. **Make a backup first** and copy it off the phone.
- [ ] Install the Revision 3 build **over** it (no uninstall).
- [ ] The app opens. Products, prices, costs, photos and categories are unchanged.
- [ ] Each existing product shows Uri: **Paninda** in its details.
- [ ] Settings → **Mga Unit** lists the standard units (piraso, pahina, oras …).

## 10. Barcode scanning (camera; optical decoding is only tested here)

Use real product labels. Note any code that fails.

- [ ] Presyo → **I-scan ang Barcode**. Android asks for the **camera**
      permission only. **Deny** it → a readable message and
      **I-type ang barcode** still works.
- [ ] Allow the camera (phone Settings) and scan again.
- [ ] Scan labels of each type and check the code shown:
  - [ ] EAN-13: most local goods.
  - [ ] UPC-A: imported goods.
  - [ ] EAN-8: small packs.
  - [ ] UPC-E: if available.
  - [ ] Code 128: shelf or box labels, if available.
  - [ ] Codes that **start with 0** keep their leading zeros.
- [ ] Holding the camera on a label locks **once**: one vibration, and no
      repeated pop-ups. **I-scan ulit** scans the next item.
- [ ] Ilaw (torch) turns on/off in a dim corner. Scan at counter lighting
      and at night.
- [ ] Press Home while scanning, then return → the camera restarts. Lock the
      screen while scanning → no camera light stays on.
- [ ] Known code → the item's details open.
- [ ] Unknown code → "Walang ganitong barcode":
  - [ ] **Hanapin sa pangalan** clears the search.
  - [ ] **Idagdag bilang bagong paninda** opens the form with the barcode
        filled in.
- [ ] Code of a **deleted** product → "Binurang paninda", which cannot be
      sold.
- [ ] A product saved with the 12-digit UPC-A code is found when the same
      item is scanned as 13 digits with a leading 0, and the reverse.
- [ ] Product form → scan icon in a size's barcode field:
  - [ ] the code fills in; nothing saves until **I-save**;
  - [ ] scanning into a field that has a code asks "Palitan ang barcode?".
- [ ] Airplane mode on: scanning still works.

## 11. Services and charges (Mga Serbisyo / Dagdag Bayad)

- [ ] Paninda → add, Uri **Serbisyo**: "Printing", B&W, pricing per unit,
      unit pahina, ₱3.00 → the example reads "Halimbawa: 5 pahina = ₱15.00".
      Save. The **Mga Serbisyo** chip shows it; the Paninda chip does not.
- [ ] Service "Charging" priced per duration ₱10.00 per oras → Silipin ang
      presyo with 30 minutes → **₱5.00**.
- [ ] Service with a manual range (e.g. ₱20–₱100): the preview accepts a
      price inside the range only.
- [ ] Uri **Dagdag Bayad** without choosing "Uri ng dagdag bayad" → error.
      Choose **Balot/Lalagyan**: the note explains that it is not double
      counted with packaging cost.
- [ ] Services have no barcode field and no stock quantity.

## 12. Add-ons (Dagdag Bayad section in product details)

- [ ] Create service "Paluto" ₱5 and charge "Plato" ₱2 (Balot/Lalagyan).
- [ ] Pancit Canton (₱15) details → Magdagdag ng dagdag:
  - [ ] Paluto: Opsyonal, default 1;
  - [ ] Plato: Laging kasama, minimum 1.
- [ ] **Silipin ang presyo** → total **₱22.00**. Set Plato to 0 → "Kulang ang
      laging kasamang dagdag."
- [ ] Adding Pancit Canton as its own add-on is refused; adding Paluto twice
      is refused.
- [ ] Delete Paluto → the confirmation says that 1 add-on goes with it. After
      deleting, Pancit Canton no longer lists it.

## 13. Bottle deposits (Deposito sa Bote)

- [ ] Softdrink 8oz ₱15 → details → Deposito sa Bote → **Itakda ang
      deposito**: Bote, ₱5.00, 1 per item. Save.
- [ ] Silipin ang presyo:
  - [ ] Dami 2, **May Dalang Bote** 1 → Kabuuan **₱35.00**, Benta ₱30.00,
        Hawak na deposito ₱5.00.
  - [ ] Dami 2, May Dalang Bote 2 → ₱30.00.
  - [ ] More bottles returned than bought → error.
- [ ] Nothing is recorded as sold. The preview says "Silip lamang".

## 14. Favorites (Paborito)

- [ ] Home shows a large **Paborito** tile. With no favorites, it says how
      to add one.
- [ ] Star 3 items in their details. They appear in Paborito in that order.
- [ ] ⋮ → Itaas / Ibaba reorders them. The order survives closing the app.
- [ ] ⋮ → Alisin sa Paborito removes one.
- [ ] Delete a favorited product → it disappears from Paborito.

## 15. Cash In / Cash Out fees (Settings → Bayad sa Cash In / Cash Out)

- [ ] The note says TindaKo does not connect to GCash and asks for no PIN or
      OTP.
- [ ] Add "GCash", Cash In, fee added, tier from ₱1 with fixed ₱10 → preview
      for ₱500:
  - [ ] fee ₱10.00;
  - [ ] cash **+₱510.00**;
  - [ ] wallet **−₱500.00**;
  - [ ] income ₱10.00.
- [ ] Cash Out, fee deducted → cash **−₱490.00**, wallet **+₱500.00**,
      income ₱10.00.
- [ ] Cash Out, fee paid separately → net cash −₱490.00.
- [ ] Overlapping tiers (1–500 and 400+) → "Nagsasapawan ang mga antas."
- [ ] Percent tier (e.g. 2%, min ₱10, max ₱50) gives the expected fee for
      ₱100, ₱1,000 and ₱5,000.
- [ ] Is the fee rounding (up to the centavo) what the store wants? Note it.

## 16. Backup, restore and small screens with Revision 3 data

- [ ] With units, services, add-ons, deposits, favorites and fees set up:
      make a backup, change a few of them, restore → everything matches the
      backup.
- [ ] Restore a **Revision 2** backup into the Revision 3 app → it works.
      Products are Paninda, and the new lists are empty.
- [ ] Largest phone font + "Pinakamalaki":
  - [ ] the scan screen, Paborito, Mga Unit, the fee form and the price
        preview scroll, and nothing is cut off;
  - [ ] TalkBack reads the scan, torch, star and ⋮ buttons.
- [ ] After building the release APK, list its permissions:
      `aapt dump permissions <apk>`. Expect **CAMERA**. Note whether
      INTERNET or ACCESS_NETWORK_STATE appear (see summary, known issue 1).

## 17. Dashboard scanning, beeps and vibration (enhancement, schema v4)

Do this on a phone that has the Revision 3 build (`32e71f2`), installed
**over** it.

- [ ] After the update, all products, settings (language, text size, mode)
      and backups are still there. Settings → **Scanner** shows beep on,
      volume 80%, vibration on.
- [ ] Home: **I-scan ang Barcode** is the first and biggest button.
      In English it reads **Scan Barcode**.
- [ ] Tap it → the camera opens straight away. Press ✕ or Back → you are on
      Home again.
- [ ] Scan a known item:
  - [ ] **one short beep** and one vibration;
  - [ ] the name, size and **price in large text**;
  - [ ] holding the camera on the label gives no more beeps.
- [ ] **Buong detalye** opens the details. Closing them returns to the
      scanner. **Tapos na** goes back to Home.
- [ ] Scan an item that is not in the list:
  - [ ] **two lower beeps** (clearly different from one beep);
  - [ ] three choices: Irehistro bilang bagong paninda, Iugnay sa dati nang
        paninda, I-scan ulit.
- [ ] **Irehistro**: the form has the barcode filled in. Save → the scanner
      shows "Na-save ang bagong paninda." with the price, and a big **I-scan
      ang Susunod na Paninda** button. That button scans the next item.
- [ ] **Iugnay**:
  - [ ] search for an existing product and pick a size;
  - [ ] the confirmation shows the code, and the old code if any;
  - [ ] after linking, scanning the label again finds that product.
- [ ] Scan the label of a **deleted** product → two beeps, "Binurang paninda",
      no register option.
- [ ] Deny the camera permission → **I-type ang barcode** is the main button.
      A typed code gives the same beeps and result.
- [ ] Settings → Scanner:
  - [ ] **Subukan ang beep** plays one beep, then two;
  - [ ] lower the volume → quieter; volume at 0% or beep off → silent;
  - [ ] vibration off → no vibration.
- [ ] With the phone on silent or Do Not Disturb, note whether the beeps play.
      They follow the **media** volume.
- [ ] At the counter during busy hours, note whether the beeps are loud enough
      and easy to tell apart.
- [ ] Largest phone font + "Pinakamalaki": the Home scan button, the scan
      result and the Scanner settings are readable and nothing is cut off.
      TalkBack reads "I-scan ang Barcode" with its hint.
- [ ] Airplane mode: everything above works.
