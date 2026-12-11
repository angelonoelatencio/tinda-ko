# TindaKo — Day 01 AI Implementation Plan

**Phase:** Project foundation  
**Target:** Android, offline-first with cloud synchronization  
**Audience:** AI coding agent (Claude Code, Codex, or equivalent)  
**Status:** Planned — implementation and verification pending

## 1. Mission

Build a runnable foundation for TindaKo, a Filipino sari-sari store management application. The primary attendant is a user aged 50+ who needs large, readable controls and simple Filipino labels. The owner needs remote monitoring on a separate device. Start with one store and one primary selling device; design for multiple stores and devices later.

Day 1 must establish the mobile app, backend, local and server databases, navigation, and synchronization contracts. Do not implement full business workflows yet.

## 2. Instructions for the AI agent

- Inspect the existing repository, SDKs, Git status, and configuration before editing. Preserve existing work; never overwrite unrelated files.
- If the repository is empty, scaffold it using the structure below. If it is not, adapt the plan and document deviations.
- Work in small, independently verifiable steps. Run the relevant checks after each step and fix failures before continuing.
- Use compatible stable dependency versions for the installed Flutter/Dart SDK and .NET 10. Record resolved versions; do not blindly upgrade Gradle, Kotlin, Java, or Android SDK.
- Do not fabricate test results, credentials, deployment URLs, or completed features. Mark blocked checks explicitly.
- Do not commit secrets, real customer data, signing keys, or production connection strings. Do not deploy to a production server.
- Prefer simple, maintainable code over speculative abstractions. Ask before destructive operations or major architectural changes.

## 3. Architecture and technology

| Layer | Choice |
|---|---|
| Mobile | Flutter, Dart, Material 3 |
| State / navigation | Riverpod, GoRouter |
| Local persistence | SQLite with Drift |
| HTTP | Dio |
| Backend | ASP.NET Core Web API, .NET 10 |
| Backend architecture | Clean Architecture, modular monolith |
| Server persistence | PostgreSQL 16, EF Core with Npgsql |
| Infrastructure | Docker Compose for local PostgreSQL |
| Source control | Git monorepo; GitHub-ready |
| Localization | Flutter gen-l10n, Filipino and English |

No Redis, RabbitMQ, microservices, paid hosting, or Firebase integration on Day 1.

```mermaid
flowchart TD
    A[Attendant Android app] --> B[Local SQLite + Outbox]
    C[Owner Android app] --> D[Local SQLite + Outbox]
    B -. Future push/pull .-> E[ASP.NET Core API]
    D -. Future push/pull .-> E
    E --> F[PostgreSQL]
```

SQLite is the mobile source of truth for locally available data. The server will be authoritative for synchronized shared state. Day 1 establishes the boundary, not a working multi-device synchronization service.

## 4. Repository structure

```text
TindaKo/
  mobile/
    lib/
      app.dart
      main.dart
      core/
        database/
        network/
        sync/
        router/
        theme/
        widgets/
      l10n/
      features/
        dashboard/
        products/
        inventory/
        pos/
        credits/
        reports/
        settings/
    test/
  backend/
    TindaKo.sln (or .slnx)
    src/
      TindaKo.Domain/
      TindaKo.Application/
      TindaKo.Infrastructure/
      TindaKo.Api/
    tests/
      TindaKo.Domain.Tests/
  infrastructure/
    docker-compose.yml
    .env.example
  docs/
    architecture.md
    sync-contract.md
    day-01-summary.md
  .gitignore
  README.md
```

## 5. Implementation sequence

### Task 1 — Environment and repository (45 minutes)

Run from Windows PowerShell or an appropriate terminal:

```powershell
flutter --version
flutter doctor -v
flutter devices
dotnet --info
docker version
docker compose version
git --version
java -version
```

Verify Android tooling, an emulator or physical device, .NET 10 SDK and Docker engine. Missing Chrome or Visual Studio is not an Android blocker. Initialize Git only if needed. Add ignores for `.env`, build outputs, local databases, IDE files and signing material. Document prerequisites and any blockers.

### Task 2 — Local PostgreSQL (45 minutes)

Create `infrastructure/docker-compose.yml` using `postgres:16-alpine`, a named persistent volume, `pg_isready` health check, and a loopback-only host port (default proposal: 5435). Load database name, user and password from an ignored `.env`; provide placeholders in `.env.example`. Never use production credentials.

```powershell
Copy-Item infrastructure/.env.example infrastructure/.env
# Set a local development password before starting.
docker compose --env-file infrastructure/.env -f infrastructure/docker-compose.yml up -d
docker compose --env-file infrastructure/.env -f infrastructure/docker-compose.yml ps
```

Acceptance: PostgreSQL reports healthy and data survives container restart. Do not run `down -v` on existing data.

### Task 3 — Backend scaffold (90 minutes)

Create a .NET 10 solution and four projects. Use `dotnet new sln`, `dotnet new classlib`, and `dotnet new webapi --use-controllers` with explicit `net10.0` where supported. Add projects to the generated solution and enforce these references:

- Domain: no project dependencies.
- Application: Domain.
- Infrastructure: Application and Domain.
- API: Application and Infrastructure.

Install compatible EF Core 10, EF design tooling and Npgsql provider. Configure `TindaKoDbContext` through dependency injection. Store the connection string in .NET user secrets or environment variable `ConnectionStrings__DefaultConnection`; never hardcode it.

Implement `GET /health/live` (process status), `GET /health/ready` (database connectivity; 503 if unavailable), and development-only OpenAPI. Do not expose connection strings or stack traces in responses.

Create an initial migration for Store and Product entities only. Use a local development database, and review generated migration before applying it. Document the exact EF CLI commands and solution filename used.

### Task 4 — Flutter scaffold (75 minutes)

From repository root, if `mobile/` does not already contain a project:

```powershell
flutter create --platforms=android --org com.tindako --project-name tindako mobile
cd mobile
flutter pub add flutter_riverpod go_router dio drift drift_flutter uuid intl
flutter pub add flutter_localizations --sdk=flutter
flutter pub add --dev drift_dev build_runner
```

Resolve compatible versions and commit `pubspec.lock`. Enable `flutter: generate: true`, configure `l10n.yaml`, and create `app_en.arb` and `app_fil.arb`. Default to Filipino for the attendant prototype; allow switching to English. Persist the selected locale locally.

Configure the API base URL using `--dart-define=API_BASE_URL=...`. Android emulator uses `10.0.2.2` to reach the host. Physical devices use the host LAN IP and require appropriate development firewall/binding configuration. Permit HTTP only in a debug-specific Android configuration; release must use HTTPS. Ensure Android internet permission is declared for future network use.

### Task 5 — Local database and repository boundary (90 minutes)

Use Drift with schema version 1, migrations, foreign keys and indexes. Create these minimum tables:

| Table | Required fields |
|---|---|
| Stores | id, name, createdAt |
| Products | id, storeId, name, sku, nullable barcode, baseUnit, sellingPriceCentavos, version, updatedAt, isDeleted |
| SyncOutbox | operationId, storeId, entityType, entityId, operationType, payloadJson, createdAt, status, retryCount, lastError |
| SyncState | storeId, deviceId, lastServerCursor, lastSuccessfulSyncAt |
| LocalSettings | key, value |

Use UUID strings locally and UUIDs in PostgreSQL. Store money in integer centavos (64-bit server type), timestamps in UTC, and future quantities in integer base units (piece, gram, milliliter). Enforce SKU uniqueness per store; barcode is optional. Do not treat missing barcode as an empty unique value.

Implement a local product repository and a minimal development fixture for `Mantika` (no barcode), `Bigas` (grams), and `Pancit Canton` (pieces). Fixtures must be clearly marked demo-only and not inserted into production. Product variants, packaging, stock ledgers and cost calculations are deferred.

Implement an atomic local write + outbox insert for a test product mutation. Verify rollback if either write fails. Generate Drift code:

```powershell
dart run build_runner build --delete-conflicting-outputs
```

### Task 6 — Accessible UI and navigation (75 minutes)

Build a Material 3 theme with high contrast, minimum 48 dp touch targets (prefer 56–64 dp for main actions), body text around 18 sp, and no fixed text scaling. Support Android font scaling and scrolling. Use icons with labels, not color alone. Avoid dense tables in attendant mode.

Home screen actions:

| Filipino | English | Route |
|---|---|---|
| Magbenta | New Sale | /pos |
| Presyo | Check Price | /products |
| Palista | Customer Credit | /credits |
| Bayad sa Utang | Credit Payment | /credits/payment |
| Paninda | Inventory | /inventory |
| Dagdag Stock | Stock In | /inventory/stock-in |
| Mga Benta | Sales Reports | /reports |

Implement home, settings/language switch, and a read-only local product price list with search by name/SKU. Other routes may be labeled placeholders (`Hindi pa available` / `Coming soon`). Never display invented live sales totals. Include a clear local-only status, e.g. `Naka-save sa phone • Cloud sync hindi pa aktibo`.

Provide an owner dashboard placeholder with a development-only role preview. Do not claim the preview is authentication or authorization. Production role enforcement and PIN unlock are Day 2+ work.

### Task 7 — Synchronization design contract (45 minutes)

Write `docs/sync-contract.md` describing future endpoints `POST /api/v1/sync/push` and `GET /api/v1/sync/pull?cursor=...`. Do not expose fake success endpoints. Define operation IDs, store/device IDs, entity IDs, operation type, payload, base version, and server acknowledgement. Use a server-issued opaque cursor, not device timestamps, for change tracking.

Future requirements:

- Atomic server transaction and unique operation ID per store prevent duplicate sales or repayments after retry.
- Outbox remains pending until durable server acknowledgement; retry with backoff and retain errors.
- Pull applies changes and advances cursor atomically; preserve unsent local changes.
- Financial and inventory ledgers are append-only; corrections use reversals. Never resolve these with last-write-wins.
- Product edits use optimistic concurrency; stale edits require reconciliation.
- One primary selling device initially; concurrent offline sales can oversell and must be flagged, not silently discarded.
- Record credit sales as sales but not cash received; repayments are collections, not new sales.
- Store-scoped authorization, secure token storage, device enrollment, HTTPS and server backups are required before real use.
- Background sync is best-effort on Android; foreground and manual retry will also be supported.

### Task 8 — Verification and handoff (60 minutes)

```powershell
# From backend directory
 dotnet restore
 dotnet build
 dotnet test
# From mobile directory
 flutter gen-l10n
 flutter analyze
 flutter test
 flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5080
```

Use the actual backend port if different. Start the API locally with an explicit development URL, e.g. `dotnet run --project src/TindaKo.Api --urls http://localhost:5080`. Check both health endpoints and database migration status. Attempt `flutter build apk --debug` if Android tooling is available.

## 6. Required tests and acceptance criteria

- [ ] Backend compiles; dependency directions are correct.
- [ ] PostgreSQL healthy; initial migration applied to development database.
- [ ] Liveness returns 200; readiness returns 200 with DB and 503 without DB.
- [ ] Flutter analysis and automated tests pass.
- [ ] Android app launches on emulator or physical device (or blocker recorded).
- [ ] Local database persists after app restart.
- [ ] Product without barcode can be stored and found by name.
- [ ] Integer centavo prices format correctly in PHP.
- [ ] Local mutation and outbox entry commit or roll back together.
- [ ] Price list works in airplane mode; no network dependency for local reads.
- [ ] Filipino and English switching works and persists.
- [ ] Main actions remain readable and usable at large Android font settings; no overflow at narrow phone width.
- [ ] Placeholder screens and cloud sync status are honest; no fake production data.
- [ ] No secrets tracked by Git.
- [ ] README includes setup, migration, run and troubleshooting commands.

## 7. Out of scope for Day 1

Full POS checkout, stock-in/out, repacking, weighted-average costing, product photo uploads, barcode scanning, authentication/PIN, actual push/pull synchronization, customer credit ledger, partial repayments, sales reports, expenses, notifications, cloud hosting, release signing and Play Store publication. These remain committed future scope, not removed requirements.

## 8. Expected AI agent handoff

Create `docs/day-01-summary.md` with:

1. Actual files created or modified and architectural decisions.
2. Resolved dependency versions and environment details.
3. Commands executed, test outcomes and failures (with concise evidence).
4. How to start PostgreSQL, migrate the database, run API and launch Android app.
5. Screens implemented versus placeholders.
6. Known issues, security limitations and unverified assumptions.
7. Suggested next tasks: authentication, store/device registration and sync implementation.

Do not mark Day 1 complete unless the acceptance criteria are satisfied or explicitly recorded as blocked. Do not commit or push to a remote unless authorized by the user.

## 9. Planning assumptions

One developer, one store, one primary attendant device, one owner device; local development on Windows. PostgreSQL 16 and port 5435 are proposed defaults and can be adjusted if occupied. Cloud hosting is undecided. The estimated effort is approximately 8–9 hours; dependency or Android tooling issues may extend it. No implementation has been executed by the author of this plan.

## 10. Start instruction for the coding agent

Read this entire plan. Inspect the workspace and environment first, then implement Tasks 1–8 in order. Maintain a checklist, verify each increment, and stop for clarification only when a blocking decision or destructive operation is required. Prioritize offline correctness, accessibility, and honest reporting over feature count. Finish with the Day 1 summary and reproducible setup instructions.
