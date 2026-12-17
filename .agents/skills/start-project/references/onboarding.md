# Existing Project Onboarding

Route C of `start-project`. Read this before proposing or writing anything in an existing repository. The goal is to add this kit beside what the project already has, never to replace it.

## 1. Inventory, Read Only

Before proposing anything, record:

- Git state: whether the directory is a Git worktree, the current branch, and any uncommitted or untracked changes. If changes exist, stop and ask how to proceed; never stash, reset, or commit them.
- Existing agent and memory files: `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `.claude/` (settings, skills, commands, agents), `.agents/`, `.cursor/rules`, `.github/copilot-instructions.md`, and any notes, decision, or memory files such as `MEMORY.md`, `docs/`, or ADRs.
- Existing project documents that already cover `PROJECT.md`, `ARCHITECTURE.md`, or `DEVELOPMENT.md`, under any name.
- Existing `.github/ISSUE_TEMPLATE/` and `.github/pull_request_template.md`.
- Obvious install, build, and test commands.
- Claude Code's own memory for this project (under `~/.claude/projects/`), only if the user agrees to it being read.

Validate the source kit as in `references/initialization.md` before planning any copy.

## 2. Conflict Audit, Read Only

Project knowledge (domain facts, commands, code style, known pitfalls) stays as it is. List only the existing rules, in instruction files and memory, that conflict with the AESK process: for example committing straight to `main`, skipping tests, or another task format. For each, the user chooses:

- keep it: record it under Exceptions in the new `AGENTS.md` Precedence section;
- drop it: the user removes it from their own file or memory. Never edit memory or instruction files on their behalf.

## 3. Never Touch

- Source code, tests, build and dependency files, `.gitignore`, and CI configuration.
- Existing memory, notes, and decision files, and Claude Code's own memory outside the repository.
- Existing keys and hooks in `.claude/settings*.json`, existing files in `.claude/hooks/`, and any existing skill, command, agent, or rule file. AESK hooks go only in `.claude/hooks/aes/`, and their entries are added only by `aes-install.sh`, with approval.
- GitHub labels, remotes, and Projects.

## 4. Rules Per Path

| Path | If it exists | If it is missing |
| --- | --- | --- |
| `CLAUDE.md` | Keep every line. Add `@AGENTS.md` as the first line only if it is not already imported. Do not move its content. | Create with only `@AGENTS.md`. |
| `AGENTS.md` | Keep every line. Append the `## Agentic Engineering Starter Kit` and `## Precedence` sections from `templates/AGENTS.template.md`. List any conflict with existing rules and ask; existing rules win until the user decides. | Create from the template, filled with inventory facts. |
| `PROJECT.md`, `ARCHITECTURE.md`, `DEVELOPMENT.md` | Leave it. If an equivalent document exists under another name, point to it from `AGENTS.md` instead of duplicating it. | Create from the template with facts from the inventory; mark unknowns as open. |
| `AGENTIC_ENGINEERING.md` | The project is already onboarded: stop and follow `references/upgrade.md`. | Create from the template. |
| AESK-owned files: `.agents/skills/`, `.agents/roles/`, `templates/`, `.claude/skills/<name>` links, `.github/` issue and PR templates | Run `tools/aes-upgrade.py plan` from the kit, as in `references/upgrade.md`. It adds only free paths and lists every collision for the user; existing files stay. | The same tool adds them. |
| `tasks/` | Leave it. | Create with `.gitkeep`. |
| `.claude/hooks/` and hook entries in `.claude/settings.json` | Follow `references/enforcement.md`. | Follow `references/enforcement.md`. |
| `.github/workflows/aes-task-check.yml` | Leave it. | Offer it; copy only with separate approval. |

## 5. Propose, Then Write

Show one table of every path with its action (`create`, `append`, `add line`, `skip`) and reason. Write only the rows the user approves. In a clean Git worktree, offer to work on a new branch; commit only with separate approval.

## 6. Record And Verify

Add an `## Onboarding Record` section to `AGENTIC_ENGINEERING.md` with the date, source-kit commit, and the created, appended, and skipped paths. The tool's `apply` step records `.agents/aes-manifest.txt`, which later upgrades rely on.

Then verify and report:

- `git diff --stat` lists only approved paths;
- the diff of an existing `CLAUDE.md`, `AGENTS.md`, or `.claude/settings.json` only adds lines;
- every new `.claude/skills/` link resolves;
- no source, test, or memory file changed.

After onboarding, recommend `start-task` for the actual requested change.
