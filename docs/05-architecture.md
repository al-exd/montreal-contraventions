# Architecture

Status: Draft · Implementation: Partly built · Last updated: 2026-12-25 · Related: [ADR-0001](adr/0001-modular-monolith-ddd-hexagonal.md), [ADR-0002](adr/0002-sqlite-ef-core-db-context-per-module.md), [ADR-0003](adr/0003-docker-on-oracle-always-free-with-caddy.md)

## Table of contents

- [Style](#style)
- [System context (C4 level 1)](#system-context-c4-level-1)
- [Containers (C4 level 2)](#containers-c4-level-2)
- [Solution layout](#solution-layout)
- [Module anatomy (hexagon)](#module-anatomy-hexagon)
- [Dependency rules](#dependency-rules)
- [Integration events and the outbox](#integration-events-and-the-outbox)
- [Cross-cutting concerns](#cross-cutting-concerns)
- [Technology choices](#technology-choices)

## Style

A **modular monolith** whose module boundaries are the **bounded contexts**, with a **hexagonal** (ports and adapters)
structure inside each module. One deployable, one SQLite file, strong internal boundaries enforced by architecture tests.
The Angular SPA is a separate build served from the same origin as the API.

## System context (C4 level 1)

```mermaid
flowchart LR
    visitor([Visitor / Subscriber]):::person
    admin([Administrator]):::person
    sys[MontrealFoodViolations]:::sys
    feed[(City of Montréal open data)]:::ext
    gmail[(Gmail SMTP)]:::ext
    bsky[(Bluesky)]:::ext

    visitor -- HTTPS --> sys
    admin -- HTTPS --> sys
    sys -- "GET violations.csv" --> feed
    sys -- "alert emails (TEST labelled)" --> gmail
    sys -- "posts" --> bsky

    classDef person fill:#08427b,color:#fff
    classDef sys fill:#1168bd,color:#fff
    classDef ext fill:#999,color:#fff
```

## Containers (C4 level 2)

```mermaid
flowchart LR
    browser([Browser]):::person
    ghcr[(GHCR images)]
    subgraph vm [Oracle Always Free VM]
        caddy[Caddy: TLS, static SPA, reverse proxy]
        api[ASP.NET Core Web API, modular monolith]
        db[(SQLite file on a volume)]
    end
    backups[(OCI Object Storage: daily backups)]

    browser -- "https /" --> caddy
    caddy -- "/api/*" --> api
    api --> db
    db -. "sqlite3 .backup (cron)" .-> backups
    ghcr -. "compose pull" .-> caddy
    ghcr -. "compose pull" .-> api

    classDef person fill:#08427b,color:#fff
```

## Solution layout

```text
MontrealFoodViolations.sln
src/
  SharedKernel/                 Money, DateRange (planned: Result, AggregateRoot, IDomainEvent)
  Modules/
    Registry/    Registry.Domain  Registry.Application  Registry.Infrastructure  Registry.Contracts
    Ingestion/   Ingestion.Domain Ingestion.Application Ingestion.Infrastructure Ingestion.Contracts
    Watchlist/   (created at increment 17, extended at 18 and 20)
    InspectionRequests/ (increment 16)
    Identity/    (increment 14)
  Host/Api/                     composition root + HTTP adapters
frontend/                       Angular SPA, Playwright e2e
tests/                          Api.Tests, Architecture.Tests, SharedKernel.Tests (planned: per-module tests)
infra/                          cloud-init.yml, compose.yml, Caddyfile, Dockerfiles, deploy.sh (planned: backup.sh)
.github/workflows/              ci.yml, cd.yml (planned: codeql.yml)
```

A module may start as a single project with `Domain/`, `Application/`, `Infrastructure/` folders and `internal`
visibility, and be split into assemblies only when the architecture tests justify it.

## Module anatomy (hexagon)

```mermaid
flowchart LR
    http[HTTP adapter: controllers / endpoints] --> app
    sched[Scheduler adapter: BackgroundService] --> app
    subgraph module [Module]
        app[Application: use cases, ports]
        dom[Domain: aggregates, value objects, events]
        app --> dom
    end
    app -- port ---> repo[EF Core repository]
    app -- port ---> feedA[HTTP CSV feed]
    app -- port ---> mail[MailKit sender]
```

- **Driving adapters** (left) call use cases. **Driven adapters** (right) implement ports defined in Application.
- Domain has no dependencies. Application depends on Domain only. Infrastructure depends on Application and Domain.

## Dependency rules

Rules 1 to 3 concern project references; `Architecture.Tests` enforces the limits of rules 1 and 2
([ADR-0012](adr/0012-architecture-tests-on-project-references.md)). Rules 4 and 5 are not tested yet.

1. Inside a module: Domain references nothing; Application references Domain and Contracts; Infrastructure references all three; never the reverse. Any layer may reference `SharedKernel`.
2. Between modules: only Application and Infrastructure may reference another module, and only its `*.Contracts`.
3. `Host/Api` is the only project that references every module.
4. Controllers contain no business logic (they map HTTP to use cases).
5. No module references another module's `DbContext`; no cross-module foreign keys.

## Integration events and the outbox

An in-process dispatcher delivers integration events between modules. Events that trigger external side effects
(email, Bluesky) are first written to an **outbox table** in the same transaction as the state change, then dispatched
by a `BackgroundService` and marked processed. This gives at-least-once delivery; the `NotificationLog` unique key
makes handlers idempotent, so alerts are effectively sent once.

## Cross-cutting concerns

| Concern | Approach |
|---|---|
| Configuration | Options pattern with `ValidateOnStart`; secrets from user-secrets (dev) or environment (prod) |
| Time | `TimeProvider` injected everywhere |
| Resilience | `Microsoft.Extensions.Http.Resilience` on the CSV feed client |
| Auth | ASP.NET Core Identity cookie auth, antiforgery, role policy `Admin` |
| Errors | `ProblemDetails` (RFC 9457), no stack traces to clients |
| Logging and telemetry | Serilog with redaction; OpenTelemetry traces and metrics; `/health` |
| API docs | OpenAPI at `/docs`, proxied to the API by Caddy like `/health`; TypeScript client generated from the spec in CI |
| Localization | Angular translations (EN/FR); `.resx` for emails and validation messages |

## Technology choices

| Area | Choice | Why |
|---|---|---|
| Runtime | .NET 10, C# 14 | Current platform, portfolio relevance |
| API | ASP.NET Core Web API (controllers + minimal APIs) | Shows both styles |
| Persistence | EF Core 10 + SQLite | Zero cost, one file, easy backup |
| Frontend | Angular (standalone components, signals) | Requested; strong typing with generated client |
| Messaging | In-process + outbox | Right-sized; extractable later |
| Container | Docker, Caddy | Simple HTTPS on one VM |
| CI/CD | GitHub Actions, GHCR | Free, integrated |
| Cloud | Oracle Always Free | Zero cost |
