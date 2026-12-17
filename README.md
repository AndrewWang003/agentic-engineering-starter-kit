# AESK: Agentic Engineering Starter Kit

A small set of Markdown templates, Skills, and Claude Code hooks for building small software projects with AI coding agents (Codex, Claude) with more structure than pure vibe coding:

- important project knowledge lives in files, not only in chat;
- medium and large work gets a written task contract with an explicit file scope and a done command;
- the agent stays inside that scope, and in Claude Code hooks enforce it;
- a task is complete only with evidence, and the user keeps the decisions that need a human.

It is not a multi-agent platform, workflow engine, project management app, database, memory system, or autonomous software factory. It can describe how to run several agents through an external orchestrator such as Orca, but does not run them itself.

## Why I Built This

I build my own projects with AI coding agents (Codex and Claude). I design the system, write the requirements, and review and test the result; the agents write most of the code.

Without a clear process, an agent can drift outside the agreed scope, call a task "done" without real evidence, or lose important decisions when a chat ends. This kit is the process I use to stop that: requirements and decisions live in files, each meaningful task gets a written contract, work is split into small verified steps, and a task is only complete when there is evidence.

I refined it while building FillNest, a browser extension. The `tasks/` folder keeps real task contracts and reviews from building this kit.

## How It Works

```text
fuzzy idea ──grill-me──> agreed requirement ──to-spec──> project draft or task contract
new project:      start-project  discovery -> approved summary and destination -> managed project foundation
existing project: start-task     contract -> one user approval -> implement in slices -> verify -> review-task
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
- `templates/`: project foundation (`PROJECT`, `AGENTS`, `ARCHITECTURE`, `DEVELOPMENT`, `AGENTIC_ENGINEERING`), task contracts (`TASK`, `TASK-SMALL`), the review report, GitHub issue and pull request forms, and the enforcement hooks in `templates/claude/hooks/aes/`.
- `.agents/roles/`: optional role files (spec, dispatcher, dev worker, reviewer, merge, release, routing maintainer) for running several agents through an orchestrator such as Orca.
- `tools/aes-upgrade.py`: upgrades an already managed project to a newer kit version, file by file and only after approval.
- `examples/`: a minimal example project and regression tests for the hooks and the upgrade tool.
- `tasks/`: real task contracts and reviews from building this kit.

## Quick Start

Open an agent in this repository and ask it to:

- **Start a new project.** `start-project` runs a short guided discovery, shows a summary to approve, confirms the destination folder, and creates an independent managed project there: its own rules, Skills, templates, hooks, and an optional first Git commit. Nothing is created before you approve, and the new project does not inherit this kit's history.
- **Adopt the kit in an existing repository.** `start-project` onboards it: it keeps the existing `CLAUDE.md`, `AGENTS.md`, and notes (only adding to them), never touches source code, and writes only the paths you approve. An already onboarded project is upgraded with `tools/aes-upgrade.py` instead.
- **Change an existing managed project.** Open the agent in that project and use `start-task`.

A managed project's local files are its source of truth. Later improvements to this kit reach it only through an approved upgrade. You can also copy or adapt the templates by hand if you do not want the guided workflow.

## The Task Lifecycle

1. The agent inspects the repository and writes a task contract from `templates/TASK-SMALL.template.md` (low-risk, few files) or `templates/TASK.template.md`. The contract names the Allowed files and one done command, and for behaviour changes the acceptance scenarios with a test per scenario.
2. You approve the contract, execution scope, checkpoint-commit policy, and acceptance authority in one step. With the hooks installed you run `bash .claude/hooks/aes/aes-task.sh approve <task>` in your own terminal; agents cannot.
3. The agent implements one vertical slice at a time, test first where tests fit, and runs the done command. When it needs your decision mid-task, it pauses with a written question instead of guessing.
4. `review-task` checks spec fit and project standards separately and records the evidence. Unless the contract delegated acceptance to the agent and everything was observable, it hands you a manual test guide in your language and the task waits for your acceptance.

Each contract records its state near the top:

```text
Contract: Draft | Accepted
Execution: Not authorized | Authorized | In progress | Paused
Approved: by <who> on <when>, scope <fingerprint> (aes-task.sh approve)
Acceptance: Not submitted | Pending QA | Accepted
Acceptance authority: User | Agent
```

The rules behind these fields are in `.agents/skills/start-task/references/contract.md`. Small, low-risk changes (a typo, a heading, a direct question) skip the contract; in a project with the hooks, a source change still needs a short approved task, while `tasks/`, `DEVELOPMENT.md`, and a few project documents can change without one.

## Enforcement Hooks

Rules in Markdown are advice. In Claude Code, the hooks in `.claude/hooks/aes/` make the core ones hold:

- at session start they tell the agent the active task, its Allowed files, and its done command;
- they block edits outside the active task's Allowed files;
- they block finishing until every change is in scope and the done command passes, and after three failed attempts record the task as NOT done;
- they let an agent pause to ask you, and refuse a task whose scope changed after you approved it.

A CI workflow template runs the same scope check and done command for agents without hooks (Codex, Gemini). Details, worktrees, subfolder projects, and known limits: `.agents/skills/start-project/references/enforcement.md`.

File, command, and variable names (`.claude/hooks/aes/`, `aes-task.sh`, `tools/aes-upgrade.py`, `AES_HOOKS`) keep the `aes` prefix from the kit's earlier name, so projects that already use them keep working.

## Terminology

Project-level terms (purpose, first-version scope, project definition, inputs and outputs, success criteria) describe a whole project. Task-level terms (goal, expected behaviour, deliverable, acceptance criteria, feature, bug fix, refactor, investigation) describe work inside one. A feature or algorithm change is not a new project's first version unless it creates a separate product.

## Design Influence

The flow adapts ideas from AIHero's [Main Flow](https://www.aihero.dev/skills) and [mattpocock/skills](https://github.com/mattpocock/skills) (last compared at commit `49dd158`, 2026-10-09; see `tasks/2026-10-15-upstream-skills-refresh/`): guided clarification, specification before implementation, tracer-bullet vertical slices, test-first feedback, and separate spec and standards review. The kit adds file-based task contracts with an authorization gate, source-evidence intake, a risk-scaled delivery gate, tool and observability readiness, approved Git checkpoints, and a localized manual acceptance guide, without requiring an issue tracker, plugin runtime, or multi-agent setup.

## How To Stop Using The Kit

The kit is file-based and removable. Removing it does not touch the project's source code, and there is no database, server, or runtime to migrate. Work in this order:

1. If the enforcement hooks are installed, run `bash .claude/hooks/aes/aes-task.sh clear` (it forgets the active task, kept in the Git folder), then `bash .claude/hooks/aes/aes-install.sh --uninstall`, and restart Claude Code. Uninstall before deleting any hook file: settings entries left behind make every session report a missing hook script.
2. Delete what AESK added for agents: `.claude/hooks/aes/`, `.claude/aes-no-task-files.txt` if it exists, the `.claude/skills/<name>` links that point into `.agents/skills/`, `.agents/` (Skills, roles, and `aes-manifest.txt`), and `templates/`.
3. Delete `.github/workflows/aes-task-check.yml` if it was added, and the issue and pull request templates under `.github/` if you no longer want them.
4. Keep, archive, or delete the project documents, which may hold knowledge worth keeping: `AGENTIC_ENGINEERING.md`, `PROJECT.md`, `ARCHITECTURE.md`, `DEVELOPMENT.md`, `AGENTS.md`, and `tasks/`. In `CLAUDE.md`, remove the `@AGENTS.md` line if `AGENTS.md` goes, or the whole file if that line is all it holds.

## Credits And License

This kit is released under the MIT License (see `LICENSE`). Parts are adapted from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT) and AIHero's Main Flow, and the review smell list comes from Martin Fowler's *Refactoring*. See `THIRD_PARTY_NOTICES.md` for what was adapted and the original licence notice.
