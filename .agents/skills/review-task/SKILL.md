---
name: review-task
description: Check a candidate against the approved task contract and project standards, then report evidence and remaining risks.
---

# Task review

After validation or on request, read the contract, project rules and relevant decisions. Confirm the baseline, inspect the entire diff including new files and report any invalid or empty comparison. For Orca follow the risk-based reviewer assignment in `.agents/roles/README.md`. Independent reviewers also follow `.agents/roles/reviewer.md`. Workers cannot accept their own work.

1. **Spec fit.** Follow Delivery in `.agents/skills/start-task/references/contract.md`. Verify authorized scope and required checks. Apply [Verification evidence](../start-task/references/contract.md#verification-evidence) before reusing CI results. Run the check if evidence is missing or stale. Include command output or a concise excerpt. Compare task criteria with observed results. Report skipped checks and deviations. Track future feature scenarios separately until all prerequisites exist. Never report them as passed early.
2. **Project standards.** Independently assess project conventions, tests, architecture and maintainability. For code consult `references/smell-baseline.md` as heuristics. Report the worst finding on each axis separately, with severity, location, impact and remedy.
3. **Process.** Check applicable approvals, risk, isolation, security, delivery rights, source versions and locators, extraction versus interpretation, observation gaps, verified checkpoint hashes, cross-task ownership and workspace hygiene. Report exceptions and cleanup candidates without deleting anything.

Check that Required Context covers the task's reading triggers and resolves on the candidate. For instruction, route or status changes apply the [context checks](../start-project/references/context.md). Compare old and new restrictions, exceptions and references. Flag duplicate guidance, broken links and any lost gate.

Use `templates/REVIEW.template.md`. Save beside the contract as `REVIEW.md` (for `tasks/T901-name.md`, use `tasks/T901-name-review.md`). On Orca the coordinator saves it separately. Keep evidence in the project's language. Recommend a rule only for a recurring problem, separating mechanical checks from judgment. Never change global rules automatically.

## Decision

Follow Acceptance Authority in the contract reference. Block on paused work, failed required checks, repeated failures, missing security validation, missing human decisions or unobserved behaviour required at this stage. Resolve actionable P0–P2 findings before acceptance unless the user explicitly defers them to a named gate. Never infer acceptance from a passing command.

When human confirmation is needed, give a short guide in the user's language. Include goal, prerequisites, exact launch and inputs, numbered actions with expected outcomes and pass/fail spaces, relevant boundary, recovery, accessibility or device checks, remaining gaps and what to capture on failure. Offer acceptance, repair or acceptance with documented limits.

For tracked work return task IDs, evidence, blockers and next decisions to the [progress owner](../manage-product/references/tracking.md). Main or the solo owner reconciles progress within existing permissions. Preserve the distinction between review, merge, acceptance and release.
