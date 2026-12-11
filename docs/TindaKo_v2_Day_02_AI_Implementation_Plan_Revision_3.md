# TindaKo v2 — Day 2 AI Implementation Plan — Revision 3

**Scope:** Offline product and service catalog, pricing and checkout foundations | **Platform:** Android | **Target:** Verified source code and automated tests | **Revision:** Revision 3 (supersedes all earlier Day 2 plans)

## 1. Mission and agent instructions

Act as a senior Flutter engineer. Inspect the existing repository, README, docs/architecture.md, docs/day-01-summary.md and Day 1 plan before editing. Treat actual source as authoritative when it differs from this plan. Extend existing repositories, providers, routes and widgets rather than recreating the project. Maintain a checklist; implement in small verified increments. Report discrepancies, blockers, changed files and actual test results. Never claim a test passed unless executed. Do not commit, push, delete existing work, change SDK versions, or disable Windows security without approval. Do not introduce .NET, PostgreSQL, Docker, Firebase, HTTP APIs, cloud storage or network-dependent functionality. Day 3 inventory and Day 4 POS are out of scope. Do not run APK/app bundle packaging commands, configure signing, install on physical devices, or generate release artifacts. The owner handles builds and store testing. Emulator integration tests are conditional; their normal internal compilation is permitted, but do not run separate packaging builds. Avoid unnecessary SDK/dependency upgrades, repeated code generation and full test reruns after every trivial edit.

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
| Basic offline backup and restore | 120 min |
| Automated tests and documentation | 90 min |
| Offline camera scanning | 120 min |
| Services, units, add-ons, deposits and favorites | 180 min |
| Financial service contracts and additional regression tests | 120 min |
| Total | 17 hours 45 min |

Estimates only; split into another session rather than skip integrity tests. Deliver text barcode entry first, then mandatory offline camera scanning for registration and lookup. Barcode values remain optional per variant. Implement sections 18–23 as required Day 2 scope, not stretch goals. The estimate is a planning assumption, not a deadline; split across sessions as needed. No stock deductions, repacking transactions, sales, customer credit, expenses, real sync or PIN security today.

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
| Sellable configuration | Item kind, stock policy, unit definitions, service pricing, favorites, add-on links, deposit and packaging rules; see sections 18–21 |
| Financial service configuration | Local fee schedules and accounting classification contracts; see section 22 |
| Outbox | Reuse existing operation ID, entity ID/type, operation, payload, status and retry metadata; extend only if necessary |

Use integer centavos for money; nullable cost means unknown, not zero. Use integer base quantities (piece, gram, mL); convert kg/L exactly to base units and reject unsupported precision. Product names need not be unique; category names unique per store after normalization among active records. Preserve existing SKU and barcode uniqueness policy; do not silently reuse identifiers from deleted records. Barcode is optional text, preserves leading zeroes, blanks normalize to null. Validate cross-store links and nonnegative money in both domain and database where feasible. Avoid floating-point arithmetic for persisted prices.

### Migration v1 → v2

1. Export/retain a v1 schema snapshot and create a fixture containing products, variants, preferences, identities, pending outbox rows and soft-deleted records.
2. Increment schemaVersion to 2. Replace throwing onUpgrade with explicit supported v1-to-v2 steps using Drift migration APIs. Add nullable/defaulted columns or rebuild tables transactionally where SQLite constraints require it. Preserve indexes, FK relationships and existing IDs. Do not seed real data during migration.
3. Backfill only deterministic values; unknown purchase cost stays null. Map existing unit metadata without guessing; flag ambiguous legacy records for owner review. Do not fabricate stock.
4. Verify foreign_key_check, row counts, existing prices, outbox payloads, store/device IDs, preferences and schema version. Migration must not emit business outbox events for unchanged records.
5. Test fresh v2 creation, actual v1 fixture upgrade, reopening v2, and migration failure handling. No destructive fallback or automatic database reset. Fail clearly on unsupported schema/downgrade; preserve original data. Use Drift schema export/migration tooling compatible with installed version. Generate code; never hand-edit generated files.

## 6. Real store setup and demo isolation

Keep existing debug/demo and release/real separation. On first real launch prompt for store name (trimmed, nonempty, reasonable max length); persist it with existing store/device UUIDs in one transaction. Allow rename later through settings; record syncable store mutation in outbox. No internet/login requirement. Do not create a new store on each launch. Real catalog starts empty; no sample prices or fake sales. Demo catalog remains separate and clearly labeled. Provide a test-only way to exercise real profile via dependency injection and a disposable database; never expose a hidden production reset. Exercise real CRUD through dependency injection with disposable synthetic databases. Preserve existing debug/demo and release/real profile selection; document that a debug demo catalog is not the actual store database. Do not change application ID, signing or build configuration to facilitate testing. The owner handles real-device installation. Before actual store records are entered, verify Day 2 backup and restore and keep a separate manual record during the pilot.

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
| Backup/restore | consistent snapshot, photos and pending outbox round trip, corrupt/truncated archive, wrong profile, path traversal, unsupported schema, interrupted restore, rollback and reopen |
| Integration (conditional) | first-run real test profile, create category/product with oil variants, calculate price, edit, restart, search, delete, airplane mode |

Run from mobile. Generate only when corresponding source files changed:

```powershell
# After Drift schema changes
dart run build_runner build --delete-conflicting-outputs
# After localization changes
flutter gen-l10n
# Final verification
dart format lib test integration_test
flutter analyze
flutter test --timeout 90s
```

During implementation run targeted tests for the changed feature, then the full suite once at the final gate (rerun after fixes). Use existing test helpers and temporary directories; dispose database connections and streams. Avoid arbitrary sleeps, network calls and dependence on test order. If an emulator is already available and critical integration coverage warrants it, run `flutter test integration_test -d emulator-5554` using the actual available device ID. Normal compilation for this test is allowed; no standalone APK or app bundle generation. If VM-service connection fails, capture logs and retry once, then report the limitation. Restore emulator connectivity after airplane-mode testing. No physical device is required. Build-time dependency downloads are allowed; runtime must be offline.

## 13. Basic offline backup and restore (required before real store pilot)

Move this safety feature from Day 9 to Day 2; advanced backup scheduling, reporting exports and cloud storage remain deferred. Implement a Settings screen with localized Backup and Restore actions, clear progress, success/failure and last successful backup information. Use Android's system document picker or equivalent scoped-storage-compatible local file access; no broad storage permission or network dependency. Owner chooses a destination outside app-private storage and should keep another copy off the phone. Explain that uninstalling can erase app-private data and that backups contain private business data; do not claim encryption unless actually implemented.

### Backup contract

- Export a versioned archive with manifest, consistent SQLite snapshot, referenced product photos, schema version, store ID, source profile, creation time in UTC, file sizes and SHA-256 checksums. Include preferences, identities, tombstones and pending outbox operations. Preserve IDs and operation IDs; never mark operations synced.
- Use a supported SQLite consistent snapshot mechanism or quiesce all writers and checkpoint/close the database before copying; never copy only a live WAL-mode main file. Coordinate photo mutations with snapshot creation. Reopen safely even if export fails. Stage in a temporary directory, verify archive, then export to chosen destination. Do not report success until write completes.
- Do not export secrets or unrelated files. Use relative photo paths, not device-specific absolute paths. Separate demo and real backups; reject cross-profile restore. Clean temporary files and handle cancellation, insufficient space and permission failures.

### Restore contract

- Restore is explicit replacement, not merge. Show archive date/store and warn about replacement; require confirmation and a verified safety backup of current data before changing it. Reject a different store by default; a future device-transfer flow requires separate design. Preserve identity on same-store restore; document that cross-device recovery is not yet supported if device identity semantics are unresolved.
- Stage and validate manifest, checksums, file limits, allowed entries, schema compatibility, SQLite integrity and foreign keys, photo references and profile/store identity before touching live data. Reject absolute paths, traversal, symlinks, duplicate entries, oversized/decompression-bomb archives and malformed content. Never execute archive contents. Migrate supported older snapshots in staging; reject newer unsupported schemas.
- Stop writes, close DB and invalidate providers before replacement. Use staged generation directories or a recoverable swap journal covering both DB and photos; preserve the previous generation until new data opens and validates. On failure or interruption recover the previous complete generation, never a mixed database/photo state. Reopen providers and refresh UI. No synthetic outbox events for restored rows.
- Automated tests: export/restore round trip with real-profile synthetic records, photos, settings, UUIDs and outbox; WAL consistency; corrupt or missing entries; wrong profile/store; unsupported version; path traversal; cancellation; injected failure during swap; recovery after interruption; verify previous data remains intact. Use isolated files and fake document picker adapters where needed. Do not use actual store data in tests.

## 14. Performance and owner testing handoff

Keep queries store-scoped and indexed for actual search/filter patterns; avoid N+1 variant/photo queries, unnecessary Riverpod rebuilds and loading full-resolution images in list rows. Use lazy lists, bounded thumbnail decoding and asynchronous file I/O. Debounce search if profiling shows need; cancel stale requests. Test a synthetic catalog of at least 1,000 products with variants, verify correct search/filter results and record observed timings without inventing hardware-independent guarantees. Avoid premature dependencies or architecture rewrites.

Create `docs/day-02-manual-test-checklist.md` for the owner. No APK generation, signing configuration, installation or mandatory physical testing by the agent. The owner may later verify upgrade compatibility (same app ID/signing key, no uninstall or storage reset), airplane mode, product CRUD, photos, oil pricing, restart persistence, language/text scaling, TalkBack and price lookup usability. First test backup/restore with synthetic records and verify a copy outside app storage before entering actual data. Keep manual records in parallel during the pilot. Record owner validation as pending, not failed or blocked. Do not claim physical testing was performed.

## 15. Definition of done

- [ ] Existing project extended without backend/cloud dependencies or destructive reset.
- [ ] v1→v2 migration tested; fresh v2 works; records, settings and outbox preserved.
- [ ] Real first-run store setup and demo isolation intact.
- [ ] Product/category CRUD, optional barcode values, mandatory offline camera scanning, variants, photos and pricing calculators work offline.
- [ ] Services, configurable units, add-ons, bottle deposits, packaging charges and favorites implemented and tested.
- [ ] Financial service configuration and accounting contracts implemented; no live transfers or financial ledger postings.
- [ ] Expanded regression matrix in section 24 passes; roadmap and owner checklist updated.
- [ ] Bulk/tingi metadata correct; no stock mutations.
- [ ] Real writes atomic with outbox; demo excluded; tombstones retained.
- [ ] Basic offline backup/restore implemented and automated integrity/recovery tests pass.
- [ ] Filipino/English, accessible controls and tested layouts preserved.
- [ ] Formatting, analyzer and full automated suite pass; conditional integration outcome documented.
- [ ] Performance checks and known limitations documented.
- [ ] README, architecture, owner manual checklist and Day 2 summary updated.

APK generation, signing and physical device testing are explicitly excluded from the agent's acceptance gate. Owner validation remains a separate gate before real store use. Do not claim production readiness.

## 16. Required implementation summary

Create `docs/day-02-summary.md` with plan reference, date, status, acceptance matrix, environment/package changes, files changed, schema diff and migration evidence, CRUD/pricing decisions, outbox behavior, backup format and restore/recovery evidence, actual test commands/counts/results, performance observations, conditional emulator results, known issues, unresolved decisions, owner validation pending, git status and proposed commit (not executed), and Day 3 recommendations. Include screenshots only if actually captured and free of private data. No APK path, checksum or signing deliverable required. Include scanner dependency and offline model evidence, service/unit/add-on/deposit/favorite/fee configuration decisions, expanded regression matrix and deferred financial ledger boundaries. Suggested commit: `feat: add offline product and service catalog` .

## 17. Master prompt for coding agent

Read this entire revised plan, Day 1 summary, architecture and README. Inspect actual source and preserve all working Day 1 behavior. Implement Day 2 sequentially: offline CRUD, safe migration, accurate pricing, local photos, mandatory offline camera scanning, service catalog, units, add-ons, deposits, packaging, favorites, financial service configuration, transactional outbox and basic offline backup/restore. Read sections 18–25 before implementation; integrate their requirements into the schema, UI, backup and test gates rather than treating them as optional appendices. Use existing architecture and compatible dependencies. Run targeted tests during development and final formatting, analyzer and full automated suite. Run emulator integration tests only when practical and necessary. Do not generate APKs/app bundles, configure signing, install on physical phones or introduce backend/cloud services. The owner handles builds and store testing. Write the Day 2 summary and owner checklist, report actual results and blockers, and stop for review. Do not commit, push or proceed to Day 3 without approval.


## 18. Sellable classifications and configurable units (required)

Use a common catalog abstraction over the existing product/variant model; do not introduce parallel incompatible product tables. Separate sellable kind (merchandise, service, charge) from stock policy (tracked merchandise, bulk/shared stock, prepared/repacked, untracked, optional supplies). Financial services use a distinct configuration and future transaction boundary, not ordinary merchandise. Ice tubig, yelo and tinging plato are merchandise, with prepared/repacked or piece-based stock policies as appropriate. Printing, photocopy, phone charging, paluto and patimpla are services. Refundable deposits and non-refundable packaging are distinct charge classifications. A service may be standalone or linked as an add-on; do not duplicate its catalog record.

Add store-scoped unit definitions with stable IDs, localized display labels or owner-defined labels, dimension and exact conversion ratio. Preserve existing piece/gram/mL base quantities. Support pack, bottle, bag, cup, page, session, minute/hour, and configurable labels. Time uses integer minutes; duration pricing can use exact rational conversion to hourly rate. Count-based units use integer quantities; kg/L convert exactly to grams/mL. Reject cross-dimension conversions, zero factors, overflow and unsupported precision. Do not reinterpret historic quantities when a unit is edited; block incompatible changes to referenced definitions and create a replacement instead. No stock ledger today. Optional supply/recipe tracking is a Day 3 implementation, not a fabricated inventory balance.

Migration defaults existing products to merchandise with compatible stock policy and preserves existing prices and IDs. Backfill standard units deterministically, with stable identifiers per store. Standard definitions are reference data, not demo products. Real profile must not contain sample services or fee amounts. Add type/unit filters and localized validation. Service records use existing variant/price machinery where practical, with optional cost and no required barcode.

## 19. Mandatory offline camera barcode scanning

Use a compatible Flutter scanner package (candidate: mobile_scanner); inspect actual SDK, dependency constraints and Android manifest before selection. Choose bundled on-device recognition, not a model downloaded on first use. Verify package configuration and merged manifest where feasible without standalone packaging; no runtime network requirement. Do not upgrade the SDK just to install a package. Document actual chosen version and rationale. Request camera permission only when needed; no broad storage permission. Provide manual entry/search for denied permission, unavailable camera, unsupported format or failure.

Day 2 deliverables:

- Product/variant registration and edit: Scan barcode opens rear camera, returns detected text to the selected variant, validates uniqueness and requires explicit Save. No implicit product creation. Existing barcode replacement requires confirmation if changed.
- Price lookup: scan known barcode to display exact active variant and price; unknown code offers manual search or new product with prefilled code. Never assign a code to another variant silently. Deleted matches cannot be sold; preserve uniqueness policy from v1.
- Support EAN-13, EAN-8, UPC-A, UPC-E and Code 128 where supported by the chosen decoder. Preserve leading zeros and document canonical handling of equivalent UPC-A/EAN-13 representations; test aliases or collision rejection rather than silently matching the wrong product. No fabricated global product database.
- Abstract camera adapter and pure detection coordinator from repository/UI. Lock after accepted detection, ignore duplicate callbacks, release only on explicit re-arm or a verified removal/re-entry strategy. Cancel stale async lookups; stop camera on background/navigation/dispose. Provide torch toggle if supported, visual confirmation and optional sound/haptic feedback. Do not rely solely on sound/color.
- Automated tests use fake detections, permission and lifecycle adapters; test exact lookup, unknown/deleted code, leading zeros, duplicates, repeated callbacks, cancel, denied permission, manual fallback, and offline repository lookup. If emulator camera is unavailable, report actual optical decoding as pending owner validation, not a passed test. Mandatory implementation is not waived by missing hardware.

Day 4 uses the same adapter for continuous scan-to-cart: one intentional scan adds one unit, repeated intentional scans increment quantity, repeated frames do not. For variants requiring bottle exchange or add-on selection, resolve required choices before finalizing the line. Day 2 must not create a cart or sales records.

## 20. Services, add-ons and packaging

Implement CRUD for service definitions and configurable prices: fixed per session, quantity-based (page, piece, cup), duration-based (minute/hour), and explicitly manual amount with validation. Use integer centavos and exact rational rounding; display rate, quantity/duration and calculated total before applying. Unknown cost stays null. Manual amount is not an unrestricted negative adjustment. Include sample scenarios in tests only: B&W printing 3 pesos/page × 5 = 15; photocopy 2 × 5 = 10; charging 10/hour × 30 minutes = 5; paluto 5/pack × 2 = 10; patimpla 5/cup. No actual sales today.

Add store-scoped reusable add-on definitions or links to existing service/charge/merchandise variants. Each link specifies applicable parent variant or product, optional/required selection, per-unit or per-line charging, default quantity, min/max, active state and ordering. Prevent cycles, cross-store references, duplicate links and invalid quantity bounds. Do not recursively expand add-ons. Define explicit precedence if product and variant rules overlap (variant override of same rule). Optional choices default off unless owner configures otherwise; required choices clearly labeled. Provide a preview calculator for parent plus selected add-ons, without recording a transaction. Example: Pancit Canton 15 + paluto 5 + plate 2 = 22 pesos. Plate can reference tracked merchandise so Day 4 deducts it once; avoid double-counting when separately added. Services may later consume supplies; defer actual recipe and stock consumption to Day 3/4.

Non-refundable packaging charge is a separate revenue line, e.g. new plastic bottle 2 pesos, and can be configured per unit or per line. Distinguish packaging cost (expense/cost basis) from customer charge (revenue); prevent adding the same packaging cost twice in margin calculation. A variant's selling price may already include packaging; explicit configuration controls whether an extra charge applies. Never silently add a fee. Preserve previous prices in future transaction snapshots. Deleting a referenced service or charge must block or atomically deactivate its active links, with confirmation and outbox events.

## 21. Returnable bottle deposits and quick access

Add a reusable deposit rule with UUID, store scope, applicable variant, container type/label, refundable amount per bottle, positive integer containers per unit, active state and version. Use explicit refundable classification, not ordinary sales revenue. Configure deposit independently of product price. Preview accepts number of eligible empty bottles surrendered (0 through required quantity); deposit = (required containers minus eligible surrendered) × deposit rate. Example: two soft drinks at 15 pesos, deposit 5 each, one eligible empty returned: product 30 + deposit 5 = 35. Validate counts and eligibility; no negative deposit or automatic refund for excess bottles. A non-refundable packaging fee must never be treated as a refundable deposit.

Day 2 only configures rules and previews. Day 3 tracks full/empty containers and exchange stock; Day 4 records deposit liability and returns/refunds, with original rate snapshots, remaining refundable quantity, explicit cash refund and atomic ledger reversal. A returned empty bottle without proof of deposit follows a separately defined store policy; do not automatically create a refund or assume every exchange releases a liability. Prevent double refunds. Do not create liabilities or inventory movements in Day 2.

Add quick-access favorites for active variants and standalone services, with owner-controlled ordering and toggle. Store-scoped persistent preference; decide explicitly whether store-shared (outbox) or device-local (no outbox), default store-shared for future portability. Include favorites in backup and restore. Hide deleted/inactive targets and prevent orphaned references. Provide large localized Favorites shortcut and accessible list; no fake sales frequency. Day 4 reuses favorites for quick add-to-cart.

## 22. Financial services foundations (no live GCash integration)

Implement local configuration and pure fee calculation contracts for GCash cash-in and cash-out. No API, credentials, OTP collection, payment verification, wallet login, transfer execution or network dependency. No actual financial transaction posting, wallet balance initialization or cash ledger today. Day 6 implements these after POS and credit are stable.

Suggested persisted configuration: financial service definition (provider label, direction, active state, currency PHP, fee mode, version, store ID); fee tier (inclusive lower/upper bounds in centavos or open-ended final tier, fixed centavos or percentage basis points, optional minimum/maximum); fee collection mode (cash-in fee added to cash collected; cash-out fee deducted from payout or separately collected). Validate positive principal, nonnegative fees, non-overlapping tiers, explicit gaps rejected or surfaced as unavailable, bounds and overflow. Preserve configuration versions for future snapshots. No default real-store fee schedule; owner enters rates and confirms eligibility/terms separately. Test fixtures are illustrative, not official GCash rates.

Define typed future transaction contracts and accounting categories in domain code/docs, not unused speculative ledger tables: merchandise revenue, service revenue, non-refundable charge revenue, refundable deposit liability, financial principal transfer, cash asset, wallet asset, provider fee expense. Day 6 transaction will snapshot principal, fee, fee mode, provider fee if any, reference, confirmation status, UTC timestamp, store/device IDs and idempotency ID. No sensitive account credentials; reference optional and minimized. Future balance movements must be atomic with confirmed transaction and outbox, reject insufficient cash/wallet funds and support explicit reversals. Provider fees are expenses, not principal or customer fee revenue.

Pure preview examples (centavos internally):

| Direction | Principal | Fee | Physical cash delta | Wallet delta | Revenue |
|---|---:|---:|---:|---:|---:|
| Cash-in | 500 | 10 | +510 | -500 | 10 |
| Cash-out, fee deducted | 500 | 10 | -490 | +500 | 10 |
| Cash-out, fee separately collected in cash | 500 | 10 | -490 net (500 payout, 10 receipt) | +500 | 10 |

Reject deducted fee exceeding principal. Percentage rounding uses explicit half-up centavo policy; test boundaries and min/max. Preview is not proof of payment. Day 6 requires manual external confirmation through the authorized GCash service before recording; do not imply TindaKo can verify it offline. Keep financial services separate from normal cart checkout until atomic settlement design is verified; a later combined receipt may aggregate independently confirmed transactions without counting principal as revenue. Reports distinguish sales, fees, liabilities and asset transfers.

## 23. Integration with existing migration, outbox, backup and UI

All new persisted entities belong to the same v2 migration if v2 has not shipped. If inspection shows v2 already used by owner, never rewrite its migration; design next schema version with preserved data and report the deviation. Extend the v1 fixture with assertions for deterministic defaults and no fabricated records. Add composite store foreign keys, indexes for active catalog, barcode lookup, favorites and fee tiers; enforce constraints in repository transactions and SQLite where feasible. All syncable configuration mutations use the existing transactional outbox with versioned payloads and dependency ordering; no-op writes emit nothing. Include tombstones and new configurations in the existing backup format; round-trip all new data and preserve pending outbox. No cloud sync worker. Document archive/schema compatibility and restore validation. Keep photos and barcode camera separate adapters.

Extend Filipino/English ARB and semantics for Mga Serbisyo, I-scan ang Barcode, Paborito, Dagdag Bayad, Deposito sa Bote, May Dalang Bote, Balot/Lalagyan, Bayad sa Serbisyo, Cash In and Cash Out. Provide simple-mode price lookup and favorites; owner configuration uses existing owner display mode (not authentication). Use large controls, explicit fee labels and clear distinction between deposit, price and service fee. Test text scaling and camera error screens. No misleading checkout buttons for deferred modules; configuration previews labeled as previews. Keep existing routes and app ID unchanged.

## 24. Additional automated acceptance matrix

| Area | Required regression evidence |
|---|---|
| Classifications/units | Existing v1 merchandise defaults, standalone service CRUD, custom units, exact conversions, invalid dimensions, referenced-unit edits |
| Scanner | Fake adapter, exact/unknown/deleted lookup, leading zero, equivalent codes, permission denied, repeated callbacks, lifecycle, manual fallback |
| Services | Fixed, quantity, duration, manual pricing, unknown cost, invalid input, overflow, rounding |
| Add-ons | Optional/required, per-line/per-unit, precedence, cycle/duplicate rejection, cross-store, deletion, preview totals |
| Deposits | Zero/partial/full exchange, excess rejected, multiple containers, distinct refundable classification, no liability posted |
| Packaging | Charge vs cost, included vs extra, no double counting, non-refundable classification |
| Favorites | Toggle/order, restart persistence, inactive exclusion, outbox policy, restore |
| Financial configuration | Fee tier boundaries, overlaps/gaps, percent rounding, fee modes, principal excluded from revenue, no actual postings |
| Integrity | All new entities migration/rollback, outbox failure injection, backup/restore round trip, wrong-store rejection |
| UI/performance | Both locales, large text, semantics, camera fallback, large catalog indexed lookup and measured timing |

Run targeted tests as each slice lands, then final formatting/analyzer/full suite per section 12. Conditional emulator integration only; no APK/appbundle command, signing configuration or mandatory phone testing. Update the manual checklist for actual optical scans, mixed bottle previews, service calculations and backup/restore. Owner must verify real profile and restore before entering real data. Document untested native camera behavior and any package limitations. If a mandatory feature cannot be implemented, report incomplete scope rather than marking Day 2 done.

## 25. Revised Day 1–10 roadmap and scope boundaries

| Milestone | Deliverable | Scope boundary |
|---|---|---|
| Day 1 | Offline foundation | Reported complete; owner validation pending |
| Day 2 | Products, services, pricing, barcode registration/lookup, add-ons, deposit and fee configuration, favorites, basic backup | No sales, inventory postings, wallet transfers or PIN enforcement |
| Day 3 | Inventory | Opening stock, shared bulk stock vs repacking, full/empty containers, service supplies, stock ledger and barcode-assisted stock entry |
| Day 4 | POS | Search, continuous scan-to-cart, favorites, mixed merchandise/services, add-ons, bottle exchange/deposit/refund, cash tender/change, manual GCash payment recording, atomic sale/stock/payment/outbox, reversals |
| Day 5 | Palista | Customers, credit sales, partial repayments, outstanding balances, history; explicit policy for deposits and financial services on credit |
| Day 6 | Financial services | GCash cash-in/out manual confirmation, fee schedules, cash/wallet ledger, balances, references, reversals and reconciliation |
| Day 7 | Reports and expenses | Daily/weekly/monthly sales, gross profit, service income, fees, deposits/liabilities, expenses, cash/wallet reconciliation; exclude principal from revenue |
| Day 8 | Security | Owner PIN, permissions and simple cashier mode; no claim that current display mode is access control |
| Day 9 | Backup enhancements | Backup history, recovery, integrity, reporting exports and optional local device-transfer design; no cloud |
| Day 10 | Stabilization | Regression, performance, accessibility and owner pilot feedback; owner handles builds and deployment |

These are milestones, not guaranteed calendar days. The expanded Day 2 estimate is provisional. Preserve manual records until each relevant module and backup/restore are verified. Do not implement future milestones prematurely. No standalone APK generation, release signing, physical-device testing by the agent, backend or cloud services at any milestone unless the owner explicitly changes scope. Stop after Day 2 documentation and request approval before proceeding.
