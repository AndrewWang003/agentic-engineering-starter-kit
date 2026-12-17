# Task Review

## Task

`tasks/2026-12-18-hook-rule-conflicts/TASK.md`. Baseline: `orca-parallel-readiness` at `6f62a51`; comparison is the uncommitted working tree on `fix-hook-rule-conflicts`.

## What Changed

- Hooks: `aes-lib.sh` gains `aes_approval` (new `Approved` line or the older Execution-line form), `aes_pause_file` / `aes_pause_reason`, `aes_match`, the no-task file list (`aes_no_task_files`, `aes_no_task_allowed`), and `aes_frozen_allowed`. `aes-task.sh approve` writes `Contract: Accepted`, `Execution: Authorized`, and a separate `Approved` line; `check` and `set` read it through `aes_approval`. `aes-stop.sh` honours the PAUSED note (scope still checked against the session's frozen Allowed files; no done command, no NOT-DONE). `aes-pre-tool-use.sh` and `aes-session-start.sh` allow and list the no-task files; session start shows a PAUSED note; `aes-ci-check.sh` fails on one.
- `tools/aes-upgrade.py`: both approval forms count; PAUSED notes are not counted as tasks.
- Rules: task templates, `contract.md`, `start-task`, `review-task`, `enforcement.md`, `upgrade.md`, `AGENTS.template.md`, roles (dev worker, spec, dispatcher, merge), README, CHANGELOG, `DEVELOPMENT.md`.
- Tests: 27 new checks in `enforcement-hooks-test.sh` (115 to 142), 3 updated for the new approval format; the upgrade test gains a task with an `Approved` line and a PAUSED note.

## Spec Fit

| Acceptance criterion | Result | Evidence |
| --- | --- | --- |
| Approval survives `Execution` moving to `In progress` / `Paused`; older approvals still count; one `Approved` line on re-approval | Pass | checks "set: still accepts the task after Execution moves to In progress", "check: still reports the approval after Execution moves to Paused", "approve: approving again keeps one Approved line", "check: reports an approval in the older Execution-line format"; upgrade check "(an Approved line counts)", which fails when the regex is reverted (mutation run) |
| PAUSED note lets the agent stop without the done command or NOT-DONE, still blocks out-of-scope changes, is shown at session start, fails CI | Pass | the ten "pause:" checks, "scope change without a PAUSED note blocks stopping", and "ci: a paused task fails" |
| No-task files editable, source and `CLAUDE.md` still blocked, project list replaces the default, documents follow Allowed files while a task is active | Pass | the ten new "no task:" checks and "with a task, project documents follow its Allowed files" |
| Rules describe the new behaviour and no longer contradict the hooks on these points | Pass | cross-read of every file listed above; grep for the old wording finds only historical task records and generic mentions |

Scope: one file added to Allowed files during implementation (`examples/regression-tests/enforcement-hooks.md`, the scenario list the test documents), recorded in the contract. No other file outside the list changed.

## Project Standards

- Hooks stay Bash 3.2 compatible (no arrays added to `aes-lib.sh`, BSD `sed -E` only). `bash -n` passes on every hook; `shellcheck` is not installed here and was not run.
- P3: the PAUSED note is an escape from the done command. An agent could write one only to stop early. Mitigation: the user is told the reason on every such stop, CI fails and `review-task` refuses acceptance while it exists. Same trust level as the existing three-attempt give-up.
- P3: the no-task list file `.claude/aes-no-task-files.txt` is protected only by the PreToolUse hook (shell edits are not intercepted), like every other file without an active task.

## Commands Run

- `bash examples/regression-tests/enforcement-hooks-test.sh`: All enforcement hook checks passed (142).
- `bash examples/regression-tests/aes-upgrade-test.sh`: All upgrade checks passed.
- Mutation: reverting the upgrade regex makes "warns how many complete tasks set would refuse for lacking approval (an Approved line counts)" fail.
- End-to-end in a scratch repository: a task from the real `TASK-SMALL.template.md` passes `check`, `approve` in a pseudo-terminal fills the state lines, and `set` still accepts it after `Execution: In progress`.

## Not Verified

- Behaviour inside a live Claude Code session (that the `Stop` hook's `systemMessage` for a pause reaches the user as expected). The hook protocol is the same one the existing NOT-DONE message uses.

## Acceptance

Acceptance authority: User. `Acceptance: Accepted` (the user asked to commit, merge, and push on 2026-12-18).

Manual check, if wanted: in a managed project with these hooks, approve a small task, start a session, make the done command fail, ask the agent to pause with a question, and confirm that it stops after one attempt with "is paused, waiting for your answer", and that no `NOT-DONE` file appears.

## Addendum: Merge With Pull Request #12

`main` had gained #12 (`2026-12-17-orca-worker-handoff`), which added a one-shot `aes-task.sh pause "<reason>"` recorded in the Git folder. The user chose to combine it with this task's PAUSED note: `pause` now writes the task's PAUSED note, so there is one pause mechanism that session start, `review-task`, and CI all see, and it lasts until the note is removed. The Stop hook no longer reads a Git-folder flag. #12's tests were rewritten for this (the stop after a pause goes through until the note is removed, then normal checks apply), and the role files, `start-task`, and `enforcement.md` describe the same steps. All 170 enforcement checks and the upgrade checks pass after the merge, also under macOS Bash 3.2.
