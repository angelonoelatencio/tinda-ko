# TindaKo — Architecture (Day 1, v2 plan)

Day 1 is an **offline-only Android app**. There is no backend, network client,
cloud SDK or Docker. The app must launch and work with no internet and no
server configuration.

## Layers

```text
mobile/lib/
  main.dart            Opens the DB, ensures store/device identity, seeds demo
                       data (demo DB only), loads preferences, runs the app.
  app.dart             MaterialApp.router: theme, locale, text-size scaling.
  core/
    database/          Drift tables, AppDatabase (schema v1), DatabaseProfile
    identity/          IdentityService: one store + device, created atomically once
    money/             Centavos: integer money, ₱ formatting
    routing/           GoRouter routes, AppModule (home tiles)
    sync/              OutboxWriter (local outbox only; no transport)
    theme/             Material 3, green, high contrast, large targets
    widgets/           ModuleTile, StatusBanner
    providers.dart     Root providers (DB, profile, identity, app version)
  features/
    dashboard/         Home screen (six tiles)
    products/          domain (models), data (repository, demo catalog),
                       presentation (price list, detail drawer, providers)
    settings/          domain (preferences), data (repository), presentation
    placeholders/      Coming-soon screen for unbuilt modules
  l10n/                app_en.arb, app_fil.arb + generated classes
```

Widgets never run SQL. They read Riverpod providers that call repositories.

## Packages

| Concern | Package |
|---|---|
| Material widgets | `material_ui` (Flutter 3.50 moved Material out of `package:flutter`) |
| State | `flutter_riverpod` 3.x |
| Navigation | `go_router` |
| Local DB | `drift`, `drift_flutter` (SQLite) |
| IDs | `uuid` (v4) |
| Formatting | `intl` |
| Localization | `flutter_localizations` + `flutter gen-l10n` |
| App version | `package_info_plus` |

## Local database

- One SQLite file in the app-private documents directory, opened by
  `drift_flutter`. `PRAGMA foreign_keys = ON` runs on every connection.
- **Schema version 1.** `onCreate` creates all tables. `onUpgrade` throws, so
  every future version must add an explicit migration step. There is
  **no destructive "drop and recreate" fallback**.
- IDs are UUID v4 strings. Timestamps are UTC epoch milliseconds
  (`…Utc` columns). Money is integer centavos. Quantities are integer base
  units (piece, gram, milliliter). No floating point for business values.

| Table | Notes |
|---|---|
| `stores` | `id, name, is_demo, created_at_utc` |
| `devices` | `id, store_id → stores, created_at_utc` |
| `app_settings` | PK `store_id`; `locale` (`fil`/`en`), `text_size_preference`, `selected_mode` (local only) |
| `products` | `id, store_id, name, alias, sku, category, base_unit, created/updated_at_utc, version ≥ 1, deleted_at_utc`. Unique `(store_id, sku)` and `(id, store_id)` |
| `product_variants` | `id, store_id, product_id, label, base_quantity > 0, selling_price_centavos ≥ 0, barcode?, …, version ≥ 1, deleted_at_utc`. Composite FK `(product_id, store_id) → products(id, store_id)`, so a variant must be in its product's store. Partial unique index on `(store_id, barcode) WHERE barcode IS NOT NULL` |
| `sync_outbox` | `operation_id, store_id, device_id, entity_type, entity_id, operation_type, payload_json, payload_version, created_at_utc, status, retry_count, last_error` |

Normalization happens in the repository: SKU is trimmed and upper-cased, so
uniqueness is effectively case-insensitive. A blank barcode becomes `NULL`,
so "no barcode" never takes part in a uniqueness check.

There is **no stock column**. Future stock must come from a movement ledger.
The price screen says stock tracking is not available.

### Search

`ProductRepository.watchPriceViews(query)` is a reactive Drift query, scoped
to the local store, that excludes soft-deleted rows. It trims and lower-cases
the input, escapes `%`, `_` and `\`, and binds the value as a parameter. It
matches name, alias, SKU or any active variant's barcode, then returns all
active variants of each matching product, sorted by name and then base
quantity. Products with no active variant are not shown, since they have no
price.

Known limit: SQLite `lower()` only folds ASCII, so accented capitals such as
`Ñ` are compared case-sensitively.

## Demo data isolation

`DatabaseProfile.current()` picks the database file:

| Build | File | Seeded? |
|---|---|---|
| debug (default) | `tindako_demo.sqlite` | yes, idempotently, demo catalog |
| debug with `--dart-define=TINDAKO_DEMO=false` | `tindako.sqlite` | no |
| profile / release | `tindako.sqlite` | never |

Further safeguards:

- The store row records `is_demo`. `IdentityService` refuses to open a demo
  file as a real store, and the reverse.
- `DemoCatalogSeeder` throws unless the store is a demo store.
- Demo seeding passes `enqueueSync: false`, so demo rows never enter the
  outbox. The repository refuses `enqueueSync: false` for a real store.
- The home screen shows a "DEMO MODE" banner in the demo database.

## Sync readiness (no transport)

Every syncable write in `DriftProductRepository.createProduct` inserts the
business rows **and** their outbox entries inside one Drift transaction. If
either fails, both roll back (covered by tests). Each outbox entry carries an
operation UUID (the future idempotency key), entity type and ID, store and
device IDs, the operation type, a JSON payload with a `payload_version`, a UTC
timestamp and `status = pending`. There is no retry worker and no
acknowledgement.

### Future protocol (to design with the backend; not built)

1. **Push**: the client sends pending operations in order. Each
   `operation_id` is an idempotency key. The server applies each one
   atomically and records it, so retries never duplicate a sale or payment.
2. **Acknowledge**: an entry leaves `pending` only after a durable server
   acknowledgement. Failures increment `retry_count`, store `last_error`, and
   retry with backoff.
3. **Pull**: the client requests changes since a **server-issued opaque
   cursor**, never a device clock. It applies the changes and advances the
   cursor in one transaction, without overwriting unsent local changes.
4. **Conflicts**: the server keeps its own revision per entity. The local
   `version` is not a server revision. Stale product edits need
   reconciliation. Deletes travel as tombstones (`deleted_at_utc`).
5. **Ledgers**: financial and inventory events are immutable. Corrections are
   reversals, never last-write-wins.
6. **Multiple devices**: offline inventory can temporarily diverge. The app
   must not promise real-time accuracy while offline.

## Accessibility

- Body text is 18sp, primary labels 20sp, prices 30sp, and touch targets are
  at least 48dp (primary actions 56dp, home tiles at least 112dp).
- The phone's font-size setting is always respected. The in-app "text size"
  setting multiplies it by 1.0, 1.15 or 1.3 and never reduces it.
- Home tiles switch to one column on narrow screens or with large text.
  Variant rows wrap. Every screen scrolls.
- Icons always have text. Unavailable modules are labeled
  "Hindi pa available", not shown by color alone. Selected options use a
  radio icon plus the selected/checked semantics flags.
- Screen readers hear each variant as "250 mL, ₱23.00".
- Owner/Simple mode is a **display preference only, not authorization**, and
  is labeled that way.
