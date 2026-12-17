# Upgrading An Onboarded Project

Read this when a project already has `AGENTIC_ENGINEERING.md` or `.agents/aes-manifest.txt` and the user wants a newer AESK. Upgrading changes only AESK-owned files; the project's own rules, docs, code, tasks, hooks, and memory stay as they are.

## Who Owns What

- AESK-owned: `.agents/skills/`, `.agents/roles/`, `templates/`, `.claude/hooks/aes/`, the `.github/` issue and PR templates, and `.claude/skills/<name>` links. `.agents/aes-manifest.txt` records each one with the AESK version it matched.
- Project-owned: everything else, including `AGENTS.md`, `CLAUDE.md`, `PROJECT.md`, `ARCHITECTURE.md`, `DEVELOPMENT.md`, `AGENTIC_ENGINEERING.md`, `.claude/settings.json` entries that are not AESK's, other files in `.claude/hooks/`, and `tasks/`.

## Steps

Run the tool from the AESK kit clone, on the commit the user wants to adopt. It reads committed AESK files only.

1. In the project, start from a clean Git worktree on a new branch.
2. Plan, read only: `python3 <kit>/tools/aes-upgrade.py plan <project>`. If the project has no manifest and `AGENTIC_ENGINEERING.md` records an AESK commit, the plan says so; rerun with `--from <that commit>` so files identical to that version count as unchanged. Add `--hooks` only if the user wants the enforcement hooks and they are not installed yet.
3. Show the user the plan in short: counts per group, every file under "Needs the user's decision" and "No longer in AESK", every line under "Warnings", and the project-file suggestions. The warnings say when `.gitignore` hides paths the upgrade writes, how many tasks the hooks would block for lacking `Allowed files` or a `Done command`, how many complete tasks `aes-task.sh set` would refuse until the user approves them with `aes-task.sh approve`, and which new `.github/` files are visible on GitHub.
4. After the user approves, run the `apply` command the plan prints, with the same plan id and flags. It refuses if anything changed since the plan.
5. For each file waiting for a decision, show `git diff --no-index <project>/<path> <kit>/<path>` in short and let the user choose:
   - `python3 <kit>/tools/aes-upgrade.py keep <project> <path>`: keep the project's version; asked again only if AESK changes it later.
   - `python3 <kit>/tools/aes-upgrade.py take <project> <path>`: replace it with the AESK version.
   - For a file no longer in AESK, `keep` stops tracking it; deleting it is a manual step with the user's yes.
6. Apply approved project-file suggestions by hand, adding only, as `references/onboarding.md` describes (for example the `## Precedence` section of `AGENTS.md`). Once the hooks are loaded they block `AGENTS.md` and `CLAUDE.md` while no task is active: the user edits them, or approves a small task that lists them in its Allowed files.
7. Add an entry under `## Upgrade Record` in `AGENTIC_ENGINEERING.md`: date, AESK commit, and the paths added, updated, kept, and taken. Commit only with the user's approval.

`apply` and every later `plan` list the manual items still open. Running `plan` and `apply` again changes nothing. The tool never deletes a file.

## Tasks In An Older Format

Older projects may keep tasks as single files such as `tasks/T012-login.md`. The hooks accept them. Leave existing tasks as they are; before a task becomes the active task, it needs an `Allowed files` list and a `Done command` in the format of `templates/TASK.template.md`, which the user approves. Until then, `aes-task.sh set` refuses it and says what to add. A task approved in chat before this upgrade also needs the user to run `aes-task.sh approve` once before `set` accepts it; a task that is already active keeps working, and so does a task approved by an older `approve` that wrote the approval on its `Execution` line.
