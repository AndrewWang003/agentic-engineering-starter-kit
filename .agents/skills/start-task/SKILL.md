---
name: start-task
description: Specify, authorize, implement and verify a change inside an existing project.
---

# Start task

For tracked work recover gaps via [manage-product](../manage-product/SKILL.md) before shortcuts. Workers follow the approved contract and report discrepancies to Main.

1. Read applicable instructions, the relevant contract, code and tests. Inspect `git status --short --ignored`. Select context below even for direct edits. For a clear typo or similarly safe local edit with no behaviour change, state assumptions, edit and verify directly unless project policy requires a contract.
2. Follow `references/contract.md` for specification, readiness, approval and delivery. Reuse existing drafts. Return missing splits to `to-spec`. Use `templates/TASK-SMALL.template.md` only for solo, standalone work on a few low-risk files without product decisions, public interface, dependency or security changes. Use `templates/TASK.template.md` for all Orca assignments and other cases.
3. Consult `references/execution-controls.md` as applicable for material external evidence, medium or high risk, security triggers, workspace hygiene and checkpoint commits. For unfamiliar, ambiguous, cross-file or sensitive changes use `references/unknowns-first-quick-start.md`. Resolve consequential questions from evidence or ask via `grill-me`. Reuse QA planning. Run `qa-planning-checkpoint` only for missing or changed consequential scenarios.
4. For Orca, [Main](../../roles/README.md) alone presents the batch for approval and dispatches. Solo owners present the plan and obtain approval before implementation.

## Select context

Main and solo owners follow project reading triggers. Before approval, verify Required Context against actual paths and sections. Omit it when there are no extra inputs. Workers read only the named extra project documents and pause for Main on missing, stale or conflicting inputs. Applicable instructions, workflow controls, code and tests still apply. References grant no edit rights.

For changes to instructions, routes or status summaries use the [context checks](../start-project/references/context.md). Place new detail with its owner and keep hard restrictions inline.

## Implementation

Build one agreed slice at a time. Stay inside Allowed files. Keep execution current and record material deviations. Pause and ask before unplanned changes to terms, external behaviour, major dependencies or scope, or when a product decision, unmet criterion or project stop condition blocks progress. For another task's bug follow [Repair](references/contract.md#repair).

Where tests fit, reproduce one public behaviour with a failing test, confirm the failure, implement the minimum fix, refactor while green and repeat. Avoid private implementation assertions, internal mocks and expected values calculated by the code under test. For difficult bugs reproduce with one command before testing hypotheses and keep the regression.

Run focused and risk-triggered checks per slice and broader validation at delivery. If CI or merge already runs a slow full suite, use focused checks for the done command and record where the suite runs. Check workspace hygiene before commits and handoff. Commit only authorized, verified slices. Record checks and gaps. For tracked solo work, reconcile [progress](../manage-product/references/tracking.md) at each transition within existing permissions. Apply the chosen delivery check and trigger `review-task` automatically. On Orca use the risk-based review assignment in the handoff.
