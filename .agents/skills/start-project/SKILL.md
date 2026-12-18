---
name: start-project
description: Guide a user through discovery, approval, and lightweight initialization of a new software project, or route an existing repository to onboarding or task work. Use when the user wants to start a project, define a first version, or adopt AESK in an existing repository.
---

# start-project

Use when a user wants to start a small software project, plugin, or simple system, or to adopt AESK in an existing repository.

## Goal

Define a real small project well enough to initialize it in a user-approved, independent directory. Create no files until discovery is sufficient, the user has approved the project summary, and the destination is confirmed.

## Route The Request

Classify first; ask at most two focused questions when the route is not evident.

- **A. New project**: no repository represents the idea, or the destination is empty or not yet created. Continue below.
- **B. Change inside an existing project** (feature, fix, refactor, investigation, migration, release, algorithm improvement): stop, explain briefly that it belongs to `start-task`, and recommend it. Never create a new, nested, or separate planning project, and never treat such work as a new project's first version.
- **C. Adopt AESK in an existing repository**, whether or not it has its own `CLAUDE.md` or `AGENTS.md`: follow `references/onboarding.md`. If it already has `AGENTIC_ENGINEERING.md`, follow Upgrading in that reference instead. Then recommend `start-task` for the actual change.

## 1. Discover

Say that discovery is starting and that nothing will be created before approval. Reuse a Project Definition Draft from `to-spec` after checking it; never repeat questions `grill-me` or `grill-mode` already settled.

- Ask only what is needed to begin: problem, intended user, first version, main inputs and outputs, constraints, non-goals, and success criteria. Ask in small groups, never as one questionnaire.
- Inspect available material before asking what it can answer. When the project is ambiguous, ask the decision frontier in rounds (`.agents/skills/grill-me/references/interview-rounds.md`).
- Keep domain terms in the user's language and use them consistently. Record hard-to-reverse decisions under `Confirmed Decisions`; do not make reversible details into approval gates.
- Read `references/discovery.md` before raising a Demo, tool readiness, or how to classify findings.

Stop asking when the purpose, first delivery scope, main input and output, major constraints and non-goals, and how to evaluate the result are clear, and remaining unknowns do not block a start. Do not design the whole future product.

## 2. Approve The Summary

Include the user's tracking choice when known. For a Notion-led project, identify the intended project page, any authorized maintenance and the repository mapping if available. Keep external setup separate from creating the foundation.

Present a concise summary and ask the user to approve or correct it: project name, purpose, intended user, first-version scope, inputs and outputs, constraints, non-goals, success criteria, key domain terms, the Demo decision when relevant, tool and observability readiness (including unverified behaviour and suggested Skills), the Git baseline plan (existing repository status, whether to `git init`, whether an initial commit is authorized, remote-backup status), and assumptions, working hypotheses, and open or deferred decisions.

## 3. Confirm The Destination

Confirm the folder name, the absolute path, whether it exists, approval to create files there, and whether it is inside a Git worktree. State exactly where files will go before creating them.

Never overwrite a non-empty directory, create a nested Git repository, create a real project inside this kit's `examples/` (which holds only static examples and controlled tests) unless the user asks for an example, or modify unrelated files.

## 4. Initialize

Follow `references/initialization.md` completely. If a required source file is missing, stop before writing anything. Never create a remote, push, or publish without separate authorization. Do not choose major technical decisions without evidence or approval, and do not add a database, service, or framework the user did not ask for.

## 5. Report

Report the destination, files and folders created, the Git repository, baseline commit, and remote status, what the agent can run and observe, suggested Skills, unverified behaviour, the Demo decision, assumptions, working hypotheses, open or deferred decisions, and a suggested first task. Do not begin that task; wait for the user to approve `start-task`.
