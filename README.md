# AESK: Agentic Engineering Starter Kit

A small set of Markdown templates, Skills, and one check script for building small software projects with AI coding agents (Codex, Claude) with more structure than pure vibe coding:

- important project knowledge lives in files, not only in chat;
- medium and large work gets a written task contract with an explicit file scope and a done command;
- the agent stays inside that scope, and every pull request is checked against it;
- a task is complete only with evidence, and the user keeps the decisions that need a human.

It is not a multi-agent platform, workflow engine, project management app, database, memory system, or autonomous software factory. Parallel work runs on Orca, which already handles worktrees, dependencies, questions, and reports; AESK adds only what Orca does not: the task contract, the evidence, and which decisions stay with you.

## Why I Built This

I build my own projects with AI coding agents (Codex and Claude). I design the system, write the requirements, and review and test the result; the agents write most of the code.

Without a clear process, an agent can drift outside the agreed scope, call a task "done" without real evidence, or lose important decisions when a chat ends. This kit is the process I use to stop that: requirements and decisions live in files, each meaningful task gets a written contract, work is split into small verified steps, and a task is only complete when there is evidence.

I refined it while building FillNest, a browser extension. The `tasks/` folder keeps real task contracts and reviews from building this kit.

## How It Works

```text
fuzzy idea ──grill-me──> agreed requirement ──to-spec──> project draft or task contract
new project:      start-project  discovery -> approved summary and destination -> managed project foundation
existing project: start-task     contract -> one user approval -> implement in slices -> verify -> review-task
parallel on Orca: to-spec        one contract per piece -> one approval -> pointer issue each -> one worker each -> draft PR (Closes #N)
```

Three core workflows carry the work; the rest are optional aids:

| Skill | Use it when |
| --- | --- |
| `start-project` | Starting a new project, or adopting the kit in an existing repository (onboarding, upgrades) |
| `start-task` | Making a meaningful change inside an existing project |
| `review-task` | A contracted task is implemented (runs automatically), or you want a completion review |
| `grill-me`, `grill-mode` | The requirement is fuzzy: a file-free interview; `grill-mode` is the escalated form and asks before each file write |
| `to-spec` | The conversation is aligned and should become a task contract or project draft |
| `qa-planning-checkpoint` | Edge cases or the validation strategy could change the right solution |
| `show-me` | A compact Markdown diagram, tree, or flow would help |

For a clear, small request, skip the optional Skills and go straight to `start-project` or `start-task`.

## What Is Included

- `.agents/skills/`: the Skills above, the single source of truth for each workflow.
- `templates/`: project foundation (`PROJECT`, `AGENTS`, `ARCHITECTURE`, `DEVELOPMENT`, `AGENTIC_ENGINEERING`), task contracts (`TASK`, `TASK-SMALL`), the review report, GitHub issue and pull request forms, and the task check (`github/scripts/aesk-task-check.sh`, plus a CI workflow that runs it).
- `.agents/roles/`: one page on running work through Orca (the worker brief and who decides what) and the reviewer role.
- `examples/`: a minimal example project and a regression test for the task check.
- `tasks/`: real task contracts and reviews from building this kit.

## Quick Start

Open an agent in this repository and ask it to:

- **Start a new project.** `start-project` runs a short guided discovery, shows a summary to approve, confirms the destination folder, and creates an independent managed project there: its own rules, Skills, templates, task check, and an optional first Git commit. Nothing is created before you approve, and the new project does not inherit this kit's history.
- **Adopt the kit in an existing repository.** `start-project` onboards it: it keeps the existing `CLAUDE.md`, `AGENTS.md`, and notes (only adding to them), never touches source code, and writes only the paths you approve. An already onboarded project is upgraded by comparing its AESK files with the kit and taking only what you approve.
- **Change an existing managed project.** Open the agent in that project and use `start-task`.

A managed project's local files are its source of truth. Later improvements to this kit reach it only through an approved upgrade. You can also copy or adapt the templates by hand if you do not want the guided workflow.

## The Task Lifecycle

1. The agent inspects the repository and writes a task contract from `templates/TASK-SMALL.template.md` (low-risk, few files) or `templates/TASK.template.md`. The contract names the Allowed files and one done command, and for behaviour changes the acceptance scenarios with a test per scenario.
2. You approve the contract, execution scope, checkpoint-commit policy, and acceptance authority in one step, in chat. The agent records it on the contract's `Approved` line; several contracts can share one `yes`.
3. The agent implements one vertical slice at a time, test first where tests fit, and runs the done command. When it needs your decision mid-task, it pauses with a written question instead of guessing.
4. `review-task` checks spec fit and project standards separately and records the evidence. Unless the contract delegated acceptance to the agent and everything was observable, it hands you a manual test guide in your language and the task waits for your acceptance.

Each contract records its state near the top:

```text
Contract: Draft | Accepted
Execution: Not authorized | Authorized | In progress | Paused
Approved: by <who> on <when> (how)
Acceptance: Not submitted | Pending QA | Accepted
Acceptance authority: User | Agent
```

The rules behind these fields are in `.agents/skills/start-task/references/contract.md`. Small, low-risk changes (a typo, a heading, a direct question) skip the contract.

## Scope Check

Rules in Markdown are advice; the check makes the core ones hold where it counts, at the pull request. `bash .github/scripts/aesk-task-check.sh tasks/<task> <base>` fails when the contract has no `Approved` line, a changed file is outside its Allowed files (the task's own files and `DEVELOPMENT.md` are always allowed), or the done command fails. A worker runs it before reporting done, and `.github/workflows/aesk-task-check.yml` runs it on every pull request whose description has a `Task: tasks/<task>` line, whichever agent wrote it.

## Running On Orca

Let `to-spec` split the work into one contract per piece (disjoint Allowed files, a `Depends on` line for the order), approve them in chat, and commit them. If you track work in GitHub issues, open one issue per contract as a pointer only (contract path, goal, dependencies); the contract stays the one place for scope, scenarios, and the done command, because that is what the check reads. Then let Orca start a worker per task, linked to its issue, with the brief in `.agents/roles/README.md`. Each worker changes only its Allowed files, asks through Orca instead of guessing, runs the check, and opens a draft pull request that closes the issue. A separate reviewer worker, from another model family when available, runs `review-task`; you accept and merge.

## Terminology

Project-level terms (purpose, first-version scope, project definition, inputs and outputs, success criteria) describe a whole project. Task-level terms (goal, expected behaviour, deliverable, acceptance criteria, feature, bug fix, refactor, investigation) describe work inside one. A feature or algorithm change is not a new project's first version unless it creates a separate product.

## Design Influence

The flow adapts ideas from AIHero's [Main Flow](https://www.aihero.dev/skills) and [mattpocock/skills](https://github.com/mattpocock/skills) (last compared at commit `49dd158`, 2026-10-09; see `tasks/2026-10-15-upstream-skills-refresh/`): guided clarification, specification before implementation, tracer-bullet vertical slices, test-first feedback, and separate spec and standards review. The kit adds file-based task contracts with an authorization gate, source-evidence intake, a risk-scaled delivery gate, tool and observability readiness, approved Git checkpoints, and a localized manual acceptance guide, without requiring an issue tracker, plugin runtime, or multi-agent setup.

## How To Stop Using The Kit

The kit is file-based and removable. Removing it does not touch the project's source code, and there is no database, server, or runtime to migrate. Work in this order:

1. If the project still has the older enforcement hooks, remove them first as Upgrading in `.agents/skills/start-project/references/onboarding.md` describes.
2. Delete what AESK added for agents: the `.claude/skills/<name>` links that point into `.agents/skills/`, `.agents/` (Skills and roles), and `templates/`.
3. Delete `.github/scripts/aesk-task-check.sh` and `.github/workflows/aesk-task-check.yml` if they were added, and the issue and pull request templates under `.github/` if you no longer want them.
4. Keep, archive, or delete the project documents, which may hold knowledge worth keeping: `AGENTIC_ENGINEERING.md`, `PROJECT.md`, `ARCHITECTURE.md`, `DEVELOPMENT.md`, `AGENTS.md`, and `tasks/`. In `CLAUDE.md`, remove the `@AGENTS.md` line if `AGENTS.md` goes, or the whole file if that line is all it holds.

## Credits And License

This kit is released under the MIT License (see `LICENSE`). Parts are adapted from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT) and AIHero's Main Flow, and the review smell list comes from Martin Fowler's *Refactoring*. See `THIRD_PARTY_NOTICES.md` for what was adapted and the original licence notice.
