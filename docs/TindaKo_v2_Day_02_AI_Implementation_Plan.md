# TindaKo v2 — Day 2 AI Implementation Plan

**Scope:** Offline product management and pricing | **Platform:** Android | **Target:** Testable APK

## 1. Mission and agent instructions

Act as a senior Flutter engineer. Inspect the existing repository, README, docs/architecture.md, docs/day-01-summary.md and Day 1 plan before editing. Treat actual source as authoritative when it differs from this plan. Extend existing repositories, providers, routes and widgets rather than recreating the project. Maintain a checklist; implement in small verified increments. Report discrepancies, blockers, changed files and actual test results. Never claim a test passed unless executed. Do not commit, push, delete existing work, change SDK versions, or disable Windows security without approval. Do not introduce .NET, PostgreSQL, Docker, Firebase, HTTP APIs, cloud storage or network-dependent functionality. Day 3 inventory and Day 4 POS are out of scope.

## 2. Day 1 baseline (reported, not independently audited)

Source: uploaded TindaKo Day 1 Summary, dated 2026-12-11.

- Flutter 3.50.1 / Dart 3.14.0; JDK 17; Gradle 9.5.0 / AGP 9.3.1 / Kotlin 2.4.20; Android emulator emulator-5554. Keep working toolchain unless a demonstrated incompatibility requires approval.
- Riverpod 3.5.0, Drift 2.36.0, drift_flutter 0.3.1, go_router 18.2.0, uuid 4.7.0, intl 0.20.3, material_ui 1.13.0. Inspect lockfile before adding compatible packages.
- Existing Material localization workaround in app.dart: AppLocalizations.delegate plus material_ui GlobalMaterialLocalizations.delegates. Preserve it and test Filipino.
- Schema v1; onUpgrade currently throws. Composite product/store foreign key; partial unique barcode index; normalized uppercase SKU; UUID store/device identity; atomic outbox; soft deletion. Inspect exact columns and constraints before designing migrations.
- Debug uses tindako_demo.sqlite; release uses tindako.sqlite, never seeded. Demo writes no outbox. Real writes cannot bypass outbox. Existing owner/simple mode is display-only, not authentication.
- 50 automated tests passed; integration test passed on second attempt after VM-service failure; debug APK built and emulator airplane-mode test passed. Physical phone, TalkBack and attendant usability pending. No commit reported.
- Existing code under mobile/lib/core/{database,identity,money,sync,routing,theme,widgets}, features/products/{domain,data,presentation}, features/settings and l10n. Price list uses search, three-dot actions and detail end drawer.
- Known limitations: ASCII-only case folding, no backup/export/sync, no active variant means no price result, small menu target, debug APK ~249.5 MB. Temporary v1 backend archive is outside repository; do not touch it.

## 3. Scope and schedule

| Workstream | Estimate |
|---|---:|
| Baseline verification and migration design | 45 min |
| Schema v2, repositories and outbox | 105 min |
| Categories and product/variant CRUD | 120 min |
| Local product photos | 45 min |
| Pricing calculators and bulk/tingi configuration | 75 min |
| Localization and accessibility | 45 min |
| Tests, device checks, APK and documentation | 105 min |
| Total | 9 hours |

Estimates only; split into another session rather than skip integrity tests. Deliver text barcode entry first; camera barcode scanning is optional stretch scope after core tests pass. No stock deductions, repacking transactions, sales, customer credit, expenses, real sync or PIN security today.

## 4. Preflight (stop on unexplained failures)

From repository root inspect `git status --short`, `git diff --stat`, existing docs and mobile/pubspec.lock. Preserve uncommitted Day 1 changes. From mobile run:

```powershell
flutter --version
flutter doctor -v
flutter devices
flutter pub get
flutter analyze
flutter test --timeout 90s
```

Record baseline results. Inspect schema, database profile selection, repository interfaces, outbox payloads, generated Drift files and test helpers. Verify no real database is used in tests. Save a schema v1 fixture using synthetic data before changing tables. Do not copy private store data into Git.

## 5. Data model and migration

The following is a proposed logical extension, not a claim about existing column names. Map to actual v1 schema; reuse fields already present. Use UUID text IDs, UTC timestamps, store scope, version and soft-delete metadata for syncable records. Keep foreign keys enabled and store-consistent composite relationships.

| Entity | Day 2 requirements |
|---|---|
| Store/preferences | Existing identity plus store display name; persist setup completion and locale |
| Category | ID, store ID, name, normalized name, version, timestamps, deletion marker |
| Product | Existing fields plus optional category, aliases, optional local photo reference, active/deleted state |
| Product variant | Existing SKU/barcode/price plus label, base unit, positive integer base quantity, optional cost basis and packaging cost, version/deletion metadata |
| Photo metadata | Stable UUID, store/product relationship, relative path, MIME type, size, optional checksum, lifecycle status |
| Outbox | Reuse existing operation ID, entity ID/type, operation, payload, status and retry metadata; extend only if necessary |

Use integer centavos for money; nullable cost means unknown, not zero. Use integer base quantities (piece, gram, mL); convert kg/L exactly to base units and reject unsupported precision. Product names need not be unique; category names unique per store after normalization among active records. Preserve existing SKU and barcode uniqueness policy; do not silently reuse identifiers from deleted records. Barcode is optional text, preserves leading zeroes, blanks normalize to null. Validate cross-store links and nonnegative money in both domain and database where feasible. Avoid floating-point arithmetic for persisted prices.

### Migration v1 → v2

1. Export/retain a v1 schema snapshot and create a fixture containing products, variants, preferences, identities, pending outbox rows and soft-deleted records.
2. Increment schemaVersion to 2. Replace throwing onUpgrade with explicit supported v1-to-v2 steps using Drift migration APIs. Add nullable/defaulted columns or rebuild tables transactionally where SQLite constraints require it. Preserve indexes, FK relationships and existing IDs. Do not seed real data during migration.
3. Backfill only deterministic values; unknown purchase cost stays null. Map existing unit metadata without guessing; flag ambiguous legacy records for owner review. Do not fabricate stock.
4. Verify foreign_key_check, row counts, existing prices, outbox payloads, store/device IDs, preferences and schema version. Migration must not emit business outbox events for unchanged records.
5. Test fresh v2 creation, actual v1 fixture upgrade, reopening v2, and migration failure handling. No destructive fallback or automatic database reset. Fail clearly on unsupported schema/downgrade; preserve original data. Use Drift schema export/migration tooling compatible with installed version. Generate code; never hand-edit generated files.

## 6. Real store setup and demo isolation

Keep existing debug/demo and release/real separation. On first real launch prompt for store name (trimmed, nonempty, reasonable max length); persist it with existing store/device UUIDs in one transaction. Allow rename later through settings; record syncable store mutation in outbox. No internet/login requirement. Do not create a new store on each launch. Real catalog starts empty; no sample prices or fake sales. Demo catalog remains separate and clearly labeled. Provide a test-only way to exercise real profile via dependency injection and a disposable database; never expose a hidden production reset. For physical testing of real CRUD, build a locally signed release test APK if signing is available, otherwise use a clearly labeled isolated test profile with synthetic data and real-write outbox semantics. Document exact build/profile behavior. Do not use actual business records until backup/restore is verified (Day 9).

## 7. Product and category CRUD

Extend the existing product repository with list/get/create/update/softDelete and category equivalents. Support product with one or multiple variants. Require at least one valid active variant when creating a sellable product. Permit draft only if explicitly modeled; otherwise reject last-variant deletion unless deleting product. Product edit must preserve IDs and increment version only for changed entities. Add/remove variants without recreating unaffected rows. Validate duplicate SKU/barcode, invalid category, blank name, negative prices, invalid quantities and stale versions; present localized friendly errors. Keep prices available for zero-cost or unknown-cost items; profit unknown when cost missing.

Category deletion: reject while active products reference it; offer reassignment or uncategorized before deletion. Product deletion: confirmation with name; soft-delete product and active variants atomically, preserving history and tombstones. Do not physically purge records or pending operations. No inventory adjustments today. Avoid double-submit using disabled save state and transactional repository guards. Cancel/back with unsaved edits prompts confirmation.

### UI flows

- Paninda/Products opens searchable product list with prominent Add button, category filter, thumbnail, product name and variant price summary. Preserve existing price lookup as a separate read-only quick path.
- Follow existing CRUD-screen convention: list landing, create/edit/detail in dedicated drawer components; on narrow screens use full-width accessible drawer or equivalent full-screen form. Keep three-dot menu for actions but also allow card tap for details. Put Edit/Delete behind explicit labeled actions.
- Category management from product screen/settings; allow add, rename and safe delete. Provide uncategorized option.
- Product form: name, aliases, category, optional photo; variant rows with label, SKU, optional barcode, unit, quantity, purchase cost, packaging cost and selling price. Reuse existing SKU rules; if generated SKU is offered, guarantee uniqueness and show it.
- Price search: name, alias, SKU, barcode, case/whitespace; preserve literal wildcard escaping and exclude deleted entities. Improve Unicode normalization if feasible using consistent stored search keys and migration tests; otherwise document remaining limitation.
- No fake stock, sales or profit reports. Other unfinished modules remain marked coming soon.

## 8. Product photos (local only)

Use a compatible image_picker package or existing equivalent; inspect dependency constraints and Android requirements first. Support gallery and camera if available, with cancellation and permission-denial handling. No broad storage permission or INTERNET permission in main manifest. Copy selected image into app-private persistent storage, never depend on temporary picker path. Use stable UUID filename, relative path, supported image format and reasonable compression (proposed max 1200px long edge, target under 1 MB where practical); validate decode and size, show placeholder for missing/corrupt files. Handle Android picker lost-data recovery if supported. No base64 image in outbox; include stable photo ID and metadata for future upload.

Filesystem and SQLite are not one atomic transaction: stage and finalize new file before DB commit; on DB failure remove unreferenced new file; retain previous photo until commit succeeds. Do not delete files still referenced by pending sync operations; document orphan cleanup policy and future attachment retention. Test replacing/removing photos, cancelled selection, missing files, and DB failure. Do not add cloud SDKs.

## 9. Pricing and tingi calculator

Provide two modes: per-piece cost and bulk purchase allocation. Use exact integer/rational arithmetic (BigInt where needed) and explicit rounding. Inputs: bulk cost C in centavos, purchased base quantity Q > 0, portion q > 0 (q <= Q for one portion), packaging P >= 0 centavos, target markup or margin in basis points. Reject incompatible units, zero denominator, negative values, overflow and margin >= 100%. Markup and margin are different; display labels and explanations.

- Exact portion cost = C × q / Q + P.
- Display estimated portion cost rounded half-up to centavo; retain rational cost for suggestion calculation to avoid double rounding.
- Markup suggestion = ceil(exact cost × (10000 + markupBps) / 10000).
- Margin suggestion = ceil(exact cost × 10000 / (10000 − marginBps)).
- Actual estimated gross profit = selling price − exact cost; display rounded half-up (ties away from zero for negatives).
- Actual margin = profit / selling price × 100; undefined when selling price is zero. Actual markup undefined when cost is zero. Unknown cost produces unavailable profit/margin, not zero.
- Optional rounding up to whole peso or ₱5 increment, clearly labeled; default nearest upward centavo. Never overwrite selling price without explicit Apply action. Warn if price below cost, allow deliberate confirmation.

Example: 5 L oil costs ₱350; 250 mL portion + ₱2 bottle = ₱19.00 cost; 20% markup gives ₱22.80; whole-peso rounding gives ₱23.00; profit ₱4.00, margin 17.39%. A 20% target margin instead gives ₱23.75. Test fractional cost (₱1 / 3 pieces), zero cost, zero selling price, high margin, overflow, and rounding boundaries.

Store variant base quantity, unit, explicit selling price, cost inputs or cost snapshot as needed to reproduce calculation. Bulk and tingi variants share a logical product; this is pricing metadata only. Day 3 will decide stock pools, on-demand dispensing and prepacked inventory movements. Do not deduct stock or treat variant quantities as independent stock today. Explain that packaging is per portion and estimated costs exclude wastage unless explicitly included.

## 10. Transactional outbox and future sync

Use existing outbox writer and repository transaction pattern. For real store, every syncable create/update/delete writes corresponding immutable operation in same SQLite transaction; unique operation UUID, store/device ID, entity ID/type, version, UTC timestamp, operation kind and versioned payload. Preserve existing pending records. Category/product/variant/photo metadata operations ordered by dependency; delete tombstones include identity/version. Store setup/rename syncable; local text-size and locale preferences remain local unless existing contract says otherwise. No-op edits emit nothing. Demo writes emit no outbox. Never mark records synced or run network jobs. If any outbox insert fails, rollback all related DB writes. Test duplicate constraint failure, stale version, multi-variant atomic save and cascading soft delete. Document future server contract assumptions rather than implementing API.

## 11. Senior-friendly design and localization

Default Filipino, English switch persists. Add every user-facing string to app_fil.arb and app_en.arb; regenerate localization. Preserve existing Material delegate workaround. Use large labeled buttons (prefer 56dp or larger), clear typography, high contrast, meaningful semantics, keyboard types for money/quantity, visible validation and confirmations. Do not rely on color or icons alone. Support 320dp and 200% system text plus in-app scaling; use scrollable forms and safe keyboard insets. Make product card tappable. Show peso formatting and familiar terms: Paninda, Kategorya, Dagdag Paninda, Presyo ng Puhunan, Presyo ng Benta, Tubo, Tingi, Maramihan, I-save, Kanselahin. Keep cost/markup controls in Owner display mode; clearly state this is not security until Day 8. No remote authentication.

## 12. Automated tests and verification

Add tests using existing helpers and isolated DB files. Keep all Day 1 tests passing; update expectations only for intentional changes, not to hide regressions.

| Test area | Required cases |
|---|---|
| Migration | v1 fixture → v2, fresh install, reopen, preservation of pending outbox/preferences/IDs/prices, FK checks, unsupported version and failure |
| CRUD | create/edit/delete, category reassignment, multiple variants, last variant guard, stale version, no-op, duplicate SKU/barcode, null barcode, store isolation |
| Pricing | example above, markup vs margin, exact rational rounding, invalid inputs, zero/unknown cost, zero price, overflow |
| Outbox | real writes, demo exclusion, rollback on injected failure, ordered dependencies, tombstones, unchanged rows |
| Photos | copy/replace/remove, picker cancel, invalid image, missing file, DB failure cleanup |
| UI | list/add/edit/delete, confirmation, search/filter, calculator apply, localization, persistence, empty/error states, 320dp/200% text, semantics/tap target/contrast |
| Integration | first-run real test profile, create category/product with oil variants, calculate price, edit, restart, search, delete, airplane mode |

Run from mobile (adapt flags to installed tooling):

```powershell
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
dart format lib test integration_test
flutter analyze
flutter test --timeout 90s
flutter devices
flutter test integration_test -d emulator-5554
flutter build apk --debug
```

Record commands, counts, failures and fixes. If VM-service connection fails, capture logs and retry once; report both outcomes, do not hide flakiness. Use `adb` only for connected authorized devices. Test airplane mode with Wi-Fi off; restore original connectivity afterwards. Build-time package downloads are allowed; runtime must be offline.

## 13. Physical phone acceptance session

From repository root: `adb devices`, then `adb -s <device-id> install -r mobile/build/app/outputs/flutter-apk/app-debug.apk` (replace placeholder). Alternatively transfer APK and install with user permission. Do not uninstall or clear storage to resolve signature mismatch without approval; that destroys data. Test using synthetic records only.

- [ ] Install upgrade over Day 1 with same signing key; confirm catalog/preferences preserved.
- [ ] Airplane mode + Wi-Fi off; launch, create category and product without barcode.
- [ ] Add oil 250 mL and 500 mL variants; calculate ₱23 suggested whole-peso price for example.
- [ ] Add photo, edit price, search by name/alias/SKU/barcode; force-stop and reopen.
- [ ] Verify deleted product absent; no phantom stock or sales.
- [ ] Filipino/English, maximum system font, extra-large in-app text, TalkBack reading order and labeled controls.
- [ ] Ask mother to find a price within 10 seconds and add a product with minimal assistance; record actual time and feedback, not invented results.
- [ ] Test real-profile empty catalog and persistence using disposable synthetic data; no real business records.

If no phone connected, mark blocked and give manual instructions. Emulator evidence is not physical-device evidence.

## 14. APK generation and handoff

Required debug APK: `mobile/build/app/outputs/flutter-apk/app-debug.apk`. Verify file exists, size and SHA256 using PowerShell `Get-Item` and `Get-FileHash -Algorithm SHA256`. Record package ID, version, signing/profile and tested device. Optional smaller APK: `flutter build apk --release --split-per-abi` only if suitable signing and real-profile test isolation are configured; inspect outputs and choose device ABI. Do not distribute debug/demo as production or claim release signing is complete. Do not commit APKs, keystores, local databases, photos or secrets. No Google Play upload.

## 15. Definition of done

- [ ] Existing project extended without backend/cloud dependencies or destructive reset.
- [ ] v1→v2 migration tested and preserves data; fresh v2 works.
- [ ] Real first-run store setup; demo isolation intact.
- [ ] Product/category CRUD, optional barcode, variants, local photos and pricing calculator work offline.
- [ ] Bulk/tingi metadata correct; no inventory mutation implemented.
- [ ] Real writes atomic with outbox; demo writes excluded; soft-delete tombstones retained.
- [ ] Filipino/English, accessible controls, no overflow in tested layouts.
- [ ] Analyzer and automated tests pass; integration result documented.
- [ ] APK verified; physical and TalkBack results recorded or explicitly blocked.
- [ ] README, architecture, manual checklist and docs/day-02-summary.md updated.

Day 2 is implementation-complete only when core criteria pass; physical acceptance remains pending if device unavailable. Not production-ready until backup/restore and later business features are tested.

## 16. Required implementation summary

Create docs/day-02-summary.md with plan reference, date, status, acceptance matrix, environment/package changes, files changed, schema diff and migration evidence, CRUD/pricing decisions, outbox behavior, test commands and results, APK path/size/hash, emulator and physical results, known issues, unresolved decisions, git status and proposed commit (not executed), and Day 3 recommendations. Include screenshots only if actually captured and free of private data. Suggested commit: `feat: add offline product management and pricing`.

## 17. Master prompt for coding agent

Read this entire plan and the Day 1 summary. Inspect the actual repository and preserve all working Day 1 behavior. Implement Day 2 sequentially, prioritizing offline CRUD, safe schema migration, pricing accuracy, local photos and transactional outbox. Use existing architecture and compatible packages. Run tests after each workstream, fix regressions, verify airplane-mode behavior, generate APK and write the Day 2 summary. Do not introduce backend/cloud services, stock movements, POS or credit features. Do not commit or push without approval. Stop and report any blocker requiring user decisions. Do not proceed to Day 3 until reviewed.
