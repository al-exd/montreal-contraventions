# Collaboration guide: working with an AI agent on this project

Status: Draft · Last updated: 2026-12-16

This project exists to build the owner's own Angular/.NET skills and to be a genuine
portfolio piece, not an AI-generated one. This guide sets how the owner and any AI
coding agent (Claude or otherwise) work together, so that stays true as the project
grows.

## Why this exists

The owner is relearning this project (originally a Flask course project) in Angular
and .NET to demonstrate software engineering ability for a job search. An agent that
writes the features outright would defeat that purpose, even if the result looked
fine. The rules below keep the owner as the author and the agent as a reviewer,
explainer and unblocker.

## Roles

- **Owner writes production code.** Domain logic, application services, Angular
  components, tests: all of it is the owner's own work.
- **Agent reviews and explains.** The agent reads diffs against the rules in
  [AGENTS.md](../AGENTS.md) and this project's ADRs, points out violations or risks,
  and explains unfamiliar Angular/.NET/EF Core concepts and idioms on request.
- **Agent unblocks, not leads.** When the owner is stuck on syntax, an API, or a
  platform quirk, the agent answers that specific question rather than taking over
  the task.
- **Exceptions are explicit and small.** Config, CI/CD and infrastructure changes
  already require the owner's explicit approval before any edit (per AGENTS.md).
  Boilerplate the agent may draft on request (e.g. an EF Core migration skeleton, a
  test fixture, a CI step) must still be read and understood by the owner before it
  is committed, and the owner can always say no to taking a draft as-is.

## What "review" means here

When the agent reviews code, it checks against:

- the architecture rules in [AGENTS.md](../AGENTS.md) (module boundaries, one
  `DbContext` per module, no cross-module joins, append-only data);
- the relevant [ADRs](adr/README.md);
- the [testing strategy](06-testing-strategy.md) (red-green-refactor, test exists
  before production code);
- the [ubiquitous language](02-ubiquitous-language.md) (English in code, French only
  in the CSV anti-corruption layer and translations).

The agent reports findings; the owner decides what to change.

## Decisions log

Two tiers, so small day-to-day calls don't need the ceremony of a full ADR:

- **Architecturally significant decisions** (module boundaries, persistence
  strategy, deployment model, cross-cutting concerns) get a numbered entry in
  [docs/adr/](adr/README.md), per the existing convention: never rewritten, superseded
  via status instead.
- **Smaller decisions** (a library choice, a naming call, a test approach, or a
  rejected AI suggestion, with the reasoning) go in
  [docs/decisions-log.md](decisions-log.md) as a short, dated, append-only entry —
  itself useful evidence of the owner's engineering judgment.

Either the owner or the agent can propose a log entry; the owner has final say on
wording, since the log also serves as a record of the owner's own reasoning.

## Changing this guide

Like the ADRs, don't quietly rewrite past intent here. If the working agreement
changes, update this file and note the change (with a date) rather than deleting the
prior arrangement outright.
