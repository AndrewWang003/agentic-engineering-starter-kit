---
name: start-project
description: Guide a user through discovery, approval, and lightweight initialization of a new software project, or route an existing repository to onboarding or task work. Use when the user wants to start a project, define a first version, or adopt the Starter Kit in an existing repository.
---

# start-project

Use this skill when a user wants to start a small software project, plugin, or simple system with Codex.

## Goal

Run an interactive project discovery and initialization workflow.

The goal is not to immediately generate files. The goal is to help the user define a real small project well enough to initialize it in a user-approved independent project directory.

Do not create files until discovery is sufficient, the user has approved the project summary, and the destination has been confirmed.

## Phase 0: Route The Request

Before detailed discovery, classify the request: does a repository already represent the project, is the user defining the whole project or changing something inside it, do they want to adopt this kit in an existing repository, and is a destination already identified? Route without questions when the answer is evident; otherwise ask at most two focused questions.

- `Route A: New project`: no repository exists for the idea, or the destination is empty or not yet created. Continue with discovery below.
- `Route B: Existing project change`: a repository already represents the project and the user wants a feature, fix, refactor, investigation, migration, or release inside it. Stop `start-project` and recommend `start-task`. Do not create a new or nested project foundation.
- `Route C: Existing project onboarding`: a repository exists and the user wants to adopt this kit. Keep its existing instructions and memory, propose every change, write only what is approved, then recommend `start-task`.

For Route B or Route C, or when the route is unclear, read `references/routing.md` before acting. For Route C, also read `references/onboarding.md` before proposing anything, or `references/upgrade.md` when the project is already onboarded.

## Phase 1: Begin Project Discovery

When invoked, state that project discovery is starting and that no files will be created until enough information is collected, the user approves the project summary, and the destination is confirmed.

If `to-spec` already produced a Project Definition Draft, verify and reuse it. Do not repeat questions that `grill-me` or `grill-mode` already resolved.

## Ask About

Ask only for information needed to begin: problem, intended user, first version, main inputs and outputs, important constraints, non-goals, and success criteria.

Do not ask all questions as one large questionnaire. Use a guided conversation with small groups of questions.

## Discovery Method

- Inspect available repository or reference material before asking questions it can answer.
- When the project is ambiguous, follow `.agents/skills/grill-me/references/interview-rounds.md`: ask the decision frontier in rounds, each question with a recommended answer and tradeoffs, resolving blocking decisions before downstream ones.
- Capture important domain terms in the user's language and use them consistently.
- Record hard-to-reverse decisions under `Confirmed Decisions`; do not create extra decision documents by default.
- Do not turn reversible implementation details into approval gates.

## Discovery Controls

Before asking about tools, a Demo, or how to classify findings, read `references/discovery.md`. It covers the Demo decision, tool and observability readiness, and the `Confirmed` / `Assumed` / `Working hypotheses` / `Open` / `Deferred` evidence rules.

## Phase 2: Control Discovery Length

Stop asking when the purpose is understandable, the first delivery scope is clear, the main input and output are known, major constraints and non-goals are recorded, the project can be evaluated, and remaining unknowns do not prevent work from beginning.

Do not design the entire future product.

## Phase 3: Present Approval Summary

Before creating files, present a concise project initialization summary containing:

- proposed project name;
- project purpose;
- intended user;
- first-version scope;
- inputs and outputs;
- constraints;
- non-goals;
- success criteria;
- Demo decision and its boundary, when relevant;
- tool and observability readiness, including any unverified behaviour or suggested Skill;
- Git baseline plan: existing repository status, whether `git init` is proposed, whether the initial checkpoint commit is authorized, and remote-backup status;
- key domain terms;
- assumptions;
- working hypotheses, if any;
- open and deferred decisions.

Ask the user to approve or correct this summary.

Do not create files before approval.

## Phase 4: Confirm Destination

After the project definition is approved, ask for or confirm:

- project folder name;
- absolute destination path;
- whether the destination already exists;
- whether the user approves creating files there.
- whether the destination is already inside a Git worktree and, if not, whether the approved initialization summary includes creating a Git repository and initial checkpoint commit.

Safety rules:

- Never overwrite a non-empty directory.
- Never create a nested Git repository inside an existing worktree.
- Never create a real initialized project inside this Starter Kit's `examples/` directory unless the user explicitly requests an example.
- Do not modify unrelated files.
- State exactly where files will be created before creating them.

## Phase 5: Initialize Independent Project

After Phase 4 approval, read `references/initialization.md` and follow it completely: validate the portable source-kit set, create the managed project foundation, validate the result, and establish the approved Git baseline.

If any required source file is missing, stop before writing the destination; never create a partial managed project. Never create a remote, push, or publish without separate user authorization.

## Phase 6: Report Result

After initialization, report:

- destination path;
- files and folders created;
- Git repository, baseline commit, and remote-backup status;
- what Codex can run and observe, suggested Skills, and unverified behaviour;
- Demo decision and disposition, when relevant;
- assumptions used;
- working hypotheses, if any;
- remaining open or deferred decisions;
- a suggested first real task.

Do not automatically begin the first task. Wait for the user to invoke or approve `start-task`.

## Examples Versus Real Projects

The `examples/` directory is only for static documentation examples and controlled skill tests.

A normal `start-project` invocation should initialize an independent project in a user-approved external folder.

## Boundaries

- Do not ask questions indefinitely.
- Do not choose major technical decisions without evidence or user approval.
- Do not create a database, service, or framework unless the user clearly asks for it.
- Never overwrite an existing non-empty project directory without explicit approval.
- Never silently skip discovery.
- Never create a generic real project without user approval.
- Never treat a feature, bug fix, refactor, investigation, migration, release, or algorithm improvement inside an existing repository as a new project's first-version scope.
