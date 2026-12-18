# Task Contract

## Task ID And Name

`2026-12-18-issue-pointer-and-parallel-split`: Connect GitHub issues to the task flow as thin pointers, and let `to-spec` split work into parallel contracts for Orca.

## Task State And Authorization

- Contract: Accepted
- Execution: Authorized (implemented; awaiting acceptance)
- Approved: by the user in chat on 2026-12-18 ("你直接来做吧", after the review that recommended grill-me → to-spec → approval → pointer issue → Orca, a parallel split in `to-spec`, and a slimmer feature issue form)
- Acceptance: Pending QA
- Acceptance authority: User
- Checkpoint commits: Authorized by the user in chat on 2026-12-18 ("你直接合并到main"): first merged directly into `main`; at the user's request that merge was reverted and the change goes through a pull request from `aesk-issues-parallel-pr`
- Authorized slice or scope: The whole change below
- Next gate before implementation or continuation: User acceptance, including re-approval of the corrected done command ; the user merges the pull request

## Background And Goal

- Background: The user wants grill-me for discussion, GitHub issues for tracking, a written spec, and Orca for parallel work. The review on 2026-12-18 found that issues are a dead end: no Skill creates them, `to-spec` forbade publishing to an issue tracker, the Orca brief never mentions them, and `feature.yml` repeats Allowed files, done command, and scenarios that the task check reads only from `TASK.md`, so the two drift. It also found that `to-spec` writes one contract with sequential slices, while the Orca page assumes several contracts with disjoint Allowed files that nobody is told to produce.
- Goal: One flow: grill-me → to-spec (one or several contracts) → the user approves → one pointer issue per contract → one Orca worker per contract → a draft pull request that closes the issue.
- Expected behaviour:
  1. `to-spec` writes one contract per independently runnable piece when the work should run in parallel, with disjoint Allowed files and a `Depends on` line, and still writes one contract with sequential slices otherwise.
  2. `TASK.md` stays the only source for Allowed files, done command, and scenarios. The feature issue form asks only for the spec path, goal, dependencies, size, and UI flag; the bug form is an intake form without Allowed files.
  3. `.agents/roles/README.md` says: after the user's approval, and only with it, the coordinator creates one issue per contract (when the project uses GitHub), records `- Issue: #N` in the contract, creates the worker worktree linked to the issue, and the worker's pull request carries `Closes #N` and `Task: tasks/<task>`.
  4. Both task templates have `- Issue:` and `- Depends on:` lines; the task check ignores them.
  5. README, `DEVELOPMENT.md`, and `CHANGELOG.md` describe the flow; `DEVELOPMENT.md` no longer calls `aesk-slim` an unmerged branch.

## Allowed Scope

- Allowed files (one path or glob per line below, indented; changing any other file is a scope expansion):
  - `.agents/skills/to-spec/SKILL.md`
  - `.agents/skills/start-task/SKILL.md`
  - `.agents/roles/README.md`
  - `templates/TASK.template.md`
  - `templates/TASK-SMALL.template.md`
  - `templates/github/ISSUE_TEMPLATE/feature.yml`
  - `templates/github/ISSUE_TEMPLATE/bug.yml`
  - `templates/github/pull_request_template.md`
  - `examples/regression-tests/to-spec-parallel-split.md`
  - `README.md`
  - `CHANGELOG.md`
  - `DEVELOPMENT.md`
- Forbidden scope: the task check script and its test, new Skills, new scripts, creating real GitHub issues or labels.

## Required Validation

- Done command (one command whose passing output proves the task is done): `bash examples/regression-tests/task-check-test.sh && ! grep -qE "id: (allowed-files|done-command|scenarios)" templates/github/ISSUE_TEMPLATE/feature.yml templates/github/ISSUE_TEMPLATE/bug.yml && grep -q "Depends on" .agents/skills/to-spec/SKILL.md && grep -q -- "--issue" .agents/roles/README.md && grep -q "^- Issue:" templates/TASK.template.md && grep -q "^- Issue:" templates/TASK-SMALL.template.md && ruby -ryaml -e 'ARGV.each { |f| YAML.load_file(f) }' templates/github/ISSUE_TEMPLATE/*.yml`
- Other required checks: the task check run on this task against `main`.
- Deviation: the done command first grepped the bare words `allowed-files|done-command|scenarios`, which also match the Feature form's description text that says scenarios live in the contract. It now matches only the field ids (`id: ...`). Same intent, but a changed done command needs the user's re-approval.

## Facts And Unknowns

- Confirmed facts: `orca worktree create` takes `--issue <number>` and `--reference <url>`; `orca reference add` attaches issue URLs to an existing worktree. The task check reads only the `- Allowed files` list, the `- Done command` line, and the `- Approved: by` line.
- Assumptions: projects that do not use GitHub skip the issue step without losing anything.
- Open questions: none blocking. Whether issue creation should be automated further is left to a live Orca run.

## Status

Contract: Accepted; Execution: Implemented; Acceptance: Pending QA (review in REVIEW.md)
