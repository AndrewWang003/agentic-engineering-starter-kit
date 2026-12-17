# Project Initialization

Step 4 of `start-project`, for a new project only; an existing repository uses `onboarding.md`, which keeps existing files. Read after the summary is approved and the destination confirmed.

## 1. Validate The Source Kit

Before writing anything, confirm the kit holds the complete portable set; if anything is missing, stop and report it, and never create a partial project:

- `templates/`: `AGENTIC_ENGINEERING`, `AGENTS`, `ARCHITECTURE`, `DEVELOPMENT`, `PROJECT`, `TASK`, `TASK-SMALL`, and `REVIEW` templates; `claude/hooks/aes/` with the hook scripts and `aes-settings.json`; `github/` with `ISSUE_TEMPLATE/config.yml`, `feature.yml`, `bug.yml`, `change.yml`, `pull_request_template.md`, and `LABELS.md`.
- `.agents/skills/`: `grill-me`, `grill-mode`, `to-spec`, `qa-planning-checkpoint`, `show-me`, `start-project`, `start-task`, and `review-task`, each with its `SKILL.md` and every file under its `references/`.
- `.agents/roles/`: `README.md`, `spec.md`, `dispatcher.md`, `dev-worker.md`, `reviewer.md`, `merge.md`, `release.md`, and `routing-maintainer.md`.

## 2. Create The Foundation

Fill every file with what discovery agreed; record open and deferred decisions honestly instead of inventing details.

- `AGENTIC_ENGINEERING.md` from its template: the source-kit identity and version or commit, the project as a managed instance, pointers only to local rules, Skills, templates, state, and task records, and that adopting a later kit version needs an approved upgrade.
- `PROJECT.md`, `AGENTS.md`, `ARCHITECTURE.md` (modules, file ownership, and dependency order from discovery), `DEVELOPMENT.md`, and `README.md`.
- `templates/`, `.agents/skills/`, and `.agents/roles/`, copied from the validated set; `tasks/` with `.gitkeep`.
- `.github/ISSUE_TEMPLATE/` and `.github/pull_request_template.md` from `templates/github/`.
- `.claude/hooks/aes/` and its settings entries, as `enforcement.md` describes. Offer the CI workflow; add it only with approval.
- `CLAUDE.md` containing only `@AGENTS.md`, and for each Skill a relative symlink `.claude/skills/<name>` to `../../.agents/skills/<name>`.
- `.agents/aes-manifest.txt`, by running `tools/aes-upgrade.py plan` and then `apply` from the kit once the files above exist.
- A minimal `.gitignore` for the chosen technology when none exists, with what it excludes explained. No broad patterns that could hide user data.

Never copy the kit's `tasks/`, `examples/`, `CHANGELOG.md`, `.git/`, absolute paths, remotes, or uncommitted changes, and never point generated files back at the kit. Do not create GitHub labels, a remote, or a GitHub Project; tell the user that `templates/github/LABELS.md` holds the label commands for later.

Then check that the foundation and exact Skill set exist, every referenced local file and `.claude/skills/` link resolves, the `.github/` templates are present, and no kit history or Git metadata was copied.

## 3. Establish The Git Baseline

1. Record whether the destination is inside a Git worktree and any existing changes.
2. If the approved summary authorizes it and the destination is an independent directory, run `git init`; otherwise keep the existing repository, or no Git if the user chose that.
3. Run the foundation checks.
4. If the same approval authorizes an initial commit, Git identity works, and only foundation files are staged, commit (for example `chore: initialize project foundation`) and record the hash.
5. If initialization or the commit is not possible, keep the files and report the exact limitation instead of claiming a recovery point.

A remote backup may be recommended; creating one, pushing, or committing secrets needs separate approval.
