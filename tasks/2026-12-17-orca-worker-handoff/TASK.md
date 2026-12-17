# Task Contract

## Task ID And Name

`2026-12-17-orca-worker-handoff`: Make the AES hooks and role files work for dev workers started by an external orchestrator such as Orca.

## Task State And Authorization

- Contract: Accepted
- Execution: Paused (slices 1 to 3 complete; authorized by the user in chat on 2026-12-17)
- Acceptance: Pending QA
- Acceptance authority: User
- Authorized slice or scope: Slices 1 to 3, including the stricter `set` and the new `pause` power
- Next gate before implementation or continuation: User acceptance after review; push and pull request only when the user says so

This repository does not install its own hooks, so approval is given in chat, not with `aes-task.sh approve`.

## Risk And Delivery Profile

- Risk tier: Medium
- Risk drivers: Changes the enforcement hooks that `start-project` and `tools/aes-upgrade.py` copy into managed projects; `set` becomes stricter, so an existing flow that sets an unapproved task will be refused; `pause` gives the hooks a new power (letting one stop through without the done command), which `AGENTS.md` lists as approval-required.
- Base state: branch `orca-worker-handoff` from `main` at `7ccd051`; on 2026-12-17 rebased onto `orca-parallel-readiness` at `6f62a51` (pull request #11), see Rebase Addendum.
- Isolation: Branch
- Security validation triggers: Permissions (the hooks are a permission boundary for agents). No credentials, dependencies, or network access.
- Delivery method: Pull request to `main`; the user merges.
- Repair and stop conditions: Stop if a regression test fails twice for the same reason without new evidence, if a fix needs a file outside Allowed files, or if the pause design turns out to let a worker skip the done command at task completion.

## Checkpoint Commit Policy

- Checkpoint commits: Authorized
- Commit boundary: After each complete verified vertical slice
- Base branch and commit: `main` at `7ccd051`
- Relevant pre-existing changes: None tracked; `.superpowers/` is ignored and stays untouched.
- Commit-message convention: Short imperative subject, as in recent history.

Permission to edit does not authorize commits. Never include unrelated or unverified user changes in a checkpoint.

## Background

The 2026-12-17 workflow review found three gaps that block running AES-managed projects with an external orchestrator such as Orca, where a dispatcher starts one dev worker per issue in its own worktree:

- a. A new worktree has no active task, so a worker can edit only `tasks/` and `DEVELOPMENT.md`. `dispatcher.md` does not say how a worker's task becomes active, and `aes-task.sh set` does not check that the task was approved.
- b. A worker that asks the dispatcher a question mid-task and ends its turn hits the `Stop` hook, which runs the done command, blocks up to three times, and then writes a false `NOT-DONE` file.
- c. `dispatcher.md` lets the dispatcher answer a worker's request to touch a file outside Allowed files, but the hooks freeze scope per session, so a message to the running worker cannot widen its scope.

## Confirmed Facts

- `aes-task.sh set` checks only that the task has Allowed files and a done command (`templates/claude/hooks/aes/aes-task.sh`, `set)` branch); it does not read the approval fields.
- `approve` writes `- Execution: Authorized by <who> on <when> (aes-task.sh approve)` and refuses without a terminal.
- A new worktree starts with no active task, and code edits there are blocked until a task is set (regression test "a new worktree starts with no active task").
- With no task active at session start, the scope is frozen on first use after `set` (`aes_check_frozen_scope`), so a worker can activate its task within its own session.
- The `Stop` hook runs on every stop while the active task has changes, blocks while the done command fails, and writes the `NOT-DONE` file on the fourth blocked attempt (`aes-stop.sh`).
- Widening Allowed files mid-session blocks edits until a new session (`AES_SCOPE_CHANGED_MSG`).
- `.agents/roles/dispatcher.md` says the dispatcher "Answers a worker's request to touch a file outside Allowed files"; `dev-worker.md` says "Ask the dispatcher instead."
- Both regression scripts pass at `7ccd051`.

## Goal

A dispatcher can start a dev worker in a fresh worktree on an approved task, the worker can ask questions mid-task without a false `NOT-DONE`, and a scope change follows one documented path that matches what the hooks enforce.

## User Value

Lets the user run two or three dev workers in parallel through Orca without running a command in every worker's terminal, without false failure records, and without an unapproved task becoming active.

## Current Behaviour

See Background a to c.

## Expected Behaviour

1. (Superseded by `2026-12-17-orca-parallel-readiness`; see Rebase Addendum.) `aes-task.sh set <task>` refuses a task whose `- Execution:` line does not start with `Authorized` or `In progress`, and says the user must approve it first. It still refuses a task without Allowed files or a done command.
2. A dev worker whose brief names an approved task runs `aes-task.sh set <task>` as its first step and can then edit its Allowed files in the same session.
3. `aes-task.sh pause "<reason>"` records a one-shot pause for the active task in this worktree. The next stop skips the done command, still blocks on changed files outside Allowed files, does not write or count toward `NOT-DONE`, and tells the user the task is paused and not done, with the reason. The pause is used up by that stop; the following stop runs the normal checks.
4. `pause` without a reason, or with no active task, is refused.
5. Role files describe the Orca path: the spec agent writes one task contract per issue; the dispatcher starts a worker only for an approved contract present on the worker's base branch and names it in the brief; a worker that must ask runs `pause` before ending its turn; a scope change is approved by the user, recorded in the contract, and continued in a new agent session in the same worktree, never by a message to the running session.

## Specification Summary

Two small hook changes (`set` approval check, one-shot `pause`) plus role-file and reference wording. No new script, dependency, or orchestrator-specific code: the hooks stay orchestrator-agnostic, and role files name Orca only as an example.

## Implementation Decisions

- Approval check reads the task file's `- Execution:` line; accepted prefixes are `Authorized` and `In progress`, matching the states in `references/contract.md`. This guards against mistakes, not forgery: an agent can still edit the line, and review and the Git diff remain the check for that.
- The pause marker lives in the worktree's Git folder (`aes-pause`), like `aes-active-task`, so it is per worktree and never committed.
- `pause` does not skip the out-of-scope check.
- Existing tests that call `set` on a task without approval fields get an approval line in their fixtures.

## Tool And Observability Readiness

- Install command: Not applicable
- Development or launch command: Not applicable
- Test command: `bash examples/regression-tests/enforcement-hooks-test.sh`, `bash examples/regression-tests/aes-upgrade-test.sh`
- Build command: Not applicable
- Test interface through which the real result is observed: the hook scripts fed the JSON Claude Code sends, in a throwaway Git repository with a worktree (existing test harness)
- Codex can execute the behaviour: Yes for the hooks; Partial for the Orca path
- Codex can observe the outcome: Yes for the hooks; No for a live Orca worker in this task
- Required fixtures, sample inputs, accounts, credentials, devices, or services: None beyond `git`, `bash`, `python3`
- Relevant available Skills: `orchestration`, `orca-cli` (for the later pilot, not this task)
- Suggested missing Skills or capabilities: None
- Behaviour that will remain unverified: That Orca runs the project's Claude Code hooks inside worker sessions, and the full dispatcher-to-worker flow with real agents. Left to the planned FishCam pilot.

## Testing Interface

- Stable public behaviour or interface: `aes-task.sh` subcommands and exit codes; `aes-stop.sh` exit code and messages for given JSON input
- Comparable existing tests: `examples/regression-tests/enforcement-hooks-test.sh` (stop, set, worktree sections)

## Acceptance Scenarios

| Scenario | Given | When | Then | Priority |
| --- | --- | --- | --- | --- |
| S1 unapproved set | Task with Allowed files and done command, `Execution: Not authorized` | `set` | Exit 1, message says approval is needed, no active task | P1 |
| S2 approved set | Same task with `Execution: Authorized by ...` | `set` | Exit 0, task active | P1 |
| S3 worker self-activates | Fresh worktree, approved task committed, session started with no task | `set`, then edit an Allowed file in the same session | Edit allowed | P1 |
| S4 pause | Active task, done command failing, changes in scope | `pause "asked dispatcher"`, then stop | Stop passes, message says paused and not done, no `NOT-DONE` file | P1 |
| S5 pause is one-shot | After S4 | Stop again | Blocks on the failing done command as before | P1 |
| S6 pause keeps scope check | Active task, a changed file outside Allowed files | `pause "x"`, then stop | Stop blocks on the out-of-scope file | P1 |
| S7 pause refusals | No reason, or no active task | `pause` | Exit 1, nothing recorded | P2 |
| S8 role path | Role files and `enforcement.md` | Read | Each describes activation, pause before asking, and scope change in a new session, consistently | P2 |

## Test Strategy

| Scenario | Validation Level | Command Or Check | Notes |
| --- | --- | --- | --- |
| S1, S2 | Script | `enforcement-hooks-test.sh` new checks | Red first |
| S3 | Script | `enforcement-hooks-test.sh` worktree section | Uses the existing worktree fixture |
| S4 to S7 | Script | `enforcement-hooks-test.sh` new checks | Red first |
| S8 | Manual read plus grep | `grep -n "pause\|set " .agents/roles/*.md .agents/skills/start-project/references/enforcement.md` | Judgement in review |
| Upgrade path still works | Script | `aes-upgrade-test.sh` | Copies the changed hooks |

## Vertical Slices

| Slice | Complete Behaviour | Acceptance Criteria | Blocked By | Status | Checkpoint |
| --- | --- | --- | --- | --- | --- |
| 1 | `set` requires approval | S1 to S3 pass; `enforcement.md` and `upgrade.md` describe it | None | Superseded by pull request #11 at rebase; this commit now adds only the task contract | `6b3489a` (was `46af7db`) |
| 2 | One-shot `pause` | S4 to S7 pass; `enforcement.md` describes it | 1 | Verified: both regression scripts pass | `6a0a13b` (was `9b83dc6`) |
| 3 | Orca path in role files | S8; CHANGELOG and DEVELOPMENT updated | 2 | Verified: done command passes; S8 grep reviewed | `3ea0bdf` (was `217b752`) |

## Allowed Scope

- Allowed files (one path or glob per line below, indented; changing any other file is a scope expansion):
  - `templates/claude/hooks/aes/aes-task.sh`
  - `templates/claude/hooks/aes/aes-stop.sh`
  - `templates/claude/hooks/aes/aes-lib.sh`
  - `examples/regression-tests/enforcement-hooks-test.sh`
  - `examples/regression-tests/enforcement-hooks.md`
  - `.agents/roles/dispatcher.md`
  - `.agents/roles/dev-worker.md`
  - `.agents/roles/spec.md`
  - `.agents/skills/start-project/references/enforcement.md`
  - `.agents/skills/start-project/references/upgrade.md`
  - `CHANGELOG.md`
  - `DEVELOPMENT.md`
  - `tasks/2026-12-17-orca-worker-handoff/*`
- Allowed behaviour changes: Expected Behaviour 1 to 5 only.

## Forbidden Scope

- Orchestrator-specific code or Orca commands inside the hooks.
- New scripts, dependencies, CI workflows, or Skills.
- Changes to `approve`, the PreToolUse rules, or the CI check.
- The other review findings (routing table and `VER` templates, issue-versus-task unification beyond one line in `spec.md`, the acceptance backlog).
- Pushing or opening the pull request before the user says so.

## Acceptance Criteria

- S1 to S7 are covered by passing checks in `enforcement-hooks-test.sh`, written red first.
- Every existing check in both regression scripts still passes.
- Role files and `enforcement.md` describe the same activation, pause, and scope-change path (S8).
- `DEVELOPMENT.md` records this task, and its two stale facts (no remote; portable factory awaiting implementation) are corrected.

## Required Validation

- Done command (one command whose passing output proves the task is done): `bash examples/regression-tests/enforcement-hooks-test.sh && bash examples/regression-tests/aes-upgrade-test.sh && git diff --check main`

The enforcement hooks read the Allowed files list and the done command line exactly as written above; keep their format.
- Other required checks: `bash -n` on each changed hook script; the S8 grep.

## Workspace Hygiene

- Pre-existing worktree state: Clean; ignored `.superpowers/` left alone.
- New durable files expected from this task: `tasks/2026-12-17-orca-worker-handoff/TASK.md` and `REVIEW.md`
- Rebuildable or temporary output expected from this task: Test runs use temporary directories outside the repository.
- Task-end cleanup or retention decision: None expected.

Use a one-behaviour-at-a-time red-green loop for S1 to S7.

## Approval-Required Situations

- Scope must expand materially.
- A destructive action is required.
- A major dependency must be introduced or replaced.
- A public interface must change unexpectedly.
- A product decision cannot be safely inferred.
- The task conflicts with `PROJECT.md`.
- Acceptance criteria cannot be satisfied as written.
- Existing files outside the approved scope must be changed.
- Work uncovers a bug owned by another task or accepted behaviour boundary.
- Required security validation, isolation, or human-controlled delivery cannot be performed.
- The same failure repeats without new evidence or a quality gate cannot pass.
- A checkpoint commit would include unrelated, pre-existing, failing, or otherwise unverified changes.

## Owning Task Or Addendum

- Primary owning task: This task
- Related accepted behaviours affected: `set` behaviour from the hooks work merged in PR #8 and #10 (no task record in `tasks/`)
- Cross-task bugs or repairs: None known
- Required addendum before acceptance: Rebase Addendum (below)

## Assumptions

- Orca runs workers as Claude Code sessions in the worker's worktree, so the project's `.claude/settings.json` hooks apply there.
- (Withdrawn at rebase.) Approval in chat no longer counts: pull request #11 requires the line written by `aes-task.sh approve`, and `aes-upgrade.py plan` warns about tasks that lack it.

## Working Hypotheses

- A worker that runs Orca's `ask` and ends its turn mid-task triggers the Stop hook (Background b). Based on reading `aes-stop.sh` and Claude Code's Stop semantics; not observed with a live Orca worker.

## Open Questions

- None blocking. The approval summary asks about the stricter `set` and the new `pause` power.

## Rebase Addendum

Approved by the user in chat on 2026-12-17 ("是的 继续", after the conflict list for the two branches).

- `orca-parallel-readiness` (pull request #11) implements the approval check for `set` more strictly: only the line `aes-task.sh approve` writes counts. This task's looser check (`Authorized` or `In progress`) is dropped; S1 and S2 are now covered by #11's tests, and an `Authorized by t (test fixture)` line no longer counts as approval.
- Kept from this task: the one-shot `pause` (S4 to S7), the `pause` wording in `enforcement.md`, the worker's pause-before-waiting rule, and "a scope change continues in a new session in the same worktree" (S8).
- Taken from #11: `set` refusal text and usage (with `pause` added), batch `approve`, spec-agent and `DEVELOPMENT.md` ownership wording.
- Delivery: this branch is stacked on #11. Merge #11 first; if #11 is squash-merged, rebase this branch on the new `main` again.

## Status

Contract: Accepted; Execution: Paused; Acceptance: Pending QA
