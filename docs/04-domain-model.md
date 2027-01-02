# Domain model

Status: Draft · Implementation: Started; only `Money` and `DateRange` are built · Last updated: 2026-12-25 · Related: [ADR-0006](adr/0006-append-only-revisions.md), [ubiquitous language](02-ubiquitous-language.md)

## Table of contents

- [Registry context](#registry-context)
- [Revisions and the current view](#revisions-and-the-current-view)
- [Ingestion context](#ingestion-context)
- [Watchlist context](#watchlist-context)
- [Inspection Requests context](#inspection-requests-context)
- [Value objects](#value-objects)
- [Domain events](#domain-events)

## Registry context

```mermaid
classDiagram
    class Establishment {
        <<aggregate root>>
        +BusinessId Id
        +Revision~EstablishmentData~ Current
        +IReadOnlyList~Violation~ Violations
        +ApplyImport(data, batchId)
        +Curate(data, adminId, reason)
        +Delete(adminId, reason)
        +Restore(revisionNumber, adminId)
        +ReleaseToCity(adminId, reason)
    }
    class Violation {
        <<entity>>
        +ProsecutionId Id
        +Revision~ViolationData~ Current
    }
    class EstablishmentData {
        <<value object>>
        +string Name
        +string Address
        +string Borough
        +string Category
        +OperationalStatus Status
        +DateOnly StatusDate
    }
    class ViolationData {
        <<value object>>
        +DateOnly OffenceDate
        +DateOnly JudgmentDate
        +string Description
        +string Operator
        +Money Fine
    }
    class Revision~T~ {
        <<value object>>
        +int Number
        +DateTimeOffset ValidFrom
        +RevisionSource Source
        +T Data
        +bool IsDeleted
        +string ContentHash
    }
    Establishment "1" o-- "*" Violation
    Establishment ..> EstablishmentData
    Violation ..> ViolationData
    Establishment ..> Revision
```

Invariants (enforced in the domain, covered by unit tests):

- `Fine` is never negative.
- `JudgmentDate` is on or after `OffenceDate`.
- A `Violation` is unique by `ProsecutionId` within the registry.
- Revision numbers per entity are strictly increasing with no gaps; revisions are never modified or removed.
- Deleting an establishment appends a deletion revision to it and to each of its violations.

## Revisions and the current view

Nothing is overwritten or physically deleted. Each establishment and violation is an append-only list of revisions.

| Revision source | Created by | Effect on the current view |
|---|---|---|
| `Import(batchId)` | Ingestion, only when the incoming content hash differs from the latest import revision | Becomes current unless an admin revision exists |
| `Import(batchId)` with `IsDeleted` (absent) | Registry, when a known record is missing from a complete batch | Hides the record, even under admin precedence, until the city publishes it again ([ADR-0015](adr/0015-absent-revisions.md)) |
| `Admin(userId, reason)` | Curate, Delete, Restore | Always becomes current and stays current over later imports, until released; hidden while the record is absent |
| `ReleasedToCity(userId, reason)` | Accept city version | Releases admin precedence: the latest import revision becomes current, and later imports replace it |

Current view algorithm:

1. If the latest import revision is absent, the entity is hidden; stop here.
2. Take the latest admin revision, unless there is none or it is `ReleasedToCity`; then take the latest import revision.
3. If that revision has `IsDeleted`, the entity is hidden from normal queries (history queries still show it).
4. "Accept city version" appends a `ReleasedToCity` admin revision, which hands control back to the city feed until the next admin action ([ADR-0014](adr/0014-release-to-city.md)).

```mermaid
sequenceDiagram
    participant Feed as City CSV
    participant Ing as Ingestion
    participant Reg as Registry
    Feed->>Ing: violations.csv
    Ing->>Ing: parse (ACL), hash each record
    Ing->>Reg: ApplyImport(batch)
    Reg->>Reg: for each record, compare hash with latest import revision
    alt unseen ProsecutionId
        Reg->>Reg: append Import revision 1 (new violation)
    else content changed
        Reg->>Reg: append Import revision n+1 (current view unchanged while an admin revision has precedence)
    else identical
        Reg->>Reg: no-op
    end
    Reg->>Reg: append absent revisions for known records missing from a complete batch
    Reg->>Reg: write NewViolationsDetected to the outbox, same transaction as the revisions
    Reg-->>Ing: ImportResult(new ids, changed ids)
```

## Ingestion context

- `ImportBatch` (aggregate): id, started/finished timestamps, source URL, row counts, rejected rows with reasons, status, and whether the batch is complete ([ADR-0016](adr/0016-import-completeness.md)).
- `CsvRecord` (ACL type): raw strings as read from the file, converted to domain types by a mapper that rejects bad rows individually.
- Port `IViolationFeed`: returns a stream of CSV bytes (HTTP adapter with retry, timeout and circuit breaker; fixture adapter in tests).

## Watchlist context

- `Subscriber` (aggregate root): id (= Identity user id), `EmailAddress`, watched establishments (`BusinessId` + display name), optional avatar (jpg/png, size-limited), locale.
- `NotificationLog`: (subscriber id, ProsecutionId) unique, guaranteeing at most one alert per violation per subscriber.
- Policy: on `NewViolationsDetected`, find subscribers watching each new violation's `BusinessId`, send one digest email per subscriber with a signed unsubscribe link; also send the configured-recipient digest and the Bluesky post.

## Inspection Requests context

- `InspectionRequest` (aggregate root): id, establishment name, address, city, visit date, complainant first/last name, description, status (Open, Withdrawn), created timestamp.
- Invariants: all fields required; visit date not in the future; description length bounded.

## Value objects

`BusinessId`, `ProsecutionId` (positive integers, strongly typed), `Money` (decimal CAD, non-negative, two places),
`DateRange` (from on or before to), `OperationalStatus` (enum), `EmailAddress` (validated), `ContentHash`, `RevisionSource`.
Shared ones (`Money`, `DateRange`) live in `SharedKernel`; the rest stay in their module.

## Domain events

| Event | Context | Raised when |
|---|---|---|
| `ViolationsImported` | Ingestion | A batch completes |
| `NewViolationsDetected` | Registry | An applied batch produced violations with no prior revision |
| `EstablishmentCurated` | Registry | Admin appends a revision (curate, restore or release to the city) |
| `EstablishmentDeleted` | Registry | Admin deletes |
| `InspectionRequested` / `InspectionRequestWithdrawn` | Inspection Requests | Create / withdraw |
| `SubscriberRegistered` / `WatchlistChanged` | Watchlist | Registration / watch or unwatch |
