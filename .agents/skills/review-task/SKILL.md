---
name: review-task
description: Check a candidate against the approved task contract and project standards, then report evidence and remaining risks.
---

# Task review

After validation or on request, read the contract, project rules and relevant decisions. Confirm the baseline, inspect the entire diff including new files and report any invalid or empty comparison. For Orca follow the risk-based reviewer assignment in `.agents/roles/README.md`. Independent reviewers also follow `.agents/roles/reviewer.md`. Workers cannot accept their own work.

1. **Spec fit.** Follow Delivery in `.agents/skills/start-task/references/contract.md`. Verify authorized scope and required checks. Orca reviewers may reuse CI evidence for the exact head and base, otherwise run the check. Include command output or a concise excerpt. Compare every scenario, slice and criterion with the actual observed result. Report missing criteria, skipped checks and deviations.
2. **Project standards.** Independently assess project conventions, tests, architecture and maintainability. For code consult `references/smell-baseline.md` as heuristics. Report the worst finding on each axis separately, with severity, location, impact and remedy.
3. **Process.** Check applicable approvals, risk, isolation, security, delivery rights, source versions and locators, extraction versus interpretation, observation gaps, verified checkpoint hashes, cross-task ownership and workspace hygiene. Report exceptions and cleanup candidates without deleting anything.

Use `templates/REVIEW.template.md`. Save beside the contract as `REVIEW.md` (for `tasks/T901-name.md`, use `tasks/T901-review.md`). On Orca the coordinator saves it separately. Keep evidence in the project's language. Recommend a rule only for a recurring problem, separating mechanical checks from judgment. Never change global rules automatically.

## Decision

Follow Acceptance Authority in the contract reference. Block on paused work, failed required checks, repeated failures, missing security validation, missing human decisions or unobserved required behaviour. Resolve actionable P0–P2 findings before acceptance unless the user explicitly defers them to a named gate. Never infer acceptance from a passing command.

When human confirmation is needed, give a short guide in the user's language. Include goal, prerequisites, exact launch and inputs, numbered actions with expected outcomes and pass/fail spaces, relevant boundary, recovery, accessibility or device checks, remaining gaps and what to capture on failure. Offer acceptance, repair or acceptance with documented limits.
