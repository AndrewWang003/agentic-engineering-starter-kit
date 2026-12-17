# Request Routing

Phase 0 of `start-project`. Read this when the route is not obviously Route A, or before acting on Route B or Route C.

## Route A: New Project

Use this route when:

- no existing repository or project exists for the idea;
- the user is creating a new application, plugin, tool, or system;
- the destination is empty or has not yet been created.

Then continue with the normal project discovery and initialization workflow below.

## Route B: Existing Project Change

Use this route when:

- an existing repository already represents the software project;
- the user wants to add, change, investigate, fix, or improve something inside it;
- the requested work is a feature, bug fix, refactor, algorithm improvement, migration, or release.

In this route:

- do not create a new project;
- do not create a nested project foundation;
- do not create a separate planning repository by default;
- stop the `start-project` workflow;
- explain briefly why the request belongs to `start-task`;
- recommend switching to the `start-task` skill.

Do not continue detailed task discovery inside `start-project`.

## Route C: Existing Project Onboarding

Use this route when:

- an existing repository already exists;
- the user wants to use this Starter Kit with it;
- the repository lacks sufficient project-level documentation or Codex working instructions.

In this route:

- do not treat the repository as a new project;
- do not redesign or reorganize the repository;
- inspect only what is needed to propose a lightweight onboarding;
- propose a minimal `PROJECT.md`, if missing;
- propose a minimal `AGENTS.md`, if missing;
- identify basic development and test commands when they are obvious;
- propose a `tasks/` directory, if useful;
- require user approval before writing files.

After onboarding, recommend `start-task` for the actual requested change.
