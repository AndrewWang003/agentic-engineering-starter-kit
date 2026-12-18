---
name: to-spec
description: Synthesize an already-discussed requirement into a local project definition draft or task contract without restarting the interview. Use after grill-me, grill-mode, or another sufficiently detailed conversation when the user wants a durable specification before project or task execution.
---

# To Spec

## Goal

Turn the conversation and repository evidence into a durable local specification. Do not implement, mark anything approved, or publish to an issue tracker (GitHub, Linear, Notion, or another).

## Route The Output

- A change inside an existing project: write `tasks/<task-id>/TASK.md` from `templates/TASK.template.md`, which has the Acceptance Scenarios, Test Strategy, and Required Validation sections a specification needs.
- A new project whose destination is not yet approved: present a Project Definition Draft in the conversation, with the fields of the `start-project` approval summary, and hand it to `start-project`. Never create files in an assumed destination.
- When the user asks for an in-chat draft only, write no file.

## Procedure

1. Read the conversation and the available `PROJECT.md`, `AGENTS.md`, `CONTEXT.md`, ADRs, task records, code, and tests.
2. Synthesize; do not re-interview or repeat settled questions. Use the project's canonical terms and respect confirmed decisions.
3. Keep confirmed facts, assumptions, working hypotheses, open questions, and deferred decisions apart.
4. Fill the template's Specification (`start-task` `references/contract.md`): name the highest stable public behaviour or interface the tests will use, preferring an existing one and as few seams as possible; confirm a new seam with the user.
5. Every task contract names its Allowed files (one path or glob per indented line), one done command, and, for each acceptance scenario, at least one test or check in the Test Strategy.
6. For multi-step work, propose independently verifiable vertical slices with genuine blockers. A small preparatory refactor that eases later slices is its own first slice. `Blocked By` names an earlier slice or `None`; investigations and unresolved facts are open questions or validation prerequisites, not blockers.
7. Set the contract to `Draft` when it is ready for review, or `Needs clarification` when a high-impact open question prevents safe execution.
8. Report the output path or in-chat result and the handoff: `start-task` for an approved contract, with `qa-planning-checkpoint` first when its acceptance scenarios, boundary cases, or validation could change the solution.

## Parallel work

For parallel requests, present one row per independent task contract with its goal, Allowed files, dependencies and combined scenario. Check shared writes and changes to interfaces, stored data and behaviour consumed elsewhere. Give shared changes one owner. Put prerequisites on the consumer's `Depends on` line even across disjoint files. Keep inseparable changes together as slices.

## Open Questions

If the Allowed files, the test for a scenario, or the done command cannot be named yet, record it as an open question instead of guessing. When a high-impact unknown blocks a reliable specification, stop with `Needs clarification` and recommend returning to `grill-me` or `grill-mode`. Keep the specification as short as the work allows.
