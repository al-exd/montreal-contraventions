# 0017. The deploy key can only choose an image tag

Status: Accepted · Date: 2027-01-02 · Corrects [ADR-0011](0011-ssh-open-to-internet-for-cd.md) and refines [ADR-0008](0008-secrets-management.md)

## Context and problem statement

ADR-0011 states that a leaked deploy key can only deploy image tags from the project's registry, not run commands. That was wrong. `deploy.sh` installed the `compose.yml` and `env` it received over SSH and started them without any check. A compose file can run any image in privileged mode with the host's disk mounted, so the deploy key was in effect a root key. Port 22 is open to the internet, so the key was the only barrier.

## Considered options

1. CD sends only a commit SHA; `compose.yml` and `.env` stay on the VM, owned by root (chosen).
2. Keep the upload and validate it. Compose has many ways to reach the host, and `.env` can redirect it with `COMPOSE_FILE`; a filter would miss some.
3. Let the VM download `compose.yml` from GitHub at the deployed commit. GitHub also serves commits of forks through the parent repository's URL, so a SHA does not prove that the file is ours.

## Decision outcome

Option 1. The forced command accepts exactly `deploy <40 lowercase hexadecimal characters>` or `rollback`, and ignores anything sent on stdin.

| Path on the VM | Owner | Content |
|---|---|---|
| `/opt/app/deploy.sh`, `compose.yml` | root | Copies of the files in `infra/` |
| `/opt/app/.env` | root, readable by `deploy` (mode 640) | `IMAGE_PREFIX`, `SITE_ADDRESS`, later the app secrets |
| `/opt/app/state/` | `deploy` | `tag` and `tag.previous`, the only files a deployment writes |

## Consequences

- Good: a leaked key can only start an image tag that exists in the project's registry, or roll back.
- Bad: a change to `compose.yml` or `deploy.sh` must be installed on the VM by hand, before the deployment that needs it ([runbook](../08-oracle-runbook.md#updating-the-files-on-the-vm)).
- Bad: CD no longer writes `.env`. App secrets will be set and rotated on the VM by the owner, not in the GitHub Environment as ADR-0008 planned.
- Neutral: the `deploy` user is still in the `docker` group, which is root-equivalent; the forced command is what limits it.
