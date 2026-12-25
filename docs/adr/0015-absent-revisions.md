# 0015. Rows removed by the city become absent revisions

Status: Accepted · Date: 2026-12-25 · Refines [ADR-0006](0006-append-only-revisions.md)

## Context and problem statement

The city publishes the full dataset each time. A row may disappear from it. ADR-0006 does not say what happens to a
record that is stored here but no longer published.

## Considered options

1. Ignore the removal and keep showing the record.
2. Append an absent revision and hide the record (chosen).
3. Delete the record (breaks the append-only rule).

## Decision outcome

Option 2. An absent revision is an `Import(batchId)` revision with `IsDeleted` set; no new field is needed. Registry
appends one when a known record is missing from a complete batch. An establishment is absent when none of its
violations is published any more.

- Absence overrides admin precedence: while the latest import revision is absent, the record is hidden, even if an admin corrected it.
- Only a complete, successful download can produce absences. A rejected row whose `ProsecutionId` is readable counts as present.
- If the row comes back, a new import revision ends the absence and the usual precedence applies again. It is not a new violation, so no alert is sent.

## Consequences

- Good: the site stops showing what the city no longer publishes, and the history is kept.
- Bad: an admin cannot keep showing a record that the city removed.
- Bad: a truncated file could hide many records, so the completeness check matters and needs its own tests.
