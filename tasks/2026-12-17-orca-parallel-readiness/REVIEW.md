# Task Review

## Task Summary

Made the hooks and role files hold when an Orca coordinator runs several workers in parallel: only approved tasks can be started, a batch of tasks can be approved with one `yes`, the roles no longer claim powers the hooks deny, and the roles map to Orca.

## Files Changed

- Hooks: `templates/claude/hooks/aes/aes-task.sh` (`set` requires recorded approval, batch `approve`, `check` reports approval), `aes-session-start.sh` and `aes-pre-tool-use.sh` (hint text only).
- Tests: `examples/regression-tests/enforcement-hooks-test.sh`, `examples/regression-tests/enforcement-hooks.md`.
- Docs: `.agents/skills/start-project/references/enforcement.md`, `.agents/skills/start-task/SKILL.md`, `templates/TASK.template.md`.
- Roles: `.agents/roles/README.md` (authority note, Running On Orca), `dispatcher.md`, `dev-worker.md`, `merge.md`, `spec.md`, `routing-maintainer.md`.
- Template: `templates/AGENTS.template.md` (Model Routing table; dev workers leave `DEVELOPMENT.md` to the merge agent).
- Upgrade (addendum): `tools/aes-upgrade.py` (approval warning), `examples/regression-tests/aes-upgrade-test.sh`, `examples/regression-tests/aes-upgrade.md`, `.agents/skills/start-project/references/upgrade.md`.
- Status: `DEVELOPMENT.md`, `CHANGELOG.md`, this task's `TASK.md` and `REVIEW.md`.

## Review Baseline

- Reference: `main` at `7ccd0513992b6c725fc4fd1c274224eceea1be29` (equal to `origin/main`, clean), compared with the working tree on branch `orca-parallel-readiness`.
- Baseline confirmed: Yes.

## Spec Fit

### Findings

- All four acceptance criteria are met (table below). Every changed file is in Allowed files (scripted comparison found none outside).
- No runtime, scheduler, or script that drives Orca was added; the Orca mapping is a table in Markdown that points to Orca's own guide for syntax.
- Acceptance states of earlier tasks were not changed; `DEVELOPMENT.md` lists them as pending for the user.

### Summary

Pass.

## Project Standards

### Findings

- P2, behaviour change for existing projects (resolved by addendum): after upgrading, a managed project's tasks that were approved in chat, not through `approve`, can no longer be `set`; the user must run `approve` once. A task that is already active keeps working, because the hooks check approval only at `set` time. `tools/aes-upgrade.py plan` now warns how many complete, not-yet-accepted tasks lack recorded approval, and `upgrade.md` tells the user what to run.
- P3: batch `approve` writes the task files one after another. If a later write fails, earlier tasks stay approved and the error names the failed file. Acceptable for a local, user-run command.
- P3: the approval line is plain text; a deliberate forgery is not stopped, only made visible in the diff. Accepted up front in the contract.
- `README.md` does not mention the Orca section; `CHANGELOG.md` and `.agents/roles/README.md` carry it. Not changed (outside Allowed files).

### Summary

Pass.

## Acceptance Criteria Results

| Criterion | Result | Evidence |
| --- | --- | --- |
| 1. `set` refuses unapproved and accepts approved; batch `approve` with one `yes` sets nothing; single `approve` still sets | Pass | New checks in `enforcement-hooks-test.sh`: refusal, hand-written approval refused, `check` reports, accepted after `approve`, batch, refused batch approves none, worker sets a committed approved task in a worktree |
| 2. Existing hook and upgrade checks still pass | Pass | `enforcement-hooks-test.sh` (115 checks) and `aes-upgrade-test.sh` pass, also under macOS `/bin/bash` 3.2 |
| 3. No role grants a power the hooks deny; routing table is findable | Pass | Cross-read: the dispatcher now routes scope changes to the user, dev workers `set` and never edit approval, and the spec agent never writes approval lines; the dispatcher and routing maintainer cite the Model Routing table in `AGENTS.template.md` |
| 4. `DEVELOPMENT.md` makes no false claim | Pass | Remote, merged pull requests, pending tasks, and next steps are current |

## Commands And Tests Run

| Command or Check | Result | Notes |
| --- | --- | --- |
| `bash examples/regression-tests/enforcement-hooks-test.sh` | Pass | Run before the test update: the old fixtures failed against the new `set` (expected RED) |
| `bash examples/regression-tests/aes-upgrade-test.sh` | Pass | 54 checks, including the new approval warning and its absence without `--hooks` |
| `git diff --check main` | Pass | |
| `quick_validate.py` on `start-task` and `start-project` | Pass | |
| `bash -n` on all hook scripts | Pass | `shellcheck` is not installed; not run |

## Unverified Areas

- `approve` was exercised through a pseudo-terminal in tests, not typed by a person.
- No live Orca Run used the new mapping; Orca command names were checked against `orca orchestration --help` (Orca 1.4.312), not executed.
- Codex and Gemini workers do not run the hooks; for them only CI enforces scope, and CI does not check approval.

## Remaining Risks

- Projects upgrading must run `approve` once for each unaccepted task approved in chat; the plan warns them.
- The Orca mapping may need adjusting after the first real multi-worker Run.

## Manual Acceptance Handoff

### 验收目标

确认在 Orca 上并行跑多个 worker 时，worker 只能启动你批准过的任务；你可以一次批准多个任务；角色文件的说法和 hooks 的实际行为一致。自动化测试已经覆盖了 `set`、`approve`、worktree 中的行为。

### 准备

1. 在一个已安装 AES hooks 的项目里（例如 FishCam），把这个分支的 `templates/claude/hooks/aes/aes-task.sh` 拷到 `.claude/hooks/aes/`，或者在临时目录跑 `bash examples/regression-tests/enforcement-hooks-test.sh`。

### 检查清单

| 检查 | 操作 | 预期 | 结果 |
| --- | --- | --- | --- |
| 未批准不能开始 | 写一个任务文件，运行 `aes-task.sh set tasks/<任务>` | 被拒绝，提示你运行 `approve` | 待定 |
| 批量批准 | 在自己的终端运行 `aes-task.sh approve tasks/A tasks/B`，输入 `yes` | 两个文件都写入批准行；`show` 显示没有活动任务 | 待定 |
| worker 启动 | 提交这两个文件后新建 worktree，在里面 `set tasks/A` | 成功，只能改 A 的 Allowed files | 待定 |
| 角色说明 | 读 `.agents/roles/README.md` 的 Running On Orca 和 `dispatcher.md` | 和你在 Orca 里的实际用法一致 | 待定 |

### 已知限制

- 批准行是纯文本，故意伪造拦不住，只会在 diff 里暴露。
- 旧项目里在聊天中批准的任务，升级后需要你再跑一次 `approve`。

### 验收决定

- Decision: Pending
- Decision authority: User

## Final Status

Implemented and reviewed; `Acceptance: Pending QA` for the user.
