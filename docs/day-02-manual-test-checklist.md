# TindaKo — Day 2 Manual Test Checklist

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
