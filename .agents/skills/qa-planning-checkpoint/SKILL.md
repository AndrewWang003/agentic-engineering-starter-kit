---
name: qa-planning-checkpoint
description: Use when a task changes user-visible behavior, business rules, data transformations, permissions, integrations, or other behavior where missing edge cases could make implementation pass checks while violating intent.
---

# QA Planning Checkpoint

## Goal

Define what must be proven before implementation starts: testable scenarios, a validation strategy, and any question needed to avoid guessing business behaviour. Keep it short enough to review before coding, and never implement inside this Skill.

Use it before `start-task` implementation when the task affects behaviour, correctness, data integrity, UI flows, permissions, external integrations, or a bug reproduction. Skip it for documentation, typos, static text, mechanical renames, and other low-risk changes.

## Procedure

1. Read the task contract or aligned conversation, project guidance, and nearby tests.
2. Extract the behaviour under test and its stated acceptance criteria.
3. Find the boundary, negative, error, state-transition, concurrency, accessibility, security, or integration cases that matter here.
4. Write the output below, and ask for approval only when a product rule, boundary, or validation cost cannot be safely inferred.
5. Return scenarios and checks to `to-spec` for the draft. For a direct `start-task` request, update the plan before approval.

## Output

- **Acceptance Scenarios**: concise Given/When/Then, covering the happy path, important boundaries, and at least one meaningful negative or failure case.
- **Test Strategy**: each scenario mapped to the smallest reliable level (unit, integration, browser or UI, API, manual, or not worth testing). Justify slow or expensive tests by risk; do not default to browser tests.
- **Test Interface**: the stable public behaviour, API, function, command, UI flow, or artifact to test; the highest existing seam, as few seams as possible, each with a line on what it catches and misses. No new public interface unless the task already needs one; confirm a new or uncertain seam with the user.
- **Approval Question**, only when needed: one decision that changes behaviour, scope, risk, or validation, with a recommended answer and reason.

Scenarios test outcomes, not implementation; avoid the test smells listed under Tests in `start-task`. Expected results come from the spec, examples, domain rules, or the user. Mark ambiguities as open instead of turning them into tests, and never let generated scenarios widen the approved scope.
