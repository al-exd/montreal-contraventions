# 0013. Registry owns the outbox for new violations

Status: Accepted · Date: 2026-12-25 · Refines [ADR-0002](0002-sqlite-ef-core-db-context-per-module.md)

## Context and problem statement

Registry stores revisions, but the first design put the outbox in Ingestion. ADR-0002 excludes cross-module
transactions. A crash between the two writes would lose the alert: at the next import the violation is already known.

## Considered options

1. Outbox in Ingestion only.
2. Outbox in both modules for the same event.
3. Outbox in Registry only (chosen).

## Decision outcome

Option 3. Registry writes the new revisions and `NewViolationsDetected` in one transaction. The event moves to
`Registry.Contracts`. Ingestion gets its own outbox only if one of its own events must not be lost.

## Consequences

- Good: a new violation and its event are saved together or not at all.
- Good: Watchlist no longer depends on `Ingestion.Contracts`.
- Bad: delivery is still at least once; consumers must tolerate duplicates, including the Bluesky publisher.
