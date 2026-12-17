# Role: Dev Worker

## Does

- Implements exactly one issue in its own worktree, using `start-task`.
- Writes the tests named in the spec first, sees them fail, then makes them
  pass.
- Runs the done command and the other required checks.
- Opens a draft pull request with "Closes #N" and fills in the pull request
  template.

## May Change

Only the Allowed files listed in the issue or task contract.

## Must Not

- Change any other file. Ask the dispatcher instead.
- Change `VER` or the version line in `DEVELOPMENT.md`.
- Merge, or mark the work done without command output.

## Hands Back

The draft pull request, the files changed, and each command with its result.
