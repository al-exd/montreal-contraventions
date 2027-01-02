# CI/CD and deployment

Status: Draft · Implementation: Mostly built · Last updated: 2027-01-02 · Related: [ADR-0003](adr/0003-docker-on-oracle-always-free-with-caddy.md), [ADR-0005](adr/0005-gmail-smtp-and-test-label.md), [ADR-0008](adr/0008-secrets-management.md)

## Table of contents

- [Pipelines](#pipelines)
- [Zero-cost guardrails](#zero-cost-guardrails)
- [Oracle setup runbook](#oracle-setup-runbook)
- [Deployment and rollback](#deployment-and-rollback)
- [Secrets](#secrets)
- [Backups and teardown](#backups-and-teardown)

## Pipelines

```mermaid
flowchart LR
    push[push / PR] --> ci
    subgraph ci [ci.yml]
        r[restore] --> f[format check] --> b[build, warnings as errors] --> t[test + coverage]
        t --> v[vulnerable packages]
        fe[npm ci, test, build] --> e2e[Playwright e2e]
        sec[Gitleaks]
        inf[shellcheck, deploy tests, compose check, docker build]
    end
    ci --> cd
    subgraph cd [cd.yml: master, environment production]
        p[push images to GHCR] --> ssh[ssh deploy: compose pull and up] --> smoke[curl /health] -->|fail| rb[rollback to previous tag]
    end
```

- `ci.yml`: .NET restore, `dotnet format --verify-no-changes`, build with warnings as errors, tests with coverlet, `dotnet list package --vulnerable`; frontend unit tests, production build, Playwright; Gitleaks; shellcheck, deploy script tests, Compose check and Docker builds.
- Planned, not set up: `codeql.yml` (static analysis), Trivy image scan, frontend lint.
- `cd.yml`: on push to `master` after CI success, or started by hand: build and push `ghcr.io/<owner>/montreal-contraventions-{api,web}:<sha>`, deploy over SSH, smoke test, roll back on failure.
- Security steps are optional extras added in order; none blocks the first deployment. Trim to the NuGet vulnerability check plus Dependabot if CI time or noise becomes a problem.
- Third-party actions are pinned by commit SHA; workflow `permissions:` are minimal (packages write only in the publish job).

## Zero-cost guardrails

Hard requirement: nothing is billed at the end of the month.

- Stay on an Always Free account; **never upgrade to Pay As You Go**. Resources beyond free limits then stop working instead of being billed. Accept that Ampere A1 capacity may be unavailable; fall back to the free AMD micro shape.
- Compute: Ampere A1 up to 4 OCPU and 24 GB total (planned: 1 instance, 2 OCPU, 12 GB), or up to two `VM.Standard.E2.1.Micro`. Fallback: one micro with a 2 GB swap file and a `linux/amd64` image.
- Storage: boot volume at most 50 GB; Object Storage at most 20 GB with a retention rule (30 daily and 12 monthly backups).
- Network: ephemeral public IP only; no NAT gateway, no load balancer, no extra reserved IPs.
- No paid services: no OKE upgrade, no Vault HSM keys, no FastConnect. Only resources marked "Always Free-eligible".
- Safety net: OCI Budget of 1 USD with alerts at 1% and 100% of forecast and actual; review Cost Analysis monthly.
- Idle reclamation: Oracle may reclaim Always Free compute idle for 7 days (CPU, network and memory below ~20%). Planned: a health-ping workflow and daily backups; keep and `cloud-init` so a VM can be rebuilt quickly.
- GitHub Actions and GHCR are free for a public repository; DuckDNS or nip.io and Let's Encrypt are free.

## Oracle setup runbook

The step-by-step console procedure is in the [Oracle runbook](08-oracle-runbook.md). Summary:

One-time, by hand in the OCI console (no Terraform or Ansible; see ADR-0003).

1. Create an Always Free account; pick the home region once (cannot be changed), preferring one with A1 capacity.
2. Create a budget of 1 USD with alert rules.
3. Create a VCN with a public subnet; security list: ingress 80 and 443 from anywhere, 22 from anywhere, key-only ([ADR-0011](adr/0011-ssh-open-to-internet-for-cd.md)).
4. Launch an Ubuntu instance on `VM.Standard.A1.Flex` (2 OCPU, 12 GB, 50 GB boot) with `infra/cloud-init.yml` as user data. If out of capacity, retry periodically, else use `VM.Standard.E2.1.Micro` and `linux/amd64`.
5. `cloud-init.yml` installs Docker and the compose plugin, enables unattended upgrades, creates the non-root `deploy` user and installs the restricted deploy key.
6. Create a free DNS name (DuckDNS or nip.io) pointing at the VM public IP.
7. Create an Object Storage bucket for backups with a lifecycle rule.
8. Add the GitHub Environment `production` secrets (see below) and run the `cd` workflow.

## Deployment and rollback

1. CD pushes versioned images, then SSHes as `deploy` and sends only `deploy <sha>`. The restricted wrapper checks it and runs `docker compose pull && up -d` with the files already on the VM ([ADR-0017](adr/0017-deploy-key-sends-only-a-tag.md)).
2. Planned (increment 7): migrations run on application start (one `DbContext` per module).
3. Smoke test: `curl -fsS https://<host>/health`. An API read is added once the API has one.
4. On failure, the previous image tag recorded in `state/tag.previous` is re-applied.

## Secrets

Full policy in [ADR-0008](adr/0008-secrets-management.md).

In use today: `DEPLOY_SSH_KEY`, `DEPLOY_HOST`, `DEPLOY_KNOWN_HOSTS` (and the variable `SITE_ADDRESS`). The others are
added with the features that need them.

| Where | Secrets |
|---|---|
| GitHub Environment `production` | `DEPLOY_SSH_KEY`, `DEPLOY_HOST`, `DEPLOY_KNOWN_HOSTS`, `GHCR_PULL_TOKEN` (only for private packages) |
| VM | `/opt/app/.env`, owner root, group `deploy`, mode 640, edited by the owner: `ADMIN_PASSWORD_HASH`, `SMTP_*`, `BLUESKY_*`, `DUCKDNS_TOKEN` |
| Local development | `dotnet user-secrets`; Mailpit for email |

- The deploy key is ed25519, used by a non-root user, restricted with `restrict,command="..."`; host key pinned in `known_hosts`.
- Rotation: change the value where it is stored (table above) and redeploy; rotate the deploy key and the pull token every 90 days.
- Secrets are never logged and never appear in OpenAPI or health output.

## Backups and teardown

- Backups ship in increment 13, before the feature checkpoint; the walking-skeleton deployment is increment 3 ([ADR-0010](adr/0010-early-deployment-and-backups.md)).
- Daily `sqlite3 .backup` to a temp file, upload to Object Storage, prune per retention. The Data Protection key ring is backed up with it. The backup is also the archive of record.
- Teardown runbook: delete the instance and its boot volume, the bucket and its objects, the DNS name; confirm Cost Analysis shows zero.
