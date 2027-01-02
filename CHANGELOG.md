# Changelog

All notable changes are documented here. Format based on [Keep a Changelog](https://keepachangelog.com/),
versioning follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed

- Documentation now separates what is built from what is planned; ADR-0012 records how architecture tests work.
- Roadmap increments 14 to 22 reordered and renumbered by MoSCoW priority; the email digest and Bluesky posts are now separate increments.
- Dependabot runs monthly with one grouped pull request per ecosystem and skips TypeScript major versions.
- `cd.yml` no longer runs on `v*` tags; production deploys from `master` only.
- CD sends only a commit SHA; `compose.yml`, `.env` and `deploy.sh` stay on the VM, owned by root (ADR-0017).

### Security

- A leaked deploy key could gain root on the VM, because `deploy.sh` ran any uploaded `compose.yml`. It now accepts only an image tag or a rollback.

### Added

- Design documentation (vision, domain, architecture, testing, CI/CD, roadmap, ADRs 0001-0008).

### Added (increment 1)

- Backend skeleton: solution, `SharedKernel`, `Registry` and `Ingestion` module projects, `MontrealFoodViolations.Api` host with `/health`.
- Architecture tests enforcing project-reference rules; `ci.yml` (format, build with warnings as errors, tests with coverage, vulnerable packages).
- Removed the unmodified ASP.NET Core MVC template.

### Added (increment 2)

- Angular frontend skeleton with dev proxy to the API, app shell showing the dataset attribution, Vitest unit tests and a Playwright smoke test.
- CI: frontend job (unit tests, build, e2e), Gitleaks secret scan, Dependabot for NuGet, npm and GitHub Actions; CI also runs on `staging`.

### Added (increment 3)

- First deployment live on Oracle Always Free (`VM.Standard.E2.1.Micro`, A1 capacity unavailable in `ca-montreal-1`), HTTPS via Caddy and DuckDNS.
- Deployment: API and web (Caddy) Dockerfiles, `infra/compose.yml`, `infra/cloud-init.yml`, restricted `infra/deploy.sh` with tests, `cd.yml` (multi-arch images to GHCR, SSH deploy, smoke test, rollback), Oracle runbook and ADR-0011.

- Rollback drill passed (2026-10-16): a deployment with `/health` answering 502 failed its smoke test, the `Roll back` step restored the previous images, `/health` returned 200 and the job ended red.

### Fixed

- Page title is now MontrealFoodViolations (was the Angular scaffold default).

### Changed

- Roadmap revised and renumbered: walking-skeleton deployment at increment 3, backups at increment 13 before the feature checkpoint, single Identity setup (ADRs 0009 and 0010).
