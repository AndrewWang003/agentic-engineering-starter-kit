# Task Contract

## Task ID And Name

2026-12-18-aesk-name-and-remaining-rules — Rename the kit to AESK, shorten the remaining Skills, and give the CI workflow a project folder

## Task State And Authorization

- Contract: Accepted
- Execution: Authorized by the user in chat on 2026-12-18 ("这三件事一起做。项目名字改为 AESK（Agentic Engineering starter kit）"), covering the three follow-ups listed in `DEVELOPMENT.md`
- Acceptance: Accepted by the user in chat on 2026-12-18 ("这个可以提交 合并 推送了")
- Acceptance authority: User
- Checkpoint commits: Not authorized; the user decides after review
- Next gate: User acceptance after `review-task`

## Goal

1. One product name everywhere a person or agent reads it: **AESK (Agentic Engineering Starter Kit)**, replacing "Codex Engineering Starter Kit", "Agentic Engineering SYS", "Agentic Engineering System", and "AES".
2. The Skills and references the previous task left out say each rule once and point to its definition, without losing a rule.
3. The CI workflow template says where to set the project folder for a project in a subfolder.

## Decisions

- File, folder, command, and variable names keep their `aes-` prefix (`.claude/hooks/aes/`, `aes-task.sh`, `aes-upgrade.py`, `.agents/aes-manifest.txt`, `AES_HOOKS`, `aes-task-check.yml`, `AGENTIC_ENGINEERING.md`): renaming them would break installed projects and the upgrade manifest for no gain to the reader. The docs say so once.
- History stays as written: `CHANGELOG.md` entries before this one, `development log.md`, `docs/superpowers/`, and earlier `tasks/`.
- `start-project/references/routing.md` merges into `start-project/SKILL.md`, which already restated it. The Chinese `unknowns-first-workflow.md` becomes a short English reference with the same stages, risk levels, templates, and failure modes; its copy-paste prompts reduce to one invocation line.

## Allowed Scope

- Allowed files (one path or glob per line below; changing any other file is a scope expansion):
  - `AGENTS.md`
  - `PROJECT.md`
  - `README.md`
  - `CHANGELOG.md`
  - `.agents/skills/**`
  - `.agents/roles/README.md`
  - `templates/AGENTS.template.md`
  - `templates/AGENTIC_ENGINEERING.template.md`
  - `templates/claude/hooks/aes/*.sh`
  - `templates/github/workflows/aes-task-check.yml`
  - `tools/aes-upgrade.py`
  - `examples/minimal-example/**`
  - `examples/regression-tests/**`
- Allowed behaviour changes: wording of hook and upgrade-tool messages (the product name only).

## Forbidden Scope

- No change to hook or upgrade-tool logic, file formats, or paths.
- No rule removed in substance; role files other than the name are not rewritten.

## Acceptance Criteria

- No "Codex Engineering Starter Kit", "Agentic Engineering SYS", "Agentic Engineering System", or standalone "AES" remains outside history files, except inside file, command, or variable names.
- The Skills and references touched shrink by at least a third together, and the review maps every removed duplicate to where it now lives.
- Every pointer to a file or section resolves.
- The CI template names `working-directory` for subfolder projects.
- Both regression suites pass.

## Required Validation

- Done command (one command whose passing output proves the task is done): `bash examples/regression-tests/enforcement-hooks-test.sh && bash examples/regression-tests/aes-upgrade-test.sh`

## Status

Contract: Accepted; Execution: Authorized; Acceptance: Accepted
