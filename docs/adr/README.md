# Architecture decision records

Format: [MADR](https://adr.github.io/madr/). Numbered, never rewritten; a changed decision gets a new ADR that supersedes the old one.

| # | Title | Status |
|---|---|---|
| [0001](0001-modular-monolith-ddd-hexagonal.md) | Modular monolith by bounded context, hexagonal inside | Accepted |
| [0002](0002-sqlite-ef-core-db-context-per-module.md) | SQLite with one EF Core DbContext per module | Accepted |
| [0003](0003-docker-on-oracle-always-free-with-caddy.md) | Docker on Oracle Always Free with Caddy | Accepted |
| [0004](0004-bluesky-instead-of-x.md) | Bluesky instead of X | Accepted |
| [0005](0005-gmail-smtp-and-test-label.md) | Gmail SMTP and visible TEST label | Accepted |
| [0006](0006-append-only-revisions.md) | Append-only revisions and import vs admin precedence | Accepted |
| [0007](0007-internationalization.md) | Internationalization: Angular translations and resx | Accepted |
| [0008](0008-secrets-management.md) | Secrets management | Accepted |
| [0009](0009-single-identity-seeded-admin.md) | One Identity setup, admin seeded from a secret | Accepted |
| [0010](0010-early-deployment-and-backups.md) | Early deployment and backups before irreplaceable data | Accepted |
| [0011](0011-ssh-open-to-internet-for-cd.md) | SSH reachable from the internet for continuous deployment | Accepted |
| [0012](0012-architecture-tests-on-project-references.md) | Architecture tests check project references | Accepted |
| [0013](0013-outbox-owned-by-registry.md) | Registry owns the outbox for new violations | Accepted |
| [0014](0014-release-to-city.md) | Accepting the city version releases admin precedence | Accepted |
| [0015](0015-absent-revisions.md) | Rows removed by the city become absent revisions | Accepted |
| [0016](0016-import-completeness.md) | A batch is complete when the file is intact and readable | Accepted |
| [0017](0017-deploy-key-sends-only-a-tag.md) | The deploy key can only choose an image tag | Accepted |
