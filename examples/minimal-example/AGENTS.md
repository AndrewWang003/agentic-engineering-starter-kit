# AGENTS.md

A local Markdown note cleanup helper. This static example illustrates the project-specific portion of the rules. Real projects also retain the template's AESK guardrails and local Skills.

## When to read more

- Before changing cleanup behaviour, check the first-version scope in `PROJECT.md`.
- For current gates and unverified checks, read `DEVELOPMENT.md`. The interface is undecided.
- For upgrades, read `AGENTIC_ENGINEERING.md`. Never synchronize automatically.

## Allowed Working Behaviour

- Inspect before editing.
- Keep changes small.
- Record medium and large tasks in `tasks/`.
- Create checkpoint commits only when an approved task contract authorizes them and the slice is complete and verified.

## Forbidden Behaviour

- Do not add cloud storage.
- Do not add a database without approval.
- Do not claim completion without a check.

## Definition Of Done

- The change is summarized.
- Relevant checks are run or marked unverified.
- Remaining risks are reported.

## Approval Required

Ask before adding dependencies, changing scope, or adding persistence.
