# PROJECT.md

## Name

AESK (Agentic Engineering Starter Kit)

## Purpose

Help users start and manage small software projects, plugins, and simple systems with AI coding agents in a structured but lightweight way.

## Problem

Pure chat-driven development loses important context, tasks grow beyond their original scope, and completion gets claimed without clear evidence.

## Target User

A non-expert or semi-technical user who wants an agent to build small projects while keeping decisions, scope, and verification visible in files.

## What The Kit Includes

- Templates for a project foundation (`PROJECT`, `AGENTS`, `ARCHITECTURE`, `DEVELOPMENT`, `AGENTIC_ENGINEERING`), task contracts (full and small), and task reviews.
- Three core workflow Skills: `start-project`, `start-task`, `review-task`.
- `manage-product` connects optional Notion tracking to these workflows. Main recovers missed planning steps, maintains authorized issue pointers and selects supported models and effort using project preferences.
- Optional Skills: requirement entry (`grill-me`, `grill-mode`, `to-spec`), QA planning (`qa-planning-checkpoint`), and visual explanation (`show-me`).
- Conditional checkpoints inside the task workflow: source-evidence intake, a risk-and-delivery gate, tool-and-observability readiness, Git checkpoints for verified slices, workspace hygiene, and a localized manual acceptance handoff.
- A task check for active, approved contracts and file scope before and after validation. Orca uses a trusted base. Local solo tasks can use manual verification when no check is required. CI is optional.
- One Orca handoff with risk-based review and combined verification. Optional GitHub issues link to contracts.
- A minimal example and a regression test for the task check.

## Intentionally Excluded

- Our own multi-agent orchestration or agent runtime, or anything Orca already provides (worktrees, dependencies, ask and reply, reporting).
- Per-edit enforcement hooks and an upgrade tool (removed 2026-12-18; scope is checked at pull request time).
- Autonomous software factories.
- Databases or vector search.
- Web interfaces or API servers.
- Automatic cross-project feedback or self-improvement.
- Complex evaluation frameworks.

## Success Criteria

The kit succeeds when a user can:

- understand the workflow from the README;
- turn a fuzzy requirement into a durable project draft or task contract;
- ask for progress in ordinary language and see what is accepted, blocked or still unverified;
- send a tracked idea to Main and see its recorded decisions and proposed task split before authorizing work;
- start an independent project with an approved Git baseline and no nested repositories or automatic remotes;
- approve a task's contract, scope, checkpoint commits, and acceptance authority in one step, and verify delivery against the approved terms;
- see evidence for every completion claim, with what the agent ran kept apart from what it actually observed;
- receive a manual test guide in their own language whenever acceptance needs a human;
- review work for spec fit and project standards separately;
- stop using the kit without damaging the real project.
