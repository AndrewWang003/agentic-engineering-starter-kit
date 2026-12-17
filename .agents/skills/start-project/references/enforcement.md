# Enforcement Hooks

Read this when initializing a project (Route A), onboarding one (Route C), or upgrading one (`references/upgrade.md`). Rules in Markdown are advice; these hooks make the core task rules hold in Claude Code.

## What They Do

The hooks live in `templates/claude/hooks/aes/` and are installed in `.claude/hooks/aes/`. Every file name starts with `aes-`, so they sit beside the project's own hooks without replacing any.

| Hook | Effect |
| --- | --- |
| `SessionStart` | Tells the agent the active task, its Allowed files, and its done command, or that no task is active. |
| `PreToolUse` (Edit, Write, MultiEdit, NotebookEdit) | Blocks an edit to a project file outside the active task's Allowed files. The task's own files (for a single-file task `tasks/T901-fix.md`: the file and its report `tasks/T901-review.md` or `tasks/T901-fix-review.md`) and `DEVELOPMENT.md` are always allowed; with no active task, only `tasks/` and `DEVELOPMENT.md` may be edited. |
| `Stop` | While the task has changes (including ones left from an earlier session), blocks finishing until every new change is in scope and the done command passes. When it passes, it blocks that one stop to tell the agent, so the final report says so; it does this at most twice per session, so it cannot loop. After three failed attempts it stops blocking, writes a NOT-DONE file with the failed check, and tells the user the task is not done. The next session, review, and CI all see that file. A later pass deletes it. After `aes-task.sh pause`, the next stop only skips the done command, writes no NOT-DONE file, and tells the user the task is paused, not done; changes outside Allowed files still block it. |

- A task is a folder with `TASK.md` (`tasks/2026-12-17-login`) or a single file (`tasks/T012-login.md`). Review reports (`*-review.md`, `REVIEW.md`) and NOT-DONE records are never tasks. Its NOT-DONE file is `<folder>/NOT-DONE.md` or `tasks/T012-login.NOT-DONE.md`.
- The hooks read only these two lines, in this exact form (start-task shows them); other lines that mention the fields are ignored:
  - ``- Allowed files (...):`` followed by indented `` - `path/or/glob` `` lines
  - ``- Done command (...): `the command` `` with the command in backticks
- `bash .claude/hooks/aes/aes-task.sh check <task>` validates a task and sets nothing. On a problem it lists the near-miss lines with their numbers.
- `bash .claude/hooks/aes/aes-task.sh approve <task> [<task> ...]` is the user's step, run in their own terminal: it refuses without a terminal or while `Acceptance authority` or `Checkpoint commits` is undecided in any listed task, asks for one `yes`, and updates every listed task's approval fields with who approved and when. Given one task it also sets that task as active; given several it sets none. Agents never run it.
- `bash .claude/hooks/aes/aes-task.sh set <task>` sets a task that `approve` has approved. It refuses a task without an `Allowed files` list or a `Done command` and says what to add, and a task without the `- Execution: Authorized by ... (aes-task.sh approve)` line that only `approve` writes. An approval stated in chat or written by hand does not count; the user runs `approve`. `check` reports whether that line is present. `show` prints the active task and the last done command result. If such a task is active anyway, every edit outside the task's own file is blocked: the hooks fail closed.
- `bash .claude/hooks/aes/aes-task.sh pause "<reason>"` is for an agent that must end its turn mid-task to wait for an answer, such as a worker that asked its dispatcher a question. It applies to the next stop only and needs a reason and an active task. Do not use it to finish a task: a paused task is not done, and the done command runs again at the following stop.
- The scope is frozen per session. If the task's Allowed files or done command change, edits are blocked until the user starts a new session.
- Only the user can turn the hooks off, by starting Claude Code with `AES_HOOKS=off`.

## Worktrees

- The active task is stored inside each worktree's own Git folder, so every worktree has its own task, or none. Setting a task in one worktree changes nothing in another; a new worktree starts with no active task.
- The hooks run from the worktree's own `.claude/hooks/aes/` and `.claude/settings.json`. Commit both so every branch and worktree has them. If `.claude/` is ignored by Git, the hooks exist only in the checkout where they were installed.
- To hand approved tasks to parallel workers (for example through Orca), the user approves them together with `approve`, commits the task files on the base branch, and only then are the worktrees created. Each worker runs `set <its task>` in its own worktree. A task approved after its worktree was created is not on that branch, so `set` refuses it there. A worker that ends its turn to wait for an answer runs `aes-task.sh pause "<question>"` first. A wider scope needs the user's approval and a new session in that worktree. `.agents/roles/dispatcher.md` and `dev-worker.md` give the same steps.
- If worktrees are created inside the project folder (for example `.claude/worktrees/`), add that folder to `.gitignore`; otherwise the main checkout's `Stop` hook counts a new worktree as a changed file outside the task.

Known limits:

- Edits made through shell commands are not intercepted. The `Stop` hook and CI still catch them.
- The approval line is plain text. `set` stops an agent that starts a task by mistake or by following a hint; it cannot stop one that deliberately writes a forged line, which then shows in the diff that review and CI read.
- Files outside the project folder, including Claude Code's own memory, are not checked.
- Outside a Git repository, the hooks do nothing and say so at session start.

## Install And Uninstall

Ask for approval first and show what will change. In a managed project, `tools/aes-upgrade.py` in the kit copies the files when run with `--hooks` and adds the settings entries (`references/upgrade.md`). By hand:

1. Copy `templates/claude/hooks/aes/` to `.claude/hooks/aes/`. Never write any other file in `.claude/hooks/`.
2. From the project root, run `bash .claude/hooks/aes/aes-install.sh`. It adds the three AES hook entries to `.claude/settings.json` and keeps every other key and hook. Running it twice changes nothing.
3. Tell the user to restart Claude Code so the hooks load.

`bash .claude/hooks/aes/aes-install.sh --uninstall` removes only the entries that run a script in `.claude/hooks/aes/`; deleting that folder afterwards is up to the user.

For agents that do not run Claude Code hooks (Codex, Gemini), offer `templates/github/workflows/aes-task-check.yml` as `.github/workflows/aes-task-check.yml`. It runs the same scope check and done command on each pull request. Copy it only with separate approval, and only when no workflow with that name exists.
