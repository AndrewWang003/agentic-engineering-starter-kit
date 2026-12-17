# Existing Project Onboarding

Route C of `start-project`. Read this before proposing or writing anything in an existing repository. The goal is to add this kit beside what the project already has, never to replace it.

## 1. Inventory, Read Only

Before proposing anything, record:

- Git state: whether the directory is a Git worktree, the current branch, and any uncommitted or untracked changes. If changes exist, stop and ask how to proceed; never stash, reset, or commit them.
- Existing agent and memory files: `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `.claude/` (settings, skills, commands, agents), `.agents/`, `.cursor/rules`, `.github/copilot-instructions.md`, and any notes, decision, or memory files such as `MEMORY.md`, `docs/`, or ADRs.
- Existing project documents that already cover `PROJECT.md`, `ARCHITECTURE.md`, or `DEVELOPMENT.md`, under any name.
- Existing `.github/ISSUE_TEMPLATE/` and `.github/pull_request_template.md`.
- Obvious install, build, and test commands.

Validate the source kit as in `references/initialization.md` before planning any copy.

## 2. Never Touch

- Source code, tests, build and dependency files, `.gitignore`, and CI configuration.
- Existing memory, notes, and decision files, and Claude Code's own memory outside the repository.
- `.claude/settings*.json` and any existing skill, command, agent, or rule file.
- GitHub labels, remotes, and Projects.

## 3. Rules Per Path

| Path | If it exists | If it is missing |
| --- | --- | --- |
| `CLAUDE.md` | Keep every line. Add `@AGENTS.md` as the first line only if it is not already imported. Do not move its content. | Create with only `@AGENTS.md`. |
| `AGENTS.md` | Keep every line. Append an `## Agentic Engineering System` section from `templates/AGENTS.template.md`. List any conflict with existing rules and ask; existing rules win until the user decides. | Create from the template, filled with inventory facts. |
| `PROJECT.md`, `ARCHITECTURE.md`, `DEVELOPMENT.md` | Leave it. If an equivalent document exists under another name, point to it from `AGENTS.md` instead of duplicating it. | Create from the template with facts from the inventory; mark unknowns as open. |
| `AGENTIC_ENGINEERING.md` | Stop and ask; the project may already be onboarded. | Create from the template. |
| `.agents/skills/`, `.agents/roles/`, `templates/` | Copy only files whose path is free. Report each collision and leave the existing file. | Copy the validated kit set. |
| `.claude/skills/<name>` | Leave it and report the collision. | Add a relative symlink to `../../.agents/skills/<name>`. |
| `.github/` issue and PR templates | Leave them; the kit copies stay in `templates/github/` for the user to adopt later. | Copy from `templates/github/`. |
| `tasks/` | Leave it. | Create with `.gitkeep`. |

## 4. Propose, Then Write

Show one table of every path with its action (`create`, `append`, `add line`, `skip`) and reason. Write only the rows the user approves. In a clean Git worktree, offer to work on a new branch; commit only with separate approval.

## 5. Record And Verify

Add an `## Onboarding Record` section to `AGENTIC_ENGINEERING.md` with the date, source-kit commit, and the created, appended, and skipped paths.

Then verify and report:

- `git diff --stat` lists only approved paths;
- the diff of an existing `CLAUDE.md` or `AGENTS.md` only adds lines;
- every new `.claude/skills/` link resolves;
- no source, test, or memory file changed.

After onboarding, recommend `start-task` for the actual requested change.
