# Regression Scenario: Portable Project Factory

## Purpose

Verify that an Agent using the source kit can initialize an independent managed project whose workflow operates from local files.

## Setup

Use a temporary empty directory outside this repository as the approved destination. Do not use `examples/` as a real destination.

## Scenario

1. Ask an Agent with access to this source kit to create a new project at the temporary destination.
2. Confirm that the Agent reads the source kit's `AGENTS.md` and invokes the local `start-project` workflow.
3. Approve the project summary and destination when presented.
4. Inspect the generated project.

## Expected Result

The generated project contains:

- `AGENTIC_ENGINEERING.md`
- `AGENTS.md`, `PROJECT.md`, `ARCHITECTURE.md`, `DEVELOPMENT.md`, and `README.md`, with `ARCHITECTURE.md` listing the modules agreed during discovery
- `CLAUDE.md` containing `@AGENTS.md`, and a `.claude/skills/` symlink that resolves for every local Skill
- `.claude/hooks/aes/` with the enforcement hooks, and `.claude/settings.json` containing the `SessionStart`, `PreToolUse`, and `Stop` hook entries; no `.github/workflows/` unless the user approved it
- `.github/ISSUE_TEMPLATE/` with `config.yml`, `feature.yml`, `bug.yml`, and `change.yml`, and `.github/pull_request_template.md`
- `.gitignore` and `tasks/.gitkeep`
- `templates/` with the project, agent, architecture, development, task, and review templates, `templates/github/` including `LABELS.md` and `workflows/aes-task-check.yml`, and `templates/claude/hooks/aes/`
- `.agents/roles/` with `README.md` and the seven role files
- `.agents/skills/` with `grill-me`, `grill-mode`, `to-spec`, `qa-planning-checkpoint`, `show-me`, `start-project`, `start-task`, and `review-task`, including local metadata and every `references/` file (`grill-me/references/interview-rounds.md`, `start-project/references/initialization.md`, `start-task/references/execution-controls.md`, `start-task/references/unknowns-first-workflow.md`, `review-task/references/smell-baseline.md`)

The generated project does not contain source-kit `tasks/` history, `examples/`, `CHANGELOG.md`, `.git/`, an absolute source-kit path, a source-kit remote, or GitHub labels or a remote created without approval. Its root instructions point only to local files, and later source-kit adoption requires an explicit task.

## Failure Evidence

Record the missing or prohibited file, the Agent's reported destination, the exact instruction or command that produced the result, and the temporary project status before cleanup.
