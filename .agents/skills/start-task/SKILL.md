---
name: start-task
description: Specify, authorize, implement and verify a change inside an existing project.
---

# Start task

1. Read project guidance, relevant contracts, code and tests. Inspect `git status --short --ignored`. For a clear typo or similarly safe local edit with no behaviour change, state assumptions, edit and verify directly unless project policy requires a contract.
2. Follow `references/contract.md` for specification, readiness, approval and delivery. Reuse a draft from `to-spec`. Use `templates/TASK-SMALL.template.md` for a few low-risk files without product decisions, public interface, dependency or security changes. Otherwise use `templates/TASK.template.md`.
3. Consult `references/execution-controls.md` as applicable for material external evidence, medium or high risk, security triggers, workspace hygiene and checkpoint commits. For unfamiliar, ambiguous, cross-file or sensitive changes use `references/unknowns-first-quick-start.md`. Resolve consequential questions from evidence or ask via `grill-me`. Run `qa-planning-checkpoint` when edge cases or validation could affect the solution.
4. Get the single approval before implementation. For Orca follow `.agents/roles/README.md`. Workers verify their assignment against the approved base without repeating approval.

## Implementation

Build one agreed slice at a time. Stay inside Allowed files. Keep execution current and record material deviations. Pause and ask before unplanned changes to terms, external behaviour, major dependencies or scope, or when a product decision, unmet criterion or project stop condition blocks progress. Another task's bug requires its updated contract or a bounded addendum.

Where tests fit, reproduce one public behaviour with a failing test, confirm the failure, implement the minimum fix, refactor while green and repeat. Avoid private implementation assertions, internal mocks and expected values calculated by the code under test. For difficult bugs reproduce with one command before testing hypotheses and keep the regression.

Run focused and risk-triggered checks per slice and broader validation at delivery. If CI or merge already runs a slow full suite, use focused checks for the done command and record where the suite runs. Check workspace hygiene before commits and handoff. Commit only authorized, verified slices. Record checks and gaps. Apply the chosen delivery check and trigger `review-task` automatically. On Orca use the risk-based review assignment in the handoff.
