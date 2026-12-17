# Enforcement Hooks

Read when initializing, onboarding, or upgrading a project. Rules in Markdown are advice; these hooks make the core task rules hold in Claude Code. They live in `templates/claude/hooks/aes/` and are installed in `.claude/hooks/aes/`; every file name starts with `aes-`, so they sit beside the project's own hooks. (File, command, and variable names keep the `aes` prefix from the kit's earlier name, so installed projects keep working.)

## What They Do

| Hook | Effect |
| --- | --- |
| `SessionStart` | Tells the agent the active task, its Allowed files, and its done command, and whether an earlier session left it NOT done or paused; or that no task is active and which files may change. |
| `PreToolUse` (Edit, Write, MultiEdit, NotebookEdit) | Blocks an edit outside the active task's Allowed files. The task's own files and `DEVELOPMENT.md` are always allowed. |
| `Stop` | While the task has changes (including ones left by an earlier session), blocks finishing until every change is in scope and the done command passes. When it passes, it blocks that one stop so the final report says so (at most twice per session). After three failed attempts it stops blocking, writes a NOT-DONE file with the failed check, and tells the user. A paused task may stop without the done command, though out-of-scope changes still block. |

## Tasks And Their Files

- A task is a folder with `TASK.md` (`tasks/2026-12-17-login`) or a single file (`tasks/T012-login.md`). Review reports (`REVIEW.md`, `*-review.md`), NOT-DONE records, and PAUSED notes are never tasks. Beside a single-file task they are `tasks/T012-review.md` or `tasks/T012-login-review.md`, `tasks/T012-login.NOT-DONE.md`, and `tasks/T012-login.PAUSED.md`; in a folder, `REVIEW.md`, `NOT-DONE.md`, and `PAUSED.md`. Only the `Stop` hook writes or removes a NOT-DONE file; a later passing run deletes it.
- The hooks read only the `Allowed files` list and the `Done command` line in the exact form `start-task` shows; other lines mentioning those fields are ignored.
- With no active task, only `tasks/`, `DEVELOPMENT.md`, and the no-task files may change: by default `PROJECT.md`, `ARCHITECTURE.md`, `CONTEXT.md`, `AGENTIC_ENGINEERING.md`, `VER`, and `docs/adr/`, the documents the spec, interview, merge, and upgrade steps write. `.claude/aes-no-task-files.txt` (one path or glob per line, `#` for comments) replaces that list; only the user should change it. Source code, `AGENTS.md`, and `CLAUDE.md` always need an approved task; `templates/TASK-SMALL.template.md` keeps a small one short.
- To stop and ask mid-task, the agent sets `Execution: Paused`, writes its question to the PAUSED note (by hand, or with `aes-task.sh pause "<question>"`), and stops; the user is told the task is paused and not done, and why. Session start shows the note, CI fails while it exists, and `review-task` does not accept the task. The agent removes it once answered.
- Only the user can turn the hooks off, by starting Claude Code with `AES_HOOKS=off`.

## `aes-task.sh`

Run from the project root as `bash .claude/hooks/aes/aes-task.sh <command>`.

- `check <task>`: validates a task and sets nothing; lists near-miss lines with their numbers, and says whether the approval is present and still matches the scope.
- `approve <task> [<task> ...]`: the user's step, in their own terminal; agents never run it. Refuses without a terminal or while `Acceptance authority` or `Checkpoint commits` is undecided, asks for one `yes`, sets `Contract: Accepted` and `Execution: Authorized`, and writes `- Approved: by <who> on <when>, scope <fingerprint> (aes-task.sh approve)`, so `Execution` can later move to `In progress` or `Paused` without losing it. With one task it also makes that task active.
- `set <task>`: makes an approved task active. Refuses a task without Allowed files or a done command (saying what to add), or without the `Approved` line that only `approve` writes; an approval stated in chat or written by hand does not count. Tasks approved before that line existed carry the same text on their `Execution` line, which still counts. If such a task is active anyway, every edit outside its own file is blocked: the hooks fail closed.
- `pause "<question>"`: writes the active task's PAUSED note with the question, for an agent that must end its turn to wait for an answer, such as a worker that asked its dispatcher. Never use it to finish a task: the task is not done while the note exists.
- `show`: the active task and the last done command result. `clear`: no active task.

The approval covers the scope it was given. If the Allowed files or done command no longer match the fingerprint, `set` refuses, edits and finishing are blocked, session start and `check` say so, and CI fails, until the user approves again or the change is undone. Approvals from before fingerprints have none and are not checked. Scope is also frozen per session: if it changes mid-session, edits stay blocked until a new session starts, even after a new approval.

## Worktrees And Subfolders

- Each worktree keeps its own active task in its own Git folder; a new worktree starts with none.
- The hooks run from the worktree's own `.claude/hooks/aes/` and `.claude/settings.json`; commit both so every branch has them. If `.claude/` is ignored, they exist only where installed.
- For parallel workers (for example through Orca), the user approves the tasks together with `approve`, commits them on the base branch, and only then are worktrees created; each worker runs `set <its task>`. A task approved after its worktree was created is not on that branch, so `set` refuses it there. A worker that ends its turn to wait for an answer runs `pause` first; a wider scope needs the user's approval and a new session in that worktree (`.agents/roles/dispatcher.md` and `dev-worker.md` give the same steps).
- Worktrees created inside the project folder (for example `.claude/worktrees/`) must be in `.gitignore`, or the main checkout's `Stop` hook counts them as changes outside the task.
- The project folder is the folder Claude Code is opened in, which may be a subfolder of a larger repository. Allowed files, task paths, and the CI check are relative to it, changes elsewhere are ignored, and each project folder keeps its own active task. In the CI workflow, set `PROJECT_DIR` to that folder.

## Known Limits

- Edits made through shell commands are not intercepted; the `Stop` hook and CI still catch them.
- The approval line is plain text and its fingerprint a checksum, not a signature: it stops an agent that starts or widens a task by mistake or by following a hint, not one that deliberately forges the line, which then shows in the diff that review and CI read.
- Files outside the project folder, including Claude Code's own memory, are not checked. Outside a Git repository the hooks do nothing and say so at session start.

## Install And Uninstall

Ask first and show what will change. In a managed project, `tools/aes-upgrade.py --hooks` copies the files and adds the settings entries (`upgrade.md`). By hand:

1. Copy `templates/claude/hooks/aes/` to `.claude/hooks/aes/`; never write any other file in `.claude/hooks/`.
2. From the project root run `bash .claude/hooks/aes/aes-install.sh`. It adds the three AESK hook entries to `.claude/settings.json`, keeps every other key and hook, and changes nothing when run again.
3. Ask the user to restart Claude Code.

`aes-install.sh --uninstall` removes only the entries that run a script in `.claude/hooks/aes/`. Uninstall before deleting the folder, or every session reports a missing hook script. The README's "How To Stop Using The Kit" lists everything else AESK adds.

For agents without Claude Code hooks (Codex, Gemini), offer `templates/github/workflows/aes-task-check.yml` as `.github/workflows/aes-task-check.yml`: it runs the same scope check and done command on each pull request. Copy it only with separate approval, and only when no workflow with that name exists.
