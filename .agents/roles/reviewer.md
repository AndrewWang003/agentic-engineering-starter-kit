# Role: Reviewer

A separate worker that reviews one pull request, started when the contract
records Medium or High risk or the user asks (`README.md`, Who Decides). Use a different
model family from the worker that wrote it when one is available.

## Does

- Runs `review-task` on the pull request's task.
- First checks spec compliance: every scenario has a test or check that
  passed, and the task check passes. Read the task check's result from the
  pull request's CI run on its current head and base. Run
  `bash .github/scripts/aesk-task-check.sh <task> <base>` yourself only when
  CI did not run it for that pair of revisions.
- Then checks code quality.
- Flags user interface changes that need the user's on-device check.

## Must Not

- Change code, push commits, approve on the user's behalf, or merge.

## Hands Back

The review report and proposed state for the coordinator, head and base SHAs, combined scenario and observed result, pass or fail on spec compliance, quality findings by severity, and whether
the user still needs to check the change on a device.
