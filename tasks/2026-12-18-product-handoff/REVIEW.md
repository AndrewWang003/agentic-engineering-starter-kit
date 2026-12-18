# Task review — product handoff

Baseline main 9d02320. Local self-review of the original candidate and seven approved revisions on `codex/product-handoff`. Includes project guidance, Skills, Claude link, roles, templates, scenarios and task records. Independent review remains with the user's next agent.

## Spec fit — local checks passed

| Check | Evidence |
| --- | --- |
| Planning and approval | Walked direct dispatch after Grill, a planner's message without approval, partial rights and revised decisions. Main verifies rights against the matching decision and trusted base. |
| Progress and privacy | Inspected separate feature and task counts, optional mirroring, issue recovery, linked workspace, restricted destinations and closure permissions. A merged task alone cannot prove acceptance. |
| Routing | Compared the installed guide and help with supervised launch and reference attachment. Project preferences contain the three proposed models. Temporary overrides leave defaults intact. |
| Isolation and ordering | Temporary Git fixture reproduced both shared-checkout scope failures. A and C passed in separate worktrees. A landed without B. B started on A. Rechecked C and B against updated bases and verified all three outputs together. |
| Adoption | Verified manifests and Claude links for nine Skills. Fresh and appended instructions retained external-content and security rules and resolved local references. |
| Regression | `bash examples/regression-tests/task-check-test.sh && git diff --check` passed with 45 cases. Checked scope and whitespace including new files. |

## Project standards — local checks passed

No additional Skill beyond the previously approved product helper. No new scripts, dependencies, runtime or checker changes. Separate authorization covers the final commit, push and merge. No product acceptance inferred.

## Next gate

Independent review and user QA. Walk [the handoff scenarios](../../examples/regression-tests/product-handoff.md), including repair before and after merge. The Git fixture tests isolation and integration locally. It does not exercise actual Orca launches, Notion or issue writes, model access or billing, hosted Actions or downstream upgrades. The rules depend on agent compliance.
