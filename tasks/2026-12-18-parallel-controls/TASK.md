# Task contract — parallel controls

- Contract: Accepted
- Execution: In progress
- Approved: by the user on 2026-12-18 in chat, accepting the review recommendations and requesting their implementation
- Acceptance: Pending QA
- Acceptance authority: User
- Checkpoint commits: Authorized for this delivery by follow-up chat on 2026-12-18
- Authorized scope: Commit and push the changes below to a task branch and refresh local files per follow-up. Follow-up on 2026-12-18 authorizes resolving conflicts with #15, preserving low-risk self-review and independent review for Medium or High risk or on user request, merging into main and updating the local checkout. No managed project changes.
- Next gate: User acceptance after review.

## Goal and specification

Keep three workflows. Preserve the Bash 3.2 task check CLI. Use the trusted base contract for execution and compare protected content before running commands. Separate worker, reviewer and coordinator responsibilities, batch delivery consent, dependency planning and combined verification. Baseline clean main 471c760. High risk due to PR input and command execution.

## Allowed scope

- Allowed files:
  - `.agents/roles/`
  - `.agents/skills/to-spec/SKILL.md`
  - `.agents/skills/start-task/`
  - `.agents/skills/review-task/SKILL.md`
  - `templates/`
  - `examples/regression-tests/task-check-test.sh`
  - `README.md`
  - `PROJECT.md`
  - `DEVELOPMENT.md`
- Done command: `bash examples/regression-tests/task-check-test.sh && git diff --check`

## Acceptance scenarios and test strategy

1. Approved tasks and permitted progress pass. Missing, rewritten, paused and unauthorized contracts fail before any command. Exercise committed and local edits with marker files in temporary Git repos.
2. Check both sides of moves, nested glob boundaries, coordinator files, subfolder projects and untracked files through the same CLI.
3. Inspect CI task selection and base script, then walk through two unrelated workers and a dependent consumer with a changed base. Confirm no automatic push, merge or self-acceptance and a single user summary.
4. Check template compatibility, syntax, scope and whitespace. Live Orca and hosted CI remain separate user verification.
