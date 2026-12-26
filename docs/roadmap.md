# Roadmap

Status: Draft · Last updated: 2026-12-25 · Related: [vision](00-vision.md), [testing strategy](06-testing-strategy.md), [ADR-0009](adr/0009-single-identity-seeded-admin.md), [ADR-0010](adr/0010-early-deployment-and-backups.md)

## Table of contents

- [How increments work](#how-increments-work)
- [Increments](#increments)

## How increments work

Each increment is a vertical slice delivered test-first (red, green, refactor) as its own set of commits or pull request,
with CI green before the next starts. Increments from 8 on ship an API slice and its Angular slice where a UI exists. A tag
`v0.x` marks each milestone and `CHANGELOG.md` is updated.

## Increments

Ordered by [MoSCoW priority](00-vision.md#scope): 4 to 15 are Must, 16 to 19 Should, 20 to 22 Could.

### 1. Backend skeleton and CI (done)
Solution, module projects, architecture tests, `/health`, CI workflow.
Acceptance: `dotnet test` runs in CI; the architecture test enforces the dependency rules; `/health` returns 200.

### 2. Frontend skeleton (done)
Angular skeleton with proxy, Playwright, Gitleaks, Dependabot, dataset licence attribution in the app shell.
Acceptance: `npm test` and the e2e smoke test run in CI; the attribution is visible on every page.

### 3. Walking-skeleton deployment (done)
Oracle runbook executed, `cd.yml`, HTTPS, `/health` smoke test, rollback to the previous tag.
Acceptance: a push to `master` deploys `/health` to a public HTTPS URL; a failed smoke test rolls back.

### 4. Domain core (in progress)
Value objects (`BusinessId`, `ProsecutionId`, `Money`, `DateRange`), `Establishment` and `Violation` with invariants and revisions.
Acceptance: negative fine rejected; judgment before offence rejected; revision numbers strictly increase.

### 5. CSV anti-corruption layer
Parse the French CSV into domain records, reject bad rows individually.
Acceptance: BOM, accents, decimal comma, empty and invalid fields are handled; rejected rows reported with reasons; an unexpected header rejects the file; an unreadable `id_poursuite` marks the batch incomplete.

### 6. Ingestion use case
Resilient HTTP feed, idempotent import, new-violation detection and outbox event in Registry ([ADR-0013](adr/0013-outbox-owned-by-registry.md)), on in-memory fakes.
Acceptance: importing the same file twice creates no revisions; an unseen `ProsecutionId` yields exactly one `NewViolationsDetected`; a record missing from a complete batch gets one absent revision and is hidden, an incomplete batch creates none ([ADR-0015](adr/0015-absent-revisions.md)); a bad status, a wrong or missing size, or a wrong MD5 rejects the batch; a missing MD5 only logs a warning ([ADR-0016](adr/0016-import-completeness.md)); the number of hidden records is logged.

### 7. Persistence
EF Core mappings and migrations per module (own table prefix and history table).
Acceptance: repositories pass integration tests against real SQLite; no cross-module foreign keys; the idempotency test of increment 6 passes against SQLite; Registry writes the revision and its outbox event atomically.

### 8. Search
Filters by name, operator, street, borough, category, status, date range, with paging; Angular search page. First API endpoint, so OpenAPI is published at `/docs` with its Caddy route.
Acceptance: results match filters; paging stable; `/docs` shows the API documentation through Caddy.

### 9. Date-range query
Dedicated `GET /api/v1/violations?from=&to=` and the quick-search widget counting violations per establishment (reuses the date filter of increment 8).
Acceptance: ISO 8601 dates validated; invalid range returns ProblemDetails; counts match the underlying violations.

### 10. Establishment detail
Autocomplete (decided here, replacing the dropdown option) and per-establishment violations.
Acceptance: all violations for the selected establishment are shown with full details.

### 11. Ranking
`/api/v1/establishments/violation-counts` in JSON, XML and CSV (UTF-8), sorted descending.
Acceptance: content negotiation works; the three formats carry identical data.

### 12. Scheduled sync
`BackgroundService` runs the import on a schedule (checked daily; the dataset changes monthly).
Acceptance: schedule driven by `TimeProvider` in tests; failures logged and retried.

### 13. Backups and restore
Daily `sqlite3 .backup` to Object Storage with retention (30 daily, 12 monthly), including the Data Protection key ring.
Acceptance: a restore from a backup onto a clean VM is verified once and documented in the runbook.

### Feature checkpoint
After increment 13, deploy increments 4 to 13 to Oracle (CD, HTTPS, health smoke test). Everything after this is deployed incrementally.

### 14. Admin curation and history
Identity built once with roles, the admin seeded from `ADMIN_PASSWORD_HASH` ([ADR-0009](adr/0009-single-identity-seeded-admin.md)); edit, delete, restore and accept city version as new revisions; history view with diff.
Acceptance: an admin revision survives a later import; after accepting the city version, the next import becomes current ([ADR-0014](adr/0014-release-to-city.md)); a corrected record removed by the city is hidden ([ADR-0015](adr/0015-absent-revisions.md)); the city's data stays in history; nothing is physically removed; deleted entities are hidden from search.

### 15. Hardening
Security headers and rate limiting.
Acceptance: the headers are present on every response; excess requests receive 429 with ProblemDetails.

### 16. Inspection requests
Create (validated) and withdraw; complaint page.
Acceptance: invalid payload returns field errors; withdraw is idempotent.

### 17. Subscribers
Create the `Watchlist` module. Registration and login on the existing Identity, watchlist, avatar upload (jpg/png, size and magic-byte check).
Acceptance: passwords hashed; invalid image rejected; watchlist editable.

### 18. Email notifications
Digest to the configured recipient, and per-subscriber alerts with signed unsubscribe link, confirmation page and API.
Acceptance: every message carries the TEST label when `EnvironmentLabel` is set and none when it is empty; at most one alert per violation per subscriber; allow-list and rate caps enforced; violations detected before email notifications are first enabled are never sent.

### 19. Observability
Structured logging, OpenTelemetry, health checks.
Acceptance: each request and each import carries a correlation id in the logs; health checks cover the database and the last successful sync.

### 20. Bluesky publication (stretch)
Bluesky posts for new violators behind `ISocialPublisher`.
Acceptance: TEST label rules as in increment 18; the fake publisher receives one post per new establishment; violations detected before Bluesky is first enabled are never posted.

### 21. Statistics dashboard (stretch)
Fines by borough, category and year; top offenders.
Acceptance: figures match a direct count on the same data; empty ranges render without error.

### 22. Internationalization and accessibility (stretch)
English and French UI and emails with a language switch; accessibility pass.
Acceptance: no hard-coded UI strings remain; automated accessibility checks report no serious violations on the main pages.
