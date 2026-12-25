# 0010. Early deployment and backups before irreplaceable data

Status: Accepted · Date: 2026-10-15 · Refines [ADR-0003](0003-docker-on-oracle-always-free-with-caddy.md)

## Context and problem statement

The first roadmap deployed only after ten increments and placed backups last, although the backup is the archive of record. Oracle unknowns (Ampere A1 capacity, idle reclamation, DNS, the SSH deploy key) would surface late, and admin edits could go live without a backup.

## Considered options

1. Walking-skeleton deployment right after the skeletons, backups before the feature checkpoint (chosen).
2. Keep one deployment after the first ten increments, with backups last.

## Decision outcome

Option 1. The walking-skeleton increment deploys `/health` to Oracle through CD. The backups increment adds backups and one verified restore before the feature checkpoint, so no real data is deployed without a backup. ADR-0003 is unchanged; only the rollout order changes. The [roadmap](../roadmap.md) gives the current order.

## Consequences

- Good: deployment risks appear while changes are cheap; backups exist before irreplaceable data.
- Good: the feature checkpoint becomes a routine deploy.
- Bad: the Oracle setup effort moves to the beginning of the project.
