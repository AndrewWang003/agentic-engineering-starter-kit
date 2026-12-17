# Enforcement Hooks

Read this when initializing a project (Route A), onboarding one (Route C), or upgrading one (`references/upgrade.md`). Rules in Markdown are advice; these hooks make the core task rules hold in Claude Code.

## What They Do

The hooks live in `templates/claude/hooks/aes/` and are installed in `.claude/hooks/aes/`. Every file name starts with `aes-`, so they sit beside the project's own hooks without replacing any.

| Hook | Effect |
| --- | --- |
| `SessionStart` | Tells the agent the active task, its Allowed files, and its done command, and whether an earlier session left it NOT done or paused; or that no task is active and which files may change. |
| `PreToolUse` (Edit, Write, MultiEdit, NotebookEdit) | Blocks an edit to a project file outside the active task's Allowed files. The task's own files (for a single-file task `tasks/T901-fix.md`: the file and its report `tasks/T901-review.md` or `tasks/T901-fix-review.md`) and `DEVELOPMENT.md` are always allowed; with no active task, only `tasks/`, `DEVELOPMENT.md`, and the no-task files below may be edited. |
| `Stop` | While the task has changes (including ones left from an earlier session), blocks finishing until every new change is in scope and the done command passes. When it passes, it blocks that one stop to tell the agent, so the final report says so; it does this at most twice per session, so it cannot loop. After three failed attempts it stops blocking, writes a NOT-DONE file with the failed check, and tells the user the task is not done. The next session, review, and CI all see that file. A later pass deletes it. If the agent has written the task's PAUSED note to ask the user something, it may stop without the done command and without a NOT-DONE file, though changes outside the Allowed files still block; the user is told the task is paused and why. |

- A task is a folder with `TASK.md` (`tasks/2026-12-17-login`) or a single file (`tasks/T012-login.md`). Review reports (`*-review.md`, `REVIEW.md`), NOT-DONE records, and PAUSED notes are never tasks. Its NOT-DONE file is `<folder>/NOT-DONE.md` or `tasks/T012-login.NOT-DONE.md`.
- The hooks read only these two lines, in this exact form (start-task shows them); other lines that mention the fields are ignored:
  - ``- Allowed files (...):`` followed by indented `` - `path/or/glob` `` lines
  - ``- Done command (...): `the command` `` with the command in backticks
- `bash .claude/hooks/aes/aes-task.sh check <task>` validates a task and sets nothing. On a problem it lists the near-miss lines with their numbers.
- `bash .claude/hooks/aes/aes-task.sh approve <task> [<task> ...]` is the user's step, run in their own terminal: it refuses without a terminal or while `Acceptance authority` or `Checkpoint commits` is undecided in any listed task, asks for one `yes`, and sets `Contract: Accepted` and `Execution: Authorized` in every listed task and writes who approved, when, and a fingerprint of the approved Allowed files and done command on its own `- Approved: by <who> on <when>, scope <fingerprint> (aes-task.sh approve)` line, so the agent can later move `Execution` to `In progress` or `Paused` without losing it. Given one task it also sets that task as active; given several it sets none. Agents never run it.
- `bash .claude/hooks/aes/aes-task.sh set <task>` sets a task that `approve` has approved. It refuses a task without an `Allowed files` list or a `Done command` and says what to add, and a task without the `- Approved: by ... (aes-task.sh approve)` line that only `approve` writes (tasks approved before that line existed carry the same text on their `Execution` line, which still counts). An approval stated in chat or written by hand does not count; the user runs `approve`. `check` reports whether that line is present and still matches the task's scope. `show` prints the active task and the last done command result. If such a task is active anyway, every edit outside the task's own file is blocked: the hooks fail closed.
- With no active task, edits are allowed to `tasks/`, `DEVELOPMENT.md`, and the no-task files: by default `PROJECT.md`, `ARCHITECTURE.md`, `CONTEXT.md`, `AGENTIC_ENGINEERING.md`, `VER`, and `docs/adr/`, the documents the spec, interview, merge, and upgrade steps write. A project replaces that list by creating `.claude/aes-no-task-files.txt` (one path or glob per line, `#` for comments); only the user should change it. Source code, `AGENTS.md`, and `CLAUDE.md` always need an approved task, even for a small change; `templates/TASK-SMALL.template.md` keeps that short.
- To stop and ask the user mid-task, the agent sets `Execution: Paused` and writes its question to the task's PAUSED note: `<task folder>/PAUSED.md`, or `<task>.PAUSED.md` beside a single-file task. Session start shows it, CI fails while it exists, and `review-task` does not accept the task. The agent removes it once the user has answered.
- The approval covers the scope it was given. If the task's Allowed files or done command no longer match the fingerprint on its `Approved` line, `set` refuses the task, edits outside its own files and finishing are blocked, session start and `check` say so, and CI fails, until the user runs `approve` again for the new scope (or the change is undone). Approvals recorded before fingerprints existed have none and are not checked this way.
- The scope is also frozen per session. If the task's Allowed files or done command change mid-session, edits are blocked until a new session starts, even after a new approval.
- Only the user can turn the hooks off, by starting Claude Code with `AES_HOOKS=off`.

## Worktrees

- The active task is stored inside each worktree's own Git folder, so every worktree has its own task, or none. Setting a task in one worktree changes nothing in another; a new worktree starts with no active task.
- The hooks run from the worktree's own `.claude/hooks/aes/` and `.claude/settings.json`. Commit both so every branch and worktree has them. If `.claude/` is ignored by Git, the hooks exist only in the checkout where they were installed.
- To hand approved tasks to parallel workers (for example through Orca), the user approves them together with `approve`, commits the task files on the base branch, and only then are the worktrees created. Each worker runs `set <its task>` in its own worktree. A task approved after its worktree was created is not on that branch, so `set` refuses it there.
- If worktrees are created inside the project folder (for example `.claude/worktrees/`), add that folder to `.gitignore`; otherwise the main checkout's `Stop` hook counts a new worktree as a changed file outside the task.

## Projects In A Subfolder

The project folder is the folder Claude Code is opened in, and it may be a subfolder of a larger repository. Allowed files, task paths, and the CI check are relative to that folder; changes elsewhere in the repository are ignored. Each project folder keeps its own active task, so several managed projects can share one repository. For CI, run `aes-ci-check.sh` from the project folder (set the workflow step's `working-directory`).

Known limits:

- Edits made through shell commands are not intercepted. The `Stop` hook and CI still catch them.
- The approval line is plain text and its fingerprint is a checksum, not a signature. `set` and the fingerprint stop an agent that starts or widens a task by mistake or by following a hint; they cannot stop one that deliberately forges the line, which then shows in the diff that review and CI read.
- Files outside the project folder, including Claude Code's own memory, are not checked.
- Outside a Git repository, the hooks do nothing and say so at session start.

## Install And Uninstall

Ask for approval first and show what will change. In a managed project, `tools/aes-upgrade.py` in the kit copies the files when run with `--hooks` and adds the settings entries (`references/upgrade.md`). By hand:

1. Copy `templates/claude/hooks/aes/` to `.claude/hooks/aes/`. Never write any other file in `.claude/hooks/`.
2. From the project root, run `bash .claude/hooks/aes/aes-install.sh`. It adds the three AES hook entries to `.claude/settings.json` and keeps every other key and hook. Running it twice changes nothing.
3. Tell the user to restart Claude Code so the hooks load.

`bash .claude/hooks/aes/aes-install.sh --uninstall` removes only the entries that run a script in `.claude/hooks/aes/`; deleting that folder afterwards is up to the user. Always uninstall before deleting the folder: settings entries left behind make every session report a missing hook script. The README's "How To Stop Using The Kit" lists everything else AES adds.

For agents that do not run Claude Code hooks (Codex, Gemini), offer `templates/github/workflows/aes-task-check.yml` as `.github/workflows/aes-task-check.yml`. It runs the same scope check and done command on each pull request. Copy it only with separate approval, and only when no workflow with that name exists.
