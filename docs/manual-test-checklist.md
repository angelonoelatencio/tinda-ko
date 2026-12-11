# TindaKo — Day 1 Manual Test Checklist

Use the **debug APK** (demo database). Record the date, device, Android version
and result (Pass / Fail / Blocked) for each step. Do not mark a step Pass
unless you actually performed it.

| # | Step | Expected | Result | Notes |
|---|---|---|---|---|
| 1 | Install `app-debug.apk` (`adb install -r …`) and launch | Home screen: "TindaKo", "Magandang araw!", offline status, DEMO MODE banner, six tiles | | |
| 2 | Turn on airplane mode and turn off Wi-Fi | App keeps working; no login or server prompt | | |
| 3 | Tap **Presyo**, search `Mantika` | Cooking Oil: 100 mL ₱10.00, 250 mL ₱23.00, 500 mL ₱45.00 | | |
| 4 | Tap the clear (✕) button | Full catalog (Cooking Oil, Egg, Pancit Canton, Rice) | | |
| 5 | Search `Bigas` | Rice 1 kg ₱55.00 | | |
| 6 | Search `OIL-001`, then `DEMO-NOODLE-001` | Cooking Oil; then Pancit Canton ₱15.00 | | |
| 7 | Search `sardinas` | "Walang nahanap para sa "sardinas"…" | | |
| 8 | On a product, tap ⋮ → **Tingnan ang detalye** | Drawer with SKU, unit, prices, "Walang barcode", and "stock not available" | | |
| 9 | Settings → **English** | Labels switch to English immediately | | |
| 10 | Settings → Text size **Extra large** | Text grows; nothing is cut off; screens scroll | | |
| 11 | Android Settings → largest font size, then revisit Home, Prices, Settings | No clipped text or buttons | | |
| 12 | Force stop the app (Android Settings → Apps → TindaKo → Force stop), relaunch | Language and text size kept; catalog still there | | |
| 13 | Tap **Magbenta**, **Palista**, **Paninda**, **Dagdag Stock**, **Mga Benta** | Each says "Hindi pa available" with a big **Bumalik** button; no numbers shown | | |
| 14 | Use the Android back button/gesture from each screen | Returns to the previous screen | | |
| 15 | Turn on TalkBack and swipe through Home and Prices | Every tile and button is announced; prices read as "250 mL, ₱23.00" | | |
| 16 | Usability: ask the attendant to find the price of Mantika without help | Target: found within 10 s of opening Presyo. Record the time, mistakes and feedback. This is a target, not a claimed result. | | |

## Notes for testers

- The debug APK always uses the **demo** database (`tindako_demo.sqlite`).
  Its sample prices are illustrative only.
- Uninstalling the app **deletes all local data**. There is no backup yet.
  Do not uninstall to fix a signature mismatch without approval.
- Turn off "install unknown apps" for the file manager after sideloading.
