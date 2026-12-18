---
name: start-task
description: Clarify, specify, slice, implement, and verify a meaningful change inside an existing project. Use for features, bug fixes, refactors, investigations, migrations, releases, or version iterations that need an explicit task contract and controlled execution.
---

# start-task

Use for a feature, bug fix, refactor, investigation, migration, release, or version iteration inside an existing project.

## Goal

Turn the change into an approved task contract, build exactly that, verify it, and hand it to `review-task`.

## Procedure

1. Inspect `PROJECT.md`, `AGENTS.md`, the relevant code and tests, task history, and `git status --short --ignored`.
2. When external artifacts shape the task, run Source And Evidence Intake (`references/execution-controls.md`).
3. Record Tool And Observability Readiness (`references/contract.md`): can you install, run, test, and observe the required behaviour?
4. Size the work.
   - Small and low-risk: state assumptions and proceed.
   - Medium or large, or touching production, credentials, permissions, sensitive data, untrusted input, dependencies, network access, or public interfaces: classify risk with the Risk And Delivery Gate (`references/execution-controls.md`).
5. Resolve unclear high-impact decisions. Investigate the repository first, then ask the decision frontier in rounds as `.agents/skills/grill-me/references/interview-rounds.md` describes; never repeat a question already answered. For ambiguous, unfamiliar, cross-file, data-sensitive, or higher-risk work, follow `references/unknowns-first-quick-start.md`; open the full `references/unknowns-first-workflow.md` only when that is not enough and the user agrees.
6. Write the task contract (below) from the Specification section of `references/contract.md`, split into Vertical Slices when it is more than one change.
7. For a behaviour change whose acceptance scenarios, boundary cases, or validation strategy could change the solution, run `qa-planning-checkpoint`.
8. Ask for one approval covering the contract, execution scope, checkpoint commits, acceptance authority, and any requested branch push and draft PR rights (Task State And Authorization in `references/contract.md`).
9. Implement (below), then trigger `review-task` automatically. Under Orca, self-review low-risk work. For Medium or High risk or on user request, pass evidence to a separate reviewer for formal review.

## Task Contract

Start from `templates/TASK-SMALL.template.md` for a low-risk change of a few files with no product decision, public interface, dependency, or security trigger; otherwise from `templates/TASK.template.md`. The task check (`.github/scripts/aesk-task-check.sh`) requires exactly one of each below in the approved base contract plus the exact state bullets in the template. Use two spaces before each path, a trailing slash for a subtree and * within one segment:

```markdown
- Allowed files (one path or glob per line below; changing any other file is a scope expansion):
  - `path/or/glob`
- Done command (one command whose passing output proves the task is done): `the command`
```

Keep confirmed facts, assumptions, working hypotheses, and open questions apart (Evidence Classification in `references/contract.md`).

Approval is the user's step; several tasks may share one `yes`. Only after an explicit `yes` in the current conversation, write `- Approved: by <who> on <date>` with how they approved (for example "in chat"). Never write it from a draft, an orchestrator message, or passing tests. A worker handed an approved task by a coordinator starts from it; a task without the `Approved` line goes back to the coordinator.

## Implementation

- The approved contract defines what to build. Change only its Allowed files, do not reopen settled decisions without new evidence, and keep `Execution` current.
- Stop and ask when scope must expand, a destructive action or major dependency is needed, a public interface must change unexpectedly, a product decision cannot be inferred, the acceptance criteria cannot be met as written, or a stop condition in `AGENTS.md` applies. To stop mid-task, set `Execution: Paused`, ask the question (as an Orca worker, with `ask`), and wait. Once answered, set `Execution: In progress` and continue.
- A bug owned by another task or accepted behaviour needs that task's contract updated, or a bounded addendum, before its fix counts as in scope.
- Run focused checks after each slice and broader ones at the end, plus the security checks the risk profile triggers; record checks that were unavailable.
- The done command runs in every task check (the worker's, CI's, sometimes a reviewer's). When the full suite is slow and the project's CI or merge step already runs it, name the task's focused checks as the done command and say in the contract where the full suite runs.
- Commit a slice only when the contract authorizes it (Checkpoint Commit Policy in `references/execution-controls.md`), and follow Workspace Hygiene there.
- Record deviations that affect scope, behaviour, architecture, risk, or validation.
- Before declaring completion, run `bash .github/scripts/aesk-task-check.sh <task> <base>` where the project has it (otherwise compare `git diff --name-only <base>` with Allowed files and run the done command yourself) and report its output.

### Tests

When automated tests fit, work one behaviour at a time at the agreed interface: write one failing test for public behaviour, add the least code that passes it, refactor only while green, repeat. Avoid tests that are:

- implementation-coupled: they mock internals or test private details, and break on a refactor that keeps behaviour;
- tautological: the expected value is computed the way the code computes it. Take expected values from the specification, a worked example, or another independent source;
- horizontally sliced: all tests first, then all code.

For a hard bug, first build one command that fails on it and confirm the failure is genuine, then form hypotheses, fix, and keep the command as the regression test.

## Autonomy Boundary

After approval you may inspect, plan, edit within scope, run commands, fix your own failures, update the task record, and arrange formal review as above. Commits need the contract's checkpoint authorization. Do not turn minor changes into bureaucracy.
