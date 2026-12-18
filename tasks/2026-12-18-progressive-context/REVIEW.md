# Task review — 2026-12-18-progressive-context

- Baseline and candidate — clean `092ea0c` to the reviewed `codex/progressive-context` changes. All 16 [allowed paths](TASK.md#required-validation) plus this contract and review. No downstream edits in this change.
- Spec fit — pass for the source kit. Startup retains essential restrictions and uses explicit reading triggers. Size checks are instructions for the agent. No runtime enforcement was added.
- Project standards — pass. Both Always-On Guardrails sections match the baseline byte for byte. Local workflow routes, approval, security, evidence and delivery limits remain in place. No new Skill, dependency, script or change to the task check.

| Scenario or check | Action | Observed evidence |
| --- | --- | --- |
| Fresh foundation | Fill a synthetic root, resolve local routes in a temporary copy | 3,104 bytes with local data, merge and deployment restrictions. Kit root 5,173 → 4,742 bytes, template 3,598 → 3,129, example 1,742 → 1,090. |
| Byte thresholds | Measure multibyte samples and compare with the documented policy | New 8,192 fits, 8,193 exceeds. Maintenance 16,383 below warning, 16,384 warns, 24,576 fits with warning, 24,577 exceeds. |
| Existing project | Preview two sections with a merge exception, inspect large upgrade input | 23,552 → 26,054 bytes. Hold the append and propose moving module detail to the existing architecture file. The 44,032-byte upgrade retained a single AESK section and the deletion restriction at the end. Both originals unchanged. |
| Nested instructions | Count each sibling separately, inspect override and tighter client limit | 32,768 bytes per path including separators. One extra byte affected only one path. A 30,000-byte limit rejects both. An override hiding a restriction requires repair. |
| Selection | Trace typo, module planning and status-only edits | No blanket manual read. Module ownership is required before contracts. A large status file prompts consolidation without a dispatch block. |
| Orca | Render separate storage and UI inputs, remove a required section or reference | Only storage lost a required input. Neither document became writable. Main holds affected work and workers escalate gaps under the written procedure. |
| Local checks | `bash examples/regression-tests/task-check-test.sh && git diff --check` | Bash 3.2 reported 60 passed, 0 failed. Both task templates passed. Verified scope including untracked content, relative links and nine Skill symlinks. |

No actionable review findings or cleanup candidates. Byte samples and procedure walkthroughs do not demonstrate actual loader or worker behaviour. No live Orca, cloud, hosted CI or managed project trial during review. The user subsequently authorized commit, push and merge on 2026-12-18. User testing remains pending.

**Pending QA — User.** In a fresh session on the local branch, try [scenarios 3, 4 and 7](../../examples/regression-tests/progressive-context.md) with synthetic inputs. Record selected documents, measured sizes and any missing protections. Accept, request repair or document limits before adoption.
