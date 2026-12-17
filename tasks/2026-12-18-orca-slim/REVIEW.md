# Task Review: 2026-12-18-orca-slim

## Task And Baseline

- Branch `aesk-slim` from `main` at `a5b8a3b`, in its own worktree; the uncommitted hook fixes on `fix-hook-review-gaps` were not touched.

## Spec Fit

| Expected behaviour | Evidence | Result |
| --- | --- | --- |
| 1. Hooks, upgrade tool, enforcement and upgrade references, their tests, and six role files removed | `git diff --stat main`: 43 files, +133 / -2416 lines; kit files (Skills, roles, templates, tools, examples, `AGENTS.md`, `README.md`) 3967 to 1810 lines | Pass |
| 2. `aesk-task-check.sh` fails on missing scope, done command, or approval, on out-of-scope or untracked files, and on a failing done command; passes otherwise | `task-check-test.sh`: 8 of 8, each failure for the stated reason (`VERBOSE=1`); the check also passes on this task against `main` | Pass |
| 3. One-screen Orca page with the worker brief | `.agents/roles/README.md`, 52 lines | Pass |
| 4. No stale references to removed files or commands | The done command's `grep` finds none outside history (`tasks/`, `docs/`, `CHANGELOG.md`, `development log.md`); the only mention of the old hooks is the removal step in `onboarding.md` | Pass |

## Project Standards

- One script remains, Bash 3.2 compatible, with no dependencies; each rule stays in one place (approval in `contract.md`, Orca flow in `.agents/roles/README.md`).
- The issue and workflow YAML files parse.

## Process Checks

- Allowed files: every changed file is inside them (checked by the new script).
- Checkpoint commit: one commit on `aesk-slim` after the checks passed; nothing pushed.

## Commands Run

- `bash examples/regression-tests/task-check-test.sh`: 8 passed, 0 failed.
- The contract's done command: exit 0.
- `bash templates/github/scripts/aesk-task-check.sh tasks/2026-12-18-orca-slim main`: Task check passed.

## Not Verified And Remaining Risks

- Weaker approval: the agent now writes the `Approved` line after your chat `yes`, so nothing technical stops an agent from writing it on its own. The guard is the rule plus your review of each pull request. Before, only your terminal could write it.
- No per-edit block: an agent can edit outside scope during the task. The check catches it only at self-check or pull request time.
- The CI workflow has not run on GitHub; the Orca brief has not been used in a live Run.
- `start-project` was not run end to end against the slimmed kit (`portable-project-factory.md` is a manual scenario).

## Lessons

- None beyond the task's own premise.

## Manual Acceptance Handoff

1. 读 `.agents/roles/README.md`，看 worker brief 是否就是你想交给 Orca worker 的内容。
2. 在一个托管项目（例如 FishCam）里：复制 `templates/github/scripts/aesk-task-check.sh` 到 `.github/scripts/`，写一个小任务合同，用这个 brief 让 Orca 开一个 worker，看它是否只改 Allowed files、遇到问题是否用 `ask`、最后是否跑了检查并开了 draft PR。
3. 如果需要，把 `aesk-task-check.yml` 放进 `.github/workflows/`，看 PR 上的检查结果。

## Acceptance

- Acceptance: Pending QA
- Acceptance authority: User
