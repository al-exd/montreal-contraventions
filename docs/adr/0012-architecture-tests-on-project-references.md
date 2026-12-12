# ADR-0012: Architecture tests check project references

Status: Accepted · Date: 2026-12-12 · Refines [ADR-0001](0001-modular-monolith-ddd-hexagonal.md)

## Context and problem statement

ADR-0001 names NetArchTest to enforce module boundaries. NetArchTest inspects compiled assemblies, and the compiler
drops references that are never used, so a forbidden reference between still-empty projects would go unnoticed.

## Considered options

1. NetArchTest on compiled assemblies.
2. A small rule checker on the `ProjectReference` entries of each `.csproj` (chosen).

## Decision outcome

Option 2: `DependencyRules` in `tests/Architecture.Tests` checks the references of every project under `src/`.

## Consequences

- Good: violations are caught as soon as a reference is added; no extra package.
- Bad: only project references are checked, not rules about types (for example, no business logic in endpoints).
