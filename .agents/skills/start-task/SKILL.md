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
   - Small and low-risk: state assumptions and proceed. Where `.claude/hooks/aes/` exists, a change outside `tasks/`, `DEVELOPMENT.md`, and the project documents the hooks list still needs a short approved task.
   - Medium or large, or touching production, credentials, permissions, sensitive data, untrusted input, dependencies, network access, or public interfaces: classify risk with the Risk And Delivery Gate (`references/execution-controls.md`).
5. Resolve unclear high-impact decisions. Investigate the repository first, then ask the decision frontier in rounds as `.agents/skills/grill-me/references/interview-rounds.md` describes; never repeat a question already answered. For ambiguous, unfamiliar, cross-file, data-sensitive, or higher-risk work, follow `references/unknowns-first-quick-start.md`; open the full `references/unknowns-first-workflow.md` only when that is not enough and the user agrees.
6. Write the task contract (below) from the Specification section of `references/contract.md`, split into Vertical Slices when it is more than one change.
7. For a behaviour change whose acceptance scenarios, boundary cases, or validation strategy could change the solution, run `qa-planning-checkpoint`.
8. Ask for one approval covering the contract, execution scope, checkpoint commits, and acceptance authority (Task State And Authorization in `references/contract.md`).
9. Implement (below), then run `review-task` without waiting to be asked.

## Task Contract

Start from `templates/TASK-SMALL.template.md` for a low-risk change of a few files with no product decision, public interface, dependency, or security trigger; otherwise from `templates/TASK.template.md`. The hooks read exactly these two items, in any section; the first correctly formatted one wins and lines in any other form are ignored:

```markdown
- Allowed files (one path or glob per line below; changing any other file is a scope expansion):
  - `path/or/glob`
- Done command (one command whose passing output proves the task is done): `the command`
```

Keep confirmed facts, assumptions, working hypotheses, and open questions apart (Evidence Classification in `references/contract.md`).

Where `.claude/hooks/aes/` exists, run `bash .claude/hooks/aes/aes-task.sh check <task>` after writing the contract. Approval is the user's step: ask them to run `bash .claude/hooks/aes/aes-task.sh approve <task>` in their own terminal; several tasks may share one `yes`. Never run `approve` or write the `Approved` line. When a coordinator hands you a task already approved on your branch, run `bash .claude/hooks/aes/aes-task.sh set <task>`; if it refuses, ask the coordinator instead of editing the task file.

## Implementation

- The approved contract defines what to build. Change only its Allowed files, do not reopen settled decisions without new evidence, and keep `Execution` current.
- Stop and ask when scope must expand, a destructive action or major dependency is needed, a public interface must change unexpectedly, a product decision cannot be inferred, the acceptance criteria cannot be met as written, or a stop condition in `AGENTS.md` applies. To stop mid-task, set `Execution: Paused`, write the question to the task's PAUSED note (`<task folder>/PAUSED.md`, or `<task>.PAUSED.md` beside a single-file task; `bash .claude/hooks/aes/aes-task.sh pause "<question>"` writes it), and stop: the `Stop` hook lets you stop without the done command passing and tells the user. Once they answer, remove the note (`rm <path>`) and continue. A task is never done while its PAUSED note exists.
- A bug owned by another task or accepted behaviour needs that task's contract updated, or a bounded addendum, before its fix counts as in scope.
- Run focused checks after each slice and broader ones at the end, plus the security checks the risk profile triggers; record checks that were unavailable.
- Commit a slice only when the contract authorizes it (Checkpoint Commit Policy in `references/execution-controls.md`), and follow Workspace Hygiene there.
- Record deviations that affect scope, behaviour, architecture, risk, or validation.
- Before declaring completion, compare the changed files (for example `git diff --name-only <base>`) with Allowed files and run the done command yourself, reporting its output. With the hooks, also run `bash .claude/hooks/aes/aes-task.sh show` and quote its last result; when the `Stop` hook says the done command passed, give your final report.

### Tests

When automated tests fit, work one behaviour at a time at the agreed interface: write one failing test for public behaviour, add the least code that passes it, refactor only while green, repeat. Avoid tests that are:

- implementation-coupled: they mock internals or test private details, and break on a refactor that keeps behaviour;
- tautological: the expected value is computed the way the code computes it. Take expected values from the specification, a worked example, or another independent source;
- horizontally sliced: all tests first, then all code.

For a hard bug, first build one command that fails on it and confirm the failure is genuine, then form hypotheses, fix, and keep the command as the regression test.

## Autonomy Boundary

After approval you may inspect, plan, edit within scope, run commands, fix your own failures, update the task record, and run `review-task`. Commits need the contract's checkpoint authorization. Do not turn minor changes into bureaucracy.
