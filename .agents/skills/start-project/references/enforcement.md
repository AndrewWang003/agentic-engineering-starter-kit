# Enforcement Hooks

Read this when initializing a project (Route A) or onboarding one (Route C). Rules in Markdown are advice; these hooks make the core task rules hold in Claude Code.

## What They Do

The hooks live in `templates/claude/hooks/` and are copied to `.claude/hooks/`.

| Hook | Effect |
| --- | --- |
| `SessionStart` | Tells the agent the active task, its Allowed files, and its done command, or that no task is active. |
| `PreToolUse` (Edit, Write, MultiEdit, NotebookEdit) | Blocks an edit to a project file outside the active task's Allowed files. The task's own folder and `DEVELOPMENT.md` are always allowed; with no active task, only `tasks/` and `DEVELOPMENT.md` may be edited. |
| `Stop` | While the task has changes (including ones left from an earlier session), blocks finishing until every new change is in scope and the done command passes. After three failed attempts it stops blocking, writes `<task>/NOT-DONE.md` with the failed check, and tells the user the task is not done. The next session, review, and CI all see that file. A later pass deletes it. |

- The active task is set with `bash .claude/hooks/aes-task.sh set tasks/<task-folder>` and stored inside `.git`, so it is per worktree and never committed.
- The scope is frozen per session. If the task's Allowed files or done command change, edits are blocked until the user starts a new session.
- Only the user can turn the hooks off, by starting Claude Code with `AES_HOOKS=off`.

Known limits:

- Edits made through shell commands are not intercepted. The `Stop` hook and CI still catch them.
- Files outside the project folder, including Claude Code's own memory, are not checked.
- Outside a Git repository, the hooks do nothing and say so at session start.

## Install

Ask for approval first and show what will change.

1. Copy `templates/claude/hooks/` to `.claude/hooks/`, unless that folder already exists; then report it and stop.
2. From the project root, run `bash .claude/hooks/install-hooks.sh`. It adds the three hook entries to `.claude/settings.json` and keeps every existing key and hook. Running it twice changes nothing.
3. Tell the user to restart Claude Code so the hooks load.

For agents that do not run Claude Code hooks (Codex, Gemini), offer `templates/github/workflows/aes-task-check.yml` as `.github/workflows/aes-task-check.yml`. It runs the same scope check and done command on each pull request. Copy it only with separate approval, and only when no workflow with that name exists.
