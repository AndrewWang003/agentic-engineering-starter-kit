# Task Contract

## Task ID And Name

`2026-12-18-orca-slim`: Cut AESK down to the parts Orca does not already provide.

## Task State And Authorization

- Contract: Accepted
- Execution: Authorized (implemented; awaiting acceptance)
- Approved: by the user in chat on 2026-12-18 ("嗯哪 你来开始做", after the recommendation to keep only the task contract, review, CI check, guardrails, and requirement Skills)
- Acceptance: Pending QA
- Acceptance authority: User
- Checkpoint commits: Authorized on branch `aesk-slim`; no push or pull request without the user's yes
- Authorized slice or scope: The whole slimming below
- Next gate before implementation or continuation: User acceptance; push and pull request only when the user says so

## Background And Goal

- Background: Orca already runs workers in their own worktrees, with task dependencies, `ask` and `reply`, decision gates, `worker_done` reports, and wake-up instead of polling. AESK duplicated that in seven role files and made its Claude Code hooks fit Orca with `set`, `approve`, `pause`, frozen scope, and scope fingerprints: 48 of the kit's 56 commits since 2026-12-17. No local project has the hooks installed.
- Goal: Keep what Orca lacks (task contract with Allowed files and done command, evidence-based review, user-owned decisions, requirement Skills) and enforce scope at pull request time instead of per edit.
- Expected behaviour:
  1. The kit no longer contains `templates/claude/hooks/aes/`, `tools/aes-upgrade.py`, the upgrade and enforcement references, their regression tests, or the role files other than the reviewer.
  2. `templates/github/scripts/aesk-task-check.sh <task> <base-ref>` fails when the contract has no Allowed files, no done command, or no `Approved: by` line, when a changed file is outside Allowed files (the task's own files and `DEVELOPMENT.md` are always allowed), or when the done command fails; otherwise it passes. The CI workflow template calls it, and a worker can run it before `worker_done`.
  3. `.agents/roles/README.md` gives the Orca worker brief and who decides what in about one screen.
  4. Skills, templates, `AGENTS.md`, `README.md`, `PROJECT.md`, `DEVELOPMENT.md`, and `CHANGELOG.md` no longer mention the removed files or commands.

## Scope And Done

- Allowed files (one path or glob per line below, indented; changing any other file is a scope expansion):
  - `.agents/`
  - `templates/`
  - `tools/`
  - `examples/`
  - `AGENTS.md`
  - `README.md`
  - `PROJECT.md`
  - `CHANGELOG.md`
  - `DEVELOPMENT.md`
- Done command (one command whose passing output proves the task is done): `bash examples/regression-tests/task-check-test.sh && ! grep -rnE "aes-task\.sh|aes-ci-check|aes-upgrade|dispatcher\.md|dev-worker\.md|routing-maintainer|enforcement\.md|references/upgrade\.md|Model Routing" --exclude-dir=.git --exclude-dir=tasks --exclude-dir=docs --exclude=CHANGELOG.md --exclude="development log.md" .`
- Acceptance check: the user reads the diff and the new Orca page and runs one real Orca task in a managed project with the slim kit.

## Out Of Scope

- The uncommitted hook fixes on branch `fix-hook-review-gaps` stay where they are.
- Historical records (`tasks/`, `docs/`, `development log.md`, older `CHANGELOG.md` entries) are not rewritten.
- Managed projects such as FishCam are not changed.
