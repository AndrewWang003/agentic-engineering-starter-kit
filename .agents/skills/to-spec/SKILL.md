---
name: to-spec
description: Synthesize an already-discussed requirement into a local project definition draft or task contract without restarting the interview. Use after grill-me, grill-mode, or another sufficiently detailed conversation when the user wants a durable specification before project or task execution.
---

# To Spec

## Goal

Turn the conversation and repository evidence into a durable local specification. Do not implement, mark anything approved, or create issues: the task contract is the specification, and after the user's approval the coordinator may open one pointer issue per contract (`.agents/roles/README.md`).

## Route The Output

- A change inside an existing project: write `tasks/<task-id>/TASK.md` from `templates/TASK.template.md`, which has the Acceptance Scenarios, Test Strategy, and Required Validation sections a specification needs.
- Work meant to run in parallel (for example several Orca workers): write one contract per piece, as below under Parallel Split.
- A new project whose destination is not yet approved: present a Project Definition Draft in the conversation, with the fields of the `start-project` approval summary, and hand it to `start-project`. Never create files in an assumed destination.
- When the user asks for an in-chat draft only, write no file.

## Procedure

1. Read the conversation and the available `PROJECT.md`, `AGENTS.md`, `CONTEXT.md`, ADRs, task records, code, and tests.
2. Synthesize; do not re-interview or repeat settled questions. Use the project's canonical terms and respect confirmed decisions.
3. Keep confirmed facts, assumptions, working hypotheses, open questions, and deferred decisions apart.
4. Fill the template's Specification (`start-task` `references/contract.md`): name the highest stable public behaviour or interface the tests will use, preferring an existing one and as few seams as possible; confirm a new seam with the user.
5. Every task contract names its Allowed files (one path or glob per indented line), one done command, and, for each acceptance scenario, at least one test or check in the Test Strategy.
6. For multi-step work, propose independently verifiable vertical slices with genuine blockers. A small preparatory refactor that eases later slices is its own first slice. `Blocked By` names an earlier slice or `None`; investigations and unresolved facts are open questions or validation prerequisites, not blockers. Slices inside one contract run one after another, by one agent.
7. Set the contract to `Draft` when it is ready for review, or `Needs clarification` when a high-impact open question prevents safe execution.
8. Report the output path or in-chat result and the handoff: `start-task` for an approved contract, with `qa-planning-checkpoint` first when its acceptance scenarios, boundary cases, or validation could change the solution.

## Parallel Split

Split into several contracts only when the user wants the work to run in parallel and the pieces are genuinely independent; otherwise keep one contract with slices.

- One contract per piece, each a complete vertical slice with its own Allowed files, done command, and scenarios.
- Pieces that may run at the same time share no Allowed files. A shared file (a router, a schema, a config) belongs to one piece; any piece that needs it lists that piece on its `- Depends on:` line and starts after it merges. `Depends on` names other task ids or `None`.
- A preparatory change that several pieces need is its own first contract, and the others depend on it.
- Present the split as a table (task id, goal, Allowed files, depends on) so the user can approve all contracts with one `yes`.

## Open Questions

If the Allowed files, the test for a scenario, or the done command cannot be named yet, record it as an open question instead of guessing. When a high-impact unknown blocks a reliable specification, stop with `Needs clarification` and recommend returning to `grill-me` or `grill-mode`. Keep the specification as short as the work allows.
