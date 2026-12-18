# Task contract — delivery and simplification

- Contract: Accepted
- Execution: Authorized
- Approved: by user on 2026-12-18 in chat for rounds one and two and an isolated Orca trial
- Acceptance: Pending QA
- Acceptance authority: User
- Checkpoint commits: No implementation checkpoints. Integration commit authorized by follow-up.
- Next gate: User acceptance remains separate from publication.

## Scope and baseline

Bounded follow-up to parallel-controls and issue-pointer-and-parallel-split. Preserve main 471c760 plus the existing 11 working changes and the previous task records. Reconcile both designs locally, with no branch merge, push, release, new dependency or change to other managed projects. Test in isolation before applying the high-risk checker changes. Recover by reversing only this task's diff against the initial snapshot.

- Allowed files:
  - `.agents/roles/`
  - `.agents/skills/`
  - `templates/`
  - `examples/regression-tests/`
  - `PROJECT.md`
  - `README.md`
  - `DEVELOPMENT.md`
- Done command: `bash examples/regression-tests/task-check-test.sh && git diff --check`

## Delivery addendum

On 2026-12-18 the user authorized committing the changes, resolving overlap with the parallel branch, pushing it and merging through PR #14. This supersedes the local-only delivery limit above. Include CHANGELOG.md and the existing #14 task records. Preserve #15 and #16 on main, including risk-based reviewer selection. Keep the issue reference in the workspace and PR because checked contracts are frozen. The old #14 expectation of writing an Issue field back to both templates is superseded. Check the merged tree against main, rerun the suite, verify pointer-only forms and confirm the remote merge.

## Acceptance scenarios and checks

1. Closed, ambiguous and changed contracts fail before commands. Active deliveries pass only if scope and protected terms still hold after commands. Exercise Bash 3.2 fixtures, staged and generated paths, trusted base and CI selection.
2. Separate local work, approved contracts, implementation and final records. Compare fresh and existing project entry points. Reconcile Orca ownership, dependencies and issue pointers. Check template compatibility, YAML and links.
3. Shorten the ordinary task and review while keeping evidence, risk checks, approval and manual handoff. Compare word counts and walk through simple and parallel cases.
4. Test a local note search CLI in /private/tmp/aesk-orca-trial-20261218 only. User authorized local trial commits, merges and Orca development and review workers. No remote. Record observed outcomes, limits and remaining gates. Hosted CI is out of scope.
