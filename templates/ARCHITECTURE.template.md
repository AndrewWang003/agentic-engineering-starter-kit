# Architecture

The module map for this project. Agents read this before writing a task
contract so that Allowed files and dependencies come from one place.

Update this file in the same change whenever a module is added, removed,
renamed, or its file ownership or dependencies change.

## Modules

| Module | Responsibility | Owns files | Depends on |
| --- | --- | --- | --- |
| [module] | [one sentence] | [paths or globs] | [other modules or "none"] |

## Dependency Order

Build and change modules in this order, lowest first:

1. [module with no dependencies]

## Boundaries

- [Rule a change must not break, such as "UI never calls the database directly".]

## Open Questions

- [Undecided structure, recorded honestly instead of invented.]
