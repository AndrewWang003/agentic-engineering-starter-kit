# Task Contract

## Task ID And Name

2026-12-18-hook-rule-conflicts — Make the enforcement hooks agree with the written rules on approval state, pausing, and edits without a task

## Task State And Authorization

- Contract: Accepted
- Execution: Authorized by the user in chat on 2026-12-18 ("好，开一个新分支先修前三条", after a review listing the three conflicts below)
- Acceptance: Accepted by the user in chat on 2026-12-18 ("这个可以提交 合并 推送了")
- Acceptance authority: User
- Checkpoint commits: Not authorized (the user asked for a branch, not commits); changes stay uncommitted on `fix-hook-rule-conflicts` until the user decides
- Next gate: User acceptance after `review-task`

## Risk And Delivery Profile

- Risk tier: Medium. The hooks are copied into managed projects by `tools/aes-upgrade.py`; a mistake there blocks or loosens enforcement in every project.
- Base state: branch `orca-parallel-readiness` at `6f62a51`, clean (itself unmerged and awaiting acceptance).
- Isolation: Branch `fix-hook-rule-conflicts`.
- Security validation triggers: Permissions (what an agent may edit and when it may stop). No credentials, dependencies, or network.
- Delivery method: Reviewable local branch; the user decides on push and pull request.

## Background

A review on 2026-12-18 found three places where following the written rules makes the hooks fail:

1. `contract.md` and the README tell the agent to move `Execution` to `In progress` or `Paused`, but the hooks treat `- Execution: Authorized by ... (aes-task.sh approve)` as the approval record. Updating the state erases the approval, and `aes-task.sh set` then refuses the task. `approve` also writes `Contract: Approved`, while the rules use `Draft | Accepted`.
2. The rules say to stop and ask the user on a scope change, product decision, missing authority, or failed gate. While the task has changes and the done command fails, the `Stop` hook blocks finishing three times and then records the task as NOT done. Asking a question costs three wasted turns and leaves a false failure record.
3. With no active task, only `tasks/` and `DEVELOPMENT.md` may be edited. The spec agent (`PROJECT.md`, `ARCHITECTURE.md`, decision records), `grill-mode` (`CONTEXT.md`, ADRs), the merge agent (`VER`, conflict resolution), and the upgrade record (`AGENTIC_ENGINEERING.md`) are all blocked, and the rule "small, low-risk work: proceed directly" cannot be followed.

## Goal

An agent that follows the written rules is never blocked or recorded as failed by the hooks for doing so, and the hooks still enforce what they enforced before.

## Expected Behaviour

- `approve` writes a separate `- Approved: by <who> on <when> (aes-task.sh approve)` line and sets `Contract: Accepted` and `Execution: Authorized`. The agent may then change `Execution` freely; `set` still accepts the task. Tasks approved in the old format (`- Execution: Authorized by ... (aes-task.sh approve)`) keep working, and the upgrade tool counts both formats as approved.
- An agent that must stop and ask the user writes the question to the task's PAUSED file (`<task folder>/PAUSED.md`, or `<task>.PAUSED.md` beside a single-file task). The `Stop` hook then lets it stop without running the done command and without writing NOT-DONE, tells the user the task is paused and why, and still blocks changed files outside the Allowed files. Session start shows the pause; CI and `review-task` treat a paused task as not done. The agent removes the file once the user answers.
- With no active task, the files listed in `.claude/aes-no-task-files.txt` (or, when that file does not exist, a built-in list: `PROJECT.md`, `ARCHITECTURE.md`, `CONTEXT.md`, `AGENTIC_ENGINEERING.md`, `VER`, `docs/adr/`) may be edited besides `tasks/` and `DEVELOPMENT.md`. Source code still needs an approved task, which the rules for small work now say.

## Allowed Scope

- Allowed files (one path or glob per line below; changing any other file is a scope expansion):
  - `templates/claude/hooks/aes/*`
  - `templates/TASK.template.md`
  - `templates/TASK-SMALL.template.md`
  - `templates/AGENTS.template.md`
  - `tools/aes-upgrade.py`
  - `examples/regression-tests/enforcement-hooks-test.sh`
  - `examples/regression-tests/aes-upgrade-test.sh`
  - `examples/regression-tests/enforcement-hooks.md` (added during implementation: the scenario list the test script documents)
  - `.agents/skills/start-task/SKILL.md`
  - `.agents/skills/start-task/references/contract.md`
  - `.agents/skills/review-task/SKILL.md`
  - `.agents/skills/start-project/references/enforcement.md`
  - `.agents/skills/start-project/references/upgrade.md`
  - `.agents/roles/*`
  - `README.md`
  - `CHANGELOG.md`
- Allowed behaviour changes: the three listed above.

## Forbidden Scope

- No other review findings (subfolder projects, approval bound to content, uninstall docs, rule shortening); those are later tasks.
- No change to what the hooks block while a task is active, except allowing the task's own PAUSED file.

## Acceptance Criteria

- Each expected behaviour above has a regression check in `examples/regression-tests/enforcement-hooks-test.sh` or `aes-upgrade-test.sh`, and every existing check still passes.
- The written rules (`start-task`, `contract.md`, templates, `enforcement.md`, `review-task`, roles, README) describe the new behaviour and no longer contradict the hooks on these three points.

## Required Validation

- Done command (one command whose passing output proves the task is done): `bash examples/regression-tests/enforcement-hooks-test.sh && bash examples/regression-tests/aes-upgrade-test.sh`
- `bash -n` on every hook script; `shellcheck` when available.

## Status

Contract: Accepted; Execution: Authorized; Acceptance: Accepted
