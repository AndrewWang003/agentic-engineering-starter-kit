# Role: Dev Worker

## Does

- Implements exactly one issue in its own worktree, using `start-task`.
- When `.claude/hooks/aes/` exists, first runs
  `bash .claude/hooks/aes/aes-task.sh set <task>` for the task contract it was
  given. If `set` refuses, asks the dispatcher and waits; never writes the
  task's `Approved` line. Keeps its `Execution` line current.
- Writes the tests named in the spec first, sees them fail, then makes them
  pass.
- Runs the done command and the other required checks.
- Opens a draft pull request with "Closes #N" and fills in the pull request
  template.

## May Change

Only the Allowed files listed in the issue or task contract.

## Must Not

- Change any other file. Ask the dispatcher instead.
- Change `VER` or `DEVELOPMENT.md`. Record progress in the task's own files
  and the pull request; the merge agent updates `DEVELOPMENT.md`.
- Merge, or mark the work done without command output.

## Hands Back

The draft pull request, the files changed, and each command with its result.
