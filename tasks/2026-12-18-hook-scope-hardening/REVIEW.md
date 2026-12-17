# Task Review

## Task

`tasks/2026-12-18-hook-scope-hardening/TASK.md`. Baseline: `fix-hook-rule-conflicts` at `3eb19c2`; comparison is the uncommitted working tree.

## What Changed

- `aes-lib.sh`: `aes_prefix` and `aes_git_file` (per-project state file names; unchanged names at the repository root); `aes_changed_files` limits `git status` to the project folder and strips its prefix; `aes_scope_fingerprint`, `aes_approved_fingerprint`, `aes_scope_unapproved`.
- `aes-task.sh`: `approve` writes `, scope <fingerprint>` on the `Approved` line; `set` refuses a changed scope; `check` reports it; state files go through `aes_git_file`.
- `aes-pre-tool-use.sh`, `aes-stop.sh`, `aes-session-start.sh`: a changed scope fails closed like an incomplete task (the PAUSED note still lets the agent stop); `aes-stop.sh` uses `git diff --relative`.
- `aes-ci-check.sh`: requires recorded approval, checks the fingerprint, compares paths with `git diff --relative`.
- Docs: `enforcement.md` (fingerprint, new "Projects In A Subfolder" section, known limits, uninstall order), README (state block, rewritten "How To Stop Using The Kit"), dispatcher role, regression scenario list, CHANGELOG, `DEVELOPMENT.md`.
- Tests: 16 new checks (142 to 158), one updated for the fingerprint.

## Spec Fit

| Acceptance criterion | Result | Evidence |
| --- | --- | --- |
| Subfolder project: project-relative paths, outside changes ignored, separate active task per project, CI too | Pass | the five "subfolder:" checks |
| Approval bound to scope: set, check, edits, finishing, session start; re-approval accepts; older approvals unaffected | Pass | the eight "scope:" checks; older-format tasks (`tasks/t1`, `T012-login`) still pass every existing check |
| CI fails without recorded approval or on a changed scope | Pass | "ci: a task without recorded approval fails", "ci: says the approval is missing"; changed scope goes through the same `aes_scope_unapproved` as `set` |
| README lists every AES file and the uninstall order | Pass | cross-read against `initialization.md`'s created-file list |

Against the previous commit's hooks, 11 of the new checks fail (run in a temporary worktree at `3eb19c2` with the new test script), so they test the change and not the fixture.

## Project Standards

- Bash 3.2: the suite passes with `/bin/bash` 3.2.57 for the runner and every hook.
- P2 (behaviour change for existing projects, documented in CHANGELOG): the CI check now fails for tasks approved only in chat. They need one `aes-task.sh approve`. The CI workflow is opt-in, and the upgrade plan already counts such tasks.
- P3: the fingerprint is a Git blob hash of the parsed scope, a checksum and not a signature; `enforcement.md` says so.
- P3: the CI workflow template does not set `working-directory`; a subfolder project must add it, as `enforcement.md` now says. The template was outside this task's Allowed files.

## Commands Run

- `bash examples/regression-tests/enforcement-hooks-test.sh`: All enforcement hook checks passed (158), also with Bash 3.2 forced.
- `bash examples/regression-tests/aes-upgrade-test.sh`: All upgrade checks passed.
- Same test script against the hooks at `3eb19c2`: 11 FAIL, as expected.

## Not Verified

- A live Claude Code session opened on a subfolder project (the tests drive the hooks with the same JSON and `CLAUDE_PROJECT_DIR`).
- The CI workflow on GitHub.

## Acceptance

Acceptance authority: User. `Acceptance: Accepted` (the user asked to commit, merge, and push on 2026-12-18).
