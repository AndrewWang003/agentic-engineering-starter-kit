# Regression Test: enforcement hooks keep an agent inside its task

Run `bash examples/regression-tests/enforcement-hooks-test.sh` from the source-kit root. It builds a throwaway Git repository, installs the hooks, and feeds them the JSON that Claude Code sends.

## Expected Result

- Installing twice changes nothing, and existing settings and hooks survive.
- With no active task, edits are allowed to `tasks/`, `DEVELOPMENT.md`, and the built-in no-task files (`PROJECT.md`, `ARCHITECTURE.md`, `VER`, `docs/adr/` and the rest); every other file, including `CLAUDE.md` and the no-task list itself, is blocked, and the block lists what may change. A project's `.claude/aes-no-task-files.txt` replaces the built-in list. With an active task, those documents follow its Allowed files.
- With an active task, edits to its Allowed files and its own folder pass; any other project file, including `CLAUDE.md` and `.claude/settings.json`, is blocked.
- Finishing is blocked while the done command fails or a changed file is out of scope, and allowed once both pass. After three failed attempts the hook stops blocking, writes `NOT-DONE.md` with the failed check, and tells the user the task is NOT done; the agent cannot edit that file, the next session is warned, and a later pass removes it.
- A resumed task is checked too: a file that was already changed when the session started and is edited again counts as a new change, an Allowed file that was already changed still triggers the done command, and an untouched out-of-scope file from before the session does not block. A `NOT-DONE.md` left by an earlier session, committed or not, triggers the done command and is removed once it passes.
- `pause "<question>"` writes the task's PAUSED note. While the note exists, stops go through while the done command fails, tell the user the task is paused and not done with the question, and write no `NOT-DONE.md`; once the note is removed the normal checks apply again. A pause still blocks on a change outside the Allowed files. `pause` is refused, and writes nothing, without a question or an active task.
- Widening the scope mid-session is blocked until a new session.
- `AES_HOOKS=off` turns enforcement off; the hooks work without `jq` or `python3`.
- The CI check fails on an out-of-scope file, an unknown base, a `NOT-DONE.md`, a PAUSED note, or a task without recorded approval, and passes otherwise.
- With the task's PAUSED note written, the agent may stop while the done command fails, without a NOT-DONE file, and the user is told the question; a change outside the Allowed files still blocks; the next session is told; a scope change made while paused does not block stopping. Once the note is removed, the failing done command blocks again. A PAUSED note is not a task.
- The project's own `.claude/hooks/session-start.sh` and its settings entry survive install and uninstall; uninstall removes only the AESK entries and is idempotent.
- A single-file task (`tasks/T012-login.md`) without Allowed files or a done command cannot be set; if it is active anyway, every edit outside its own file is blocked with the reason, and so is finishing. A complete one works like a folder task, with its NOT-DONE file at `tasks/T012-login.NOT-DONE.md`. A missing task file blocks edits too.
- A task's review file (`tasks/T012-login-review.md`, `tasks/T012-review.md`, `tasks/<folder>/REVIEW.md`) can be written while it is active; another task id's review file cannot. A review file can't be checked or set as a task.
- A passing done command blocks one stop to tell the agent and lets the next stop through; after two such blocks in a session it only tells the user. `show` reports the last result.
- Prose lines such as `- Done command is decided later` or an unquoted `- Done command: npm test` are not read as the fields; `check` says no correctly formatted line was found and lists them with line numbers, and finds the real lines after them. `check` sets nothing.
- `approve` is refused without a terminal and while a choice is undecided; typing anything but `yes` approves nothing; typing `yes` in a terminal sets `Contract: Accepted` and `Execution: Authorized`, writes who and when on a separate `Approved` line (adding an `## Approval` section to a task that has none), and sets the active task. Moving `Execution` to `In progress` or `Paused` afterwards keeps the approval, and approving again keeps one `Approved` line.
- `set` refuses a task until `approve` has written its approval line; an approval line in any other form is refused too, and `check` reports whether the line is present. A task approved by `approve` can be set, including one approved in the older format on its `Execution` line.
- `approve` records a fingerprint of the Allowed files and done command. Once either changes, `set` refuses the task, `check` says the approval is no longer valid, an active task blocks edits to its Allowed files (its own file can still be edited back) and blocks finishing, and session start says why; after the user approves again, `set` accepts it.
- In a project that is a subfolder of a repository, an Allowed file counts as in scope, changes elsewhere in the repository are ignored, a project file outside the Allowed files still blocks, a second project in the same repository has its own active task, and the CI check compares project-relative paths.
- `approve` with several tasks takes one `yes`, records approval in each, and sets no active task; if any listed task is incomplete, none is approved.
- A new worktree starts with no active task; the main checkout keeps its own. A worker in that worktree can set an approved task committed on its branch and then edit that task's Allowed files.

## Failure Result

Any line of the script prints `FAIL`.
