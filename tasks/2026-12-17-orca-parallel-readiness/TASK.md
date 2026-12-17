# Task Contract

## Task ID And Name

2026-12-17-orca-parallel-readiness — Make the hooks and role files hold when several workers run in parallel through Orca

## Task State And Authorization

- Contract: Accepted
- Execution: Authorized by the user in chat on 2026-12-17 ("开始改", after approving the four-item change list, including the hook behaviour change)
- Acceptance: Pending QA
- Acceptance authority: User
- Checkpoint commits: Authorized as local commits on branch `orca-parallel-readiness`; no push, no pull request, no merge
- Next gate: User acceptance after `review-task`

## Risk And Delivery Profile

- Risk tier: Medium. The hook change tightens enforcement that managed projects copy through `tools/aes-upgrade.py`.
- Base state: `main` at `7ccd0513992b6c725fc4fd1c274224eceea1be29`, clean, equal to `origin/main`.
- Isolation: Branch `orca-parallel-readiness`.
- Security validation triggers: Permissions (who may start a task's execution). No credentials, dependencies, or network.
- Delivery method: Reviewable local branch; the user decides on push and pull request.

## Background

A review on 2026-12-17 found that the hooks and role files assume one agent working with the user, and break down when an Orca coordinator dispatches several workers into fresh worktrees:

- `aes-task.sh set` does not check approval, so any agent can start an unapproved task, and the session-start hint tells a worker to run it.
- `dispatcher.md` lets the dispatcher grant files outside Allowed files, but the hooks freeze scope per session and only the user can approve a change.
- `approve` takes one task, so N issues need N terminal runs.
- The roles do not map to Orca's commands, and the routing table they cite has no template.
- Every parallel pull request may edit `DEVELOPMENT.md`.
- The kit's own `DEVELOPMENT.md` is stale (it says there is no remote and lists September next steps).

## Goal

A user can approve a batch of task contracts once, an Orca coordinator can dispatch one worker per task into its own worktree, each worker can start only an approved task, and the role files tell every agent who decides what.

## Expected Behaviour

- `set` refuses a task whose file has no approval line written by `approve`, and says how to get one.
- `approve` accepts several tasks and one `yes`; it sets the active task only when given exactly one.
- `check` reports whether approval is recorded.
- `dispatcher.md` sends scope-change requests to the user; `dev-worker.md` sets its approved task and leaves `DEVELOPMENT.md` to the merge agent; `merge.md` updates `DEVELOPMENT.md`.
- `.agents/roles/README.md` maps the roles to Orca's concepts and points to `orca skills get orchestration` for exact syntax.
- `AGENTS.template.md` holds an optional Model Routing table that the dispatcher and routing maintainer cite.
- The kit's `DEVELOPMENT.md` reflects the current state.

## Scope And Done

- Allowed files (one path or glob per line below; changing any other file is a scope expansion):
  - `templates/claude/hooks/aes/aes-task.sh`
  - `templates/claude/hooks/aes/aes-session-start.sh`
  - `templates/claude/hooks/aes/aes-pre-tool-use.sh`
  - `examples/regression-tests/enforcement-hooks-test.sh`
  - `examples/regression-tests/enforcement-hooks.md`
  - `.agents/skills/start-project/references/enforcement.md`
  - `.agents/skills/start-task/SKILL.md`
  - `.agents/roles/*.md`
  - `templates/AGENTS.template.md`
  - `templates/TASK.template.md`
  - `DEVELOPMENT.md`
  - `CHANGELOG.md`
  - `tasks/2026-12-17-orca-parallel-readiness/*`
  - `tools/aes-upgrade.py`
  - `examples/regression-tests/aes-upgrade-test.sh`
  - `examples/regression-tests/aes-upgrade.md`
  - `.agents/skills/start-project/references/upgrade.md`
- Done command (one command whose passing output proves the task is done): `bash examples/regression-tests/enforcement-hooks-test.sh && bash examples/regression-tests/aes-upgrade-test.sh && git diff --check main`

## Forbidden Scope

- Any orchestration runtime, scheduler, queue, or script that drives Orca.
- New Skills, dependencies, or templates outside the listed files.
- Changing the acceptance state of earlier tasks.
- Push, pull request, or merge.

## Acceptance Criteria

1. The regression test proves: `set` refuses an unapproved task and accepts one approved by `approve`; batch `approve` updates every listed task with one `yes` and sets no active task; single `approve` still sets it.
2. Every existing hook and upgrade regression check still passes.
3. No role file grants a power the hooks deny, and every role that cites the routing table can find it.
4. `DEVELOPMENT.md` makes no false claim about remotes, tasks, or next steps.

## Required Validation

- The done command.
- Skill structure validation for `start-task` and `start-project`.
- Manual cross-read of role files against `enforcement.md` and the hooks.

## Addendum: Upgrade Warning

Approved by the user in chat on 2026-12-17 ("加提示并开 PR") after review finding P2: `tools/aes-upgrade.py plan` warns how many tasks have complete fields but no approval recorded by `approve`, because the updated `set` refuses them. The four files above (`tools/aes-upgrade.py` and the upgrade test, its description, and `upgrade.md`) were added to Allowed files for this. Pushing the branch and opening a pull request are authorized; merging is not.

## Known Limit Accepted Up Front

The approval line is plain text in the task file. `set` stops an agent that starts a task by mistake or by following a hint; it cannot stop one that deliberately writes a forged line. The forged line would show in the diff that review and CI read.

## Status

Contract: Accepted; Execution: Authorized; Acceptance: Pending QA
