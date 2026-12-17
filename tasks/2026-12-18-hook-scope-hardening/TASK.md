# Task Contract

## Task ID And Name

2026-12-18-hook-scope-hardening — Subfolder projects, approval bound to the approved scope, and complete removal steps

## Task State And Authorization

- Contract: Accepted
- Execution: Authorized by the user in chat on 2026-12-18 ("嗯哪 提交。 然后继续 456", items 4 to 6 of the 2026-12-18 review)
- Acceptance: Accepted by the user in chat on 2026-12-18 ("这个可以提交 合并 推送了")
- Acceptance authority: User
- Checkpoint commits: Not authorized for this task yet; the user decides after review
- Next gate: User acceptance after `review-task`

## Risk And Delivery Profile

- Risk tier: Medium. Hooks are copied into managed projects; item 5 tightens when they block.
- Base state: branch `fix-hook-rule-conflicts` at `3eb19c2`, clean.
- Isolation: same branch, separate commit.
- Security validation triggers: Permissions (who may change a task's scope). No credentials, dependencies, or network.
- Delivery method: Reviewable local branch.

## Background

From the 2026-12-18 review:

4. A project in a subfolder of a Git repository is misjudged: `git status --porcelain` and `git diff --name-only` give repository-relative paths (`app/src/a.txt`) while Allowed files are project-relative (`src/a.txt`), so every change counts as out of scope. Two AES projects in one repository would also share one active-task file.
5. Approval is not bound to what was approved: the task file is always writable, so an agent can change its Allowed files or done command after approval, and a new session enforces the new scope with the old approval still valid. The CI backstop does not check approval at all.
6. The README's "How To Stop Using The Kit" lists four files; removing the hooks' scripts without their settings entries leaves every session reporting a missing hook script.

## Expected Behaviour

- In a project that is a subfolder of a repository, the hooks and the CI check compare project-relative paths and ignore changes outside the project folder. Each project folder in one repository keeps its own active task; a project at the repository root keeps the existing file names.
- `approve` records a fingerprint of the Allowed files and done command on the `Approved` line. When the current scope no longer matches it, `set` refuses, edits outside the task's own files are blocked, finishing is blocked (unless paused), session start says so, and `check` reports it; the user runs `approve` again to accept the new scope. Approvals without a fingerprint (older format) keep working.
- The CI check fails when the task has no recorded approval or its scope no longer matches the fingerprint.
- The README lists every file AES adds and says to uninstall the hook entries before deleting the scripts.

## Allowed Scope

- Allowed files (one path or glob per line below; changing any other file is a scope expansion):
  - `templates/claude/hooks/aes/*`
  - `templates/TASK.template.md`
  - `examples/regression-tests/enforcement-hooks-test.sh`
  - `examples/regression-tests/enforcement-hooks.md`
  - `.agents/skills/start-project/references/enforcement.md`
  - `.agents/roles/*`
  - `README.md`
  - `CHANGELOG.md`
- Allowed behaviour changes: the three listed above.

## Forbidden Scope

- No uninstall script (a new script needs separate approval); removal stays documented steps.
- No rule shortening; that is a later task.

## Acceptance Criteria

- Each expected behaviour has a regression check, and every existing check still passes.
- `enforcement.md` and the README describe the new behaviour.

## Required Validation

- Done command (one command whose passing output proves the task is done): `bash examples/regression-tests/enforcement-hooks-test.sh && bash examples/regression-tests/aes-upgrade-test.sh`

## Status

Contract: Accepted; Execution: Authorized; Acceptance: Accepted
