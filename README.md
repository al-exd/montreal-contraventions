# MontrealFoodViolations

A web app that will ingest the City of Montréal open dataset
[Inspection des aliments – contrevenants](https://donnees.montreal.ca/dataset/inspection-aliments-contrevenants),
keep a versioned archive of it, and offer search, rankings, watchlist alerts and administrator curation.

Built as a .NET and Angular portfolio project: domain-driven design, test-driven development, CI/CD to the
Oracle Cloud Always Free tier at zero cost.

Live: <https://mfv-demo.duckdns.org>

## Table of contents

- [What works today](#what-works-today)
- [Run it locally](#run-it-locally)
- [Folders](#folders)
- [Stack](#stack)
- [Documentation](#documentation)
- [Data attribution](#data-attribution)

## What works today

Increments 1 to 3 of the [roadmap](docs/roadmap.md) are done. This is a deployed skeleton, with no business features yet.

- A .NET API with a `/health` endpoint, and empty `Registry` and `Ingestion` modules guarded by architecture tests
- An Angular page showing the data attribution
- CI (format, build, tests, secret scan, infrastructure checks) and automatic deployment with rollback

In progress: increment 4, the domain core.

## Run it locally

Requires the .NET 10 SDK and Node.js 24.

Backend, from the repository root:

```bash
dotnet build -warnaserror
dotnet test
dotnet run --project src/Host/Api   # http://localhost:5080/health
```

Frontend, in a second terminal:

```bash
cd frontend
npm ci
npm start                                # http://localhost:4200
npm test -- --no-watch                   # unit tests
npx playwright install chromium          # once, before the first browser test
npm run e2e                              # browser test
```

## Folders

| Folder | Content |
|---|---|
| [src/](src/) | .NET backend: API host, modules, shared kernel |
| [tests/](tests/) | API and architecture tests |
| [frontend/](frontend/) | Angular app |
| [infra/](infra/) | Dockerfiles, Compose, Caddy, server setup, deploy script |
| [docs/](docs/README.md) | Design documents and decisions |
| [.github/](.github/) | CI, deployment and Dependabot |

## Stack

- In use: .NET 10, ASP.NET Core, Angular (standalone components), xUnit, Vitest, Playwright, GitHub Actions, GHCR,
  Docker Compose and Caddy on an Oracle Always Free VM
- Planned: EF Core with SQLite, Angular signals for application state, English and French UI

## Documentation

Start at [docs/README.md](docs/README.md).

## Data attribution

Data: City of Montréal, Division de l'inspection des aliments, published on the Montréal open data portal.
Check the dataset's license page before reuse.
