# Task review — handoff repairs

- Baseline and candidate — clean main `6c0c3d7` to `codex/handoff-repairs`. Reviewed the checker, regression tests, contract and tracking guidance, reviewer and coordinator instructions, templates, README, development status and task records.
- Spec fit — all six findings addressed within [scope](TASK.md).
- Project standards — pass. The checker retains its Bash 3.2 interface. Contract controls own the evidence and repair rules. No new dependency, automation or workflow.

| Check | Observed evidence |
| --- | --- |
| Scope and security | Five new cases failed on the old checker, including two that ran a marker command outside scope. The revised checker rejects those paths before the command and accepts literal dynamic routes. Comparing 3,000 generated segment pairs with an independent star-only matcher produced zero mismatches. |
| Review paths | Date-prefixed tasks no longer share a review path. The matching full name and explicitly listed legacy alias pass. |
| Evidence | A changed local file failed validation with unchanged revisions. Walked the staged, unstaged, untracked and changed integration cases against the shared rule. |
| Repair | Pending QA plus an addendum failed. The separately approved linked repair passed. Reviewed active and accepted task handling. |
| Progress | Walked solo start, review, handoff and read-only reporting without a worker. Only the authorized owner updates records. |
| Portability | Both guide paths resolved from a temporary project root. Checked Markdown links and anchors, nine Skill manifests and their Claude links. |
| Regression | Bash syntax passed. `bash examples/regression-tests/task-check-test.sh && git diff --check` reported `60 passed, 0 failed` and no whitespace errors. |

Local solo review. No checkpoint commits. No live tracking writes, Orca launches, hosted CI tests or downstream upgrades. Existing projects require approved migration, especially for short review names and paths relying on Bash pattern syntax.

Acceptance remains with the user. After delivery, use [scenarios 7–10](../../examples/regression-tests/product-handoff.md) to verify the handoff with simulated records. Capture the task, local changes, source revisions and observed action on failure.
