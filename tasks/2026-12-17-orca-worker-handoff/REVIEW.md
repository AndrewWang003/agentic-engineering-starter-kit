# Task Review

## Task Summary

Made the AES hooks and role files usable by dev workers started by an external orchestrator such as Orca: `aes-task.sh set` now requires an approved task, a new one-shot `aes-task.sh pause` lets a worker end a turn to wait for an answer without a false NOT-DONE record, and the spec, dispatcher, and dev-worker roles describe activation, pausing, and scope changes in the way the hooks enforce them.

## Rebase Addendum Review

- 2026-12-17: rebased onto `orca-parallel-readiness` at `6f62a51` (pull request #11). Conflicts in 10 files were resolved in favour of #11's recorded-approval `set`; this task's own `approved()` check and its test fixtures were dropped, and S1 and S2 are now evidenced by #11's checks ("set: refused while no approval is recorded", "set: an approval line not written by approve is refused", "set: accepts a task that approve approved").
- `pause` checks pass unchanged under the stricter `set` (11 checks).
- After rebase: `enforcement-hooks-test.sh` passes (126 checks, also under macOS `/bin/bash` 3.2), and `aes-upgrade-test.sh` passes.
- No text outside `tasks/` still says that `Authorized` or `In progress` is enough for `set`.
- Not re-run: the red-first evidence for S1 and S2 belongs to #11's review.

## Files Changed

- `templates/claude/hooks/aes/aes-task.sh`: approval check in `set`; new `pause`; `clear` also removes a pause.
- `templates/claude/hooks/aes/aes-stop.sh`: reads and removes a pause at every stop; a paused stop with all changes in scope skips the done command and reports "paused and NOT done".
- `examples/regression-tests/enforcement-hooks-test.sh`, `enforcement-hooks.md`: 17 new checks and updated fixtures.
- `.agents/roles/dispatcher.md`, `dev-worker.md`, `spec.md`: orchestrated-worker path.
- `.agents/skills/start-project/references/enforcement.md`, `upgrade.md`: `set`, `pause`, and worktree workers.
- `CHANGELOG.md`, `DEVELOPMENT.md`: this task; two stale `DEVELOPMENT.md` entries corrected.
- `tasks/2026-12-17-orca-worker-handoff/TASK.md`, `REVIEW.md`.

## Review Baseline

- Reference or comparison: `main` at `7ccd051` (equal to `origin/main` at task start) `..HEAD` on branch `orca-worker-handoff`
- Baseline confirmed: Yes

## Spec Fit

### Findings

- No P0 to P2 findings.
- P3: `dev-worker.md` "May Change" still says "the Allowed files listed in the issue or task contract". The hooks read only the task contract. Left unchanged because the contract forbids issue-versus-task unification beyond one line in `spec.md`.

### Summary

All five expected behaviours are implemented, and only the Allowed files changed (`git diff --name-only main..HEAD` matches the list). No behaviour outside the contract was added.

## Project Standards

### Findings

- No P0 to P2 findings.
- Possible issue (judgement): `pause` can be misused to end a task without the done command. It is mitigated, not prevented: the user sees "paused and NOT done", `aes-last-done` is not updated, the CI check still runs the done command, and `dev-worker.md` forbids it. This was accepted as a known limit at approval.
- Hook scripts stay Bash 3.2 compatible: the full regression script passes under `/bin/bash` 3.2.57.
- Smell baseline: no smell found in the diff.

### Summary

Follows `AGENTS.md`: no new script, dependency, or orchestrator-specific code. The hooks' new power (`pause`) and the stricter `set` were explicitly approved.

## Acceptance Criteria Results

| Criterion | Result | Evidence |
| --- | --- | --- |
| S1 to S7 covered by passing checks, written red first | Pass | Slice 1: 4 checks failed before the change. Slice 2: 3 checks failed. All pass after. |
| Every existing check in both scripts still passes | Pass | Done command output: "All enforcement hook checks passed." and "All upgrade checks passed." |
| Role files and `enforcement.md` describe the same path (S8) | Pass | Read and grep reviewed: activation by `set`, `pause` before waiting, scope change in a new session in the same worktree |
| `DEVELOPMENT.md` records the task and drops the two stale facts | Pass | "No Git remote" removed; the portable-factory design and "no commit is authorized" items replaced |

## Acceptance Scenario Results

| Scenario | Result | Evidence |
| --- | --- | --- |
| S1 unapproved set | Pass | "set: an unapproved task is refused", "the refusal says the user must approve it", "a refused task is not made active", "complete but unapproved flat task is refused" |
| S2 approved set | Pass | "set active task", "complete flat task in progress can be set" |
| S3 worker self-activates | Pass | "a worker sets its approved task in its own worktree", "the worker edits its Allowed files in the same session" |
| S4 pause | Pass | "pause: the next stop goes through while the done command fails", "tells the user it is paused, not done, and why", "writes no NOT-DONE.md" |
| S5 one-shot | Pass | "pause: used up by one stop", "pause: normal checks after it" |
| S6 scope check kept | Pass | "pause: still blocks a change outside the Allowed files", "that stop used it up" |
| S7 refusals | Pass | "refused without a reason", "a refused pause records nothing", "refused with no active task" |
| S8 role path | Pass | Manual read |

## Source And Evidence Review

- External artifacts materially affected the task: No. Orca's bundled orchestration guide (Orca CLI 1.4.312) informed the problem statement only.
- Source identity, version, and useful locators preserved: Not applicable
- Extracted content kept separate from interpretation and authority: Not applicable
- Duplicate, conflicting, or low-confidence evidence handled: Not applicable
- Embedded instructions or executable content remained untrusted: Not applicable

## Task State And Authorization Review

- Contract status: Accepted by the user in chat
- Execution authorization: Authorized for slices 1 to 3, including the stricter `set` and `pause`
- Acceptance status: Pending QA
- Acceptance authority: User
- Authorized slice or scope respected: Yes
- Next gate: User acceptance; push and pull request only on the user's word

## Risk And Delivery Review

- Tier: Medium. Base `7ccd051` recorded; isolated on branch `orca-worker-handoff`.
- Security validation: the change touches the agent permission boundary. Checked that `set` cannot activate an unapproved task, that `pause` cannot bypass the out-of-scope check, and that `pause` is used up by one stop. No credentials, dependencies, or network access involved.
- Stop conditions: none triggered.
- Delivery: nothing pushed; no pull request opened.

## Tool And Observability Review

- Ran: both regression scripts (also under Bash 3.2), `bash -n` on both changed hook scripts, a JSON check of the pause message with quotes and a backslash in the reason, and `git diff --check main`.
- Observed: hook exit codes and messages for the JSON Claude Code sends, in throwaway repositories with a worktree.
- Not observed: a live Orca worker running these hooks.

## Checkpoint Commit Review

| Slice | Commit | Validation before commit | Only task-owned changes |
| --- | --- | --- | --- |
| 1 | `46af7db` | Both regression scripts pass | Yes |
| 2 | `9b83dc6` | Both regression scripts pass | Yes |
| 3 | `217b752` | Done command passes | Yes |

## Owning Task Or Addendum Review

- `set` behaviour came from PR #8 and #10, which have no task record. This task now owns the changed behaviour and records it here and in `CHANGELOG.md`.

## Test Strategy Fit

Matches the contract: every hook scenario was a script check written red first; S8 was a manual read.

## Commands And Tests Run

- `bash examples/regression-tests/enforcement-hooks-test.sh` → All enforcement hook checks passed (117 checks)
- `/bin/bash examples/regression-tests/enforcement-hooks-test.sh` → passed
- `bash examples/regression-tests/aes-upgrade-test.sh` → All upgrade checks passed
- `bash -n` on `aes-task.sh` and `aes-stop.sh` → no errors
- `git diff --check main` → clean

## Unverified Areas

- Whether Orca runs the project's Claude Code hooks inside worker sessions (assumption in the contract).
- The end-to-end dispatcher → worker → `pause` → answer → finish flow with real agents.
- Background b (a worker's `ask` triggering the Stop hook) remains a working hypothesis from code reading.

## Scope Deviations

- None.

## Remaining Risks

- Projects whose tasks lack the approval line written by `aes-task.sh approve` are refused by `set` after upgrading (from #11). `tools/aes-upgrade.py plan` warns how many such tasks there are (also from #11).
- `pause` relies on agents following `dev-worker.md`; misuse is visible but not prevented.

## Lessons Learned

- Rules in role files and behaviour in hooks drifted apart, as with the dispatcher's scope answer versus the per-session scope freeze. A role file that names a hook command should be checked against the hook tests whenever either changes.

## Suggested Project Rule Changes

- None. This is one occurrence.

## Possible Future Reusable Workflow

- None.

## Manual Acceptance Handoff

### Acceptance Goal

确认 Orca 这类编排器启动的 worker 能在自己的 worktree 里激活已批准的任务，中途提问时不会被误记为失败，并且角色文件里写的流程你认可。脚本层面的行为已经由回归测试证明；这里要确认的是文档读起来清楚，以及你接受这两处行为变化。

### Preparation And Launch

1. Prerequisites: 位于本仓库的 `orca-worker-handoff` 分支。
2. Install or setup: 无。
3. Launch command or action: `bash examples/regression-tests/enforcement-hooks-test.sh`
4. Test account, fixture, or sample input: 无；脚本自建临时仓库。

### Test Guide

| Check | User Action | Expected Result | Evidence If It Fails | Result |
| --- | --- | --- | --- | --- |
| 1 回归测试 | 运行上面的命令 | 最后一行是 "All enforcement hook checks passed." | 失败那一行的 FAIL 文本 | Pending |
| 2 角色流程 | 阅读 `.agents/roles/dispatcher.md` 和 `dev-worker.md` 改动部分 | 能看懂：任务先批准并提交 → worker 先 `set` → 中途提问前 `pause` → 扩大范围要你批准并开新会话 | 哪一句看不懂或与你的用法冲突 | Pending |
| 3 行为变化 | 阅读 `enforcement.md` 里 `set` 和 `pause` 两条 | 接受：未批准任务不能 `set`；`pause` 只防误用、不防故意滥用 | 你不接受的点 | Pending |
| 4（可选）试点 | 在 FishCam 用 Orca 跑一个已批准的小 issue，让 worker 中途提一个问题 | 你收到 "paused and NOT done"，没有生成 NOT-DONE 文件；回答后 worker 完成，done command 通过 | worker 的输出和 `aes-task.sh show` 的结果 | Pending |

### Known Limits And Unobserved Behaviour

- 没有用真实 Orca worker 跑过；第 4 项就是为此准备的，也可以留到之后的 FishCam 试点。
- 升级后的项目里，没有用 `approve` 批准过的任务不能 `set`；`aes-upgrade.py plan` 会提示有几个这样的任务（来自 #11），需要你逐个运行一次 `approve`。

### Feedback Format

- Failed check:
- Actual result:
- Expected result:
- Reproduction frequency:
- Screenshot, recording, or error output:
- Additional context:

### Acceptance Decision

- Decision: Pending
- Decision authority: User
- Agent-acceptance evidence: Not applicable; acceptance authority is User
- User notes: Status: Not yet provided

## Final Status

- Spec Fit: Pass, one P3 note
- Project Standards: Pass, one judgement note
- NOT-DONE file: None
- Acceptance: Pending QA
- Acceptance authority: User
