# 0014. Accepting the city version releases admin precedence

Status: Accepted · Date: 2026-12-25 · Refines [ADR-0006](0006-append-only-revisions.md)

## Context and problem statement

"Accept city version" appended an admin revision copying the latest import. As the latest admin revision always wins,
that copy would hide every later city update.

## Considered options

1. Keep the copy: accept the city's data once.
2. Append a `ReleasedToCity` admin revision (chosen).
3. Delete the admin revisions (breaks the append-only rule).

## Decision outcome

Option 2. If the latest admin revision is `ReleasedToCity`, the current view is the latest import revision. A later
admin action takes precedence again.

## Consequences

- Good: the record follows the city again, and the full history is kept.
- Good: releasing a record deleted by an admin makes it visible again.
- Bad: the current-view rule has one more case to test.
