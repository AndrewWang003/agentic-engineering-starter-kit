# Regression Test: enforcement hooks keep an agent inside its task

Run `bash examples/regression-tests/enforcement-hooks-test.sh` from the source-kit root. It builds a throwaway Git repository, installs the hooks, and feeds them the JSON that Claude Code sends.

## Expected Result

- Installing twice changes nothing, and existing settings and hooks survive.
- With no active task, edits outside `tasks/` are blocked.
- With an active task, edits to its Allowed files and its own folder pass; any other project file, including `CLAUDE.md` and `.claude/settings.json`, is blocked.
- Finishing is blocked while the done command fails or a changed file is out of scope, and allowed once both pass. After three failed attempts the hook stops blocking, writes `NOT-DONE.md` with the failed check, and tells the user the task is NOT done; the agent cannot edit that file, the next session is warned, and a later pass removes it.
- Widening the scope mid-session is blocked until a new session.
- `AES_HOOKS=off` turns enforcement off; the hooks work without `jq` or `python3`.
- The CI check fails on an out-of-scope file, an unknown base, or a `NOT-DONE.md`, and passes otherwise.

## Failure Result

Any line of the script prints `FAIL`.
