# Decisions log

Append-only, dated, short entries for decisions that don't warrant a full
[ADR](adr/README.md): library choices, naming calls, test approach, and AI
suggestions the owner accepted or rejected and why. See
[collaboration guide](collaboration.md#decisions-log) for when to use this vs. an
ADR. Newest entry at the top. Never edit or delete a past entry; add a new one if a
decision changes.

## 2026-12-25 — Why the owner chose ADR-0015 (absent revisions)

The owner chose [ADR-0015](adr/0015-absent-revisions.md) because it is more logical to
show what the city shows than to keep displaying entries that are officially no longer
published. The ADR text was drafted by the AI agent and does not state this reason, so
it is recorded here.

## 2026-12-25 — Watchlist module, address, operator and API docs route

- The `Watchlist` module is created at increment 14, when the first notifications
  need it, not at 17. Subscribers still arrive at 17.
- `Address` (CSV `adresse`) joins `EstablishmentData`, because search filters by
  street. Checked on the live file: no `business_id` has two addresses.
- `Operator` belongs to `ViolationData`, not `EstablishmentData`. In the live file, 25
  establishments have several operators, so one per establishment would credit
  convictions to the wrong person. No `Operator` entity: the CSV gives only a name, no
  identifier, so namesakes could be merged. The UI should say who was convicted, not
  who owns the place today.
- The API documentation is served at `/docs`. Caddy routes it to the API like
  `/health`; the route is added with the first API endpoint (increment 8).

## 2026-12-16 — Established collaboration guide and this log

Agreed working model: owner writes production code, agent reviews against
AGENTS.md/ADRs and explains concepts on request. Day-to-day decisions log here;
architecturally significant ones get an ADR. See
[docs/collaboration.md](collaboration.md).
