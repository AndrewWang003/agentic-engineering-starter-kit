# Task Review

## Task And Baseline

- Task: `tasks/2026-12-18-orca-efficiency/TASK.md`
- Baseline (reference or comparison, and whether confirmed): `main` at `471c760` (confirmed); the changes are uncommitted in the working tree of branch `aesk-orca-efficiency`
- Files changed: `.agents/roles/README.md`, `.agents/roles/reviewer.md`, `.agents/skills/start-task/SKILL.md`, `.agents/skills/start-project/references/onboarding.md`, `templates/AGENTS.template.md`, `README.md`, `CHANGELOG.md`, `DEVELOPMENT.md`, and this task folder

## Spec Fit

Verdict: Pass

| Criterion Or Scenario | Result | Evidence |
| --- | --- | --- |
| 1. The worker brief limits reading, keeps the worker in its worktree, and no longer names `VER`; the template says the same | Pass | Brief lines 1 to 3 in `.agents/roles/README.md`; Working Rules in `templates/AGENTS.template.md`; done command's `! grep -nw VER` and `grep -q 'only when the contract names them'` |
| 2. The done command may hold focused checks when CI or merge runs the slow full suite | Pass | "Keeping Runs Cheap" in `.agents/roles/README.md`; new Implementation bullet in `start-task` |
| 3. A separate reviewer only when the contract records Medium or High risk or the user asks; the reviewer reads the CI result | Pass | Who Decides in `.agents/roles/README.md`; `reviewer.md`; `README.md` Running On Orca |
| 4. Onboarding checks ignore rules and named process conflicts; Upgrading follows the project's rule, reruns the audit, holds the CI workflow back | Pass | `onboarding.md` sections 1, 2, 4 and Upgrading steps 1 to 5; the new `git check-ignore -v` command run read-only on FishCam printed `.gitignore:8:.claude/*  .claude/skills/start-task` |
| 5. README, CHANGELOG, DEVELOPMENT describe it | Pass | See the diff |

- Changed files match `Allowed files`: yes; the task check prints "Scope: every changed file is in the Allowed files".
- Done command run, and its output: run through the task check: 8 of 8 regression cases pass, then "Task check passed."
- Planned validation covered, and deviations: the done command checks the documents for the key phrases only; whether the wording changes how agents behave is the user's acceptance check.
- Scope deviations: none. FishCam was only read; nothing was written there.

## Project Standards

Verdict: Pass with one P3 finding

- P3: `review-task` step 1 still tells every reviewer to read `PROJECT.md`, so a worker running its own review still opens it, despite the narrower brief. `PROJECT.md` is usually short, and `review-task` is outside this contract; it is left as it is and noted here.
- Found and fixed during review: the first wording said "Low risk task", but the small task template has no risk field. It now says "when the contract records Medium or High risk", so a task with no tier gets the worker's own review. The template sentence first said "opens other documents", which could have read as excluding the Skills. It now says "other project documents" and replaces the reading order only for Orca workers.
- Each rule is still defined once: the reviewer rule lives in Who Decides, and `reviewer.md` and `README.md` point to it. No new Skill, script, or dependency.

## Process Checks

- Authorization (contract, execution, checkpoint commits, next gate): the user approved drafting and executing in chat; nothing was committed until the user then said "推送并开 PR".
- Risk and delivery (tier, isolation, security validation, stop conditions, delivery): Low; documentation only, on its own branch; no security trigger.
- Observation (commands run versus behaviour exercised and observed; capability gaps): the commands were run and their output observed. Agent behaviour under the new brief was not observed, because no Orca Run took place.
- Checkpoint commits (after passing slices, task-owned only, hashes): one commit of the whole task after the task check passed, on the user's word; its hash is in the pull request.
- Workspace (durable versus temporary output, cleanup candidates): no temporary files in the repository.

## Commands Run

| Command Or Check | Result | Notes |
| --- | --- | --- |
| `bash templates/github/scripts/aesk-task-check.sh tasks/2026-12-18-orca-efficiency main` | Pass | Scope clean, 8 of 8 regression cases, key phrases present, no `VER` |
| `git -C /Users/myclaws/GIT/FishCam check-ignore -v .claude/skills/start-task .agents/roles/README.md tasks/x.md` | Hidden path found | Only `.claude/skills/start-task` is hidden (`.gitignore:8 .claude/*`); read only |
| `git merge-tree --write-tree` of this work against `origin/aesk-issues-parallel-pr` | 3 conflicts | `.agents/roles/README.md` and `start-task` merge cleanly; `README.md` (Running On Orca), `CHANGELOG.md`, and `DEVELOPMENT.md` conflict, as the contract expected |

## Not Verified And Remaining Risks

- No live Orca Run yet: whether workers really read less, and whether a Low risk task without a separate reviewer misses problems, is unobserved.
- Pull request #14 overlaps in three files; whichever merges second needs a small manual merge.

## Lessons

- Lessons learned: an upgrade route has to re-check what the original onboarding could not have known (ignore rules, process conflicts under a later orchestrator).
- Suggested project rule changes: None
- Possible reusable workflow: None

## Manual Acceptance Handoff

- 验收目标：确认这些文字改动说的就是你要的规则。自动检查只证明了文件范围正确、关键句子存在、task check 的回归测试仍然通过。
- 准备：在本仓库打开分支 `aesk-orca-efficiency` 的 diff（`git diff main`）。

| Check | User Action | Expected Result | Evidence If It Fails | Result |
| --- | --- | --- | --- | --- |
| Worker 简报 | 读 `.agents/roles/README.md` 的 Worker Brief 和 Keeping Runs Cheap | worker 只读合同和 AGENTS.md，不自己建 worktree，没有 `VER` | 哪一句不对 | Pending |
| Reviewer 规则 | 读 Who Decides 和 `reviewer.md` | 合同记了 Medium 或 High 风险才另起 reviewer；reviewer 先看 CI 结果 | 哪一句不对 | Pending |
| 升级步骤 | 读 `onboarding.md` 的 Conflict Audit、表格下的两段说明和 Upgrading | 按这些步骤升级 FishCam 时，会把它的分支、worktree、本地合并、`VER` 规则列进 Exceptions，会发现 `.claude/skills/` 被忽略，并且 CI 先不装 | 哪一步缺了或错了 | Pending |
| 实际运行 | 用新流程在 FishCam 做一个小的 Orca 任务（升级之后） | worker 不再读 DEVELOPMENT.md，也不再建第二个 worktree | worker 的输出片段 | Pending |

- 已知限制：没有真实的 Orca Run；`review-task` 第 1 步仍会读 `PROJECT.md`（P3）。
- 某项不通过时请告诉我：是哪一项、看到的是什么、期望的是什么。

## Acceptance

- Decision: Pending
- Authority: User
- Evidence or user notes: Status: Not yet provided
