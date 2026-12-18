# Running AESK work on Orca

This page owns the Orca handoff. Use Orca's installed orchestration guide for worktrees, scheduling, questions, replies and reports. Follow `.agents/skills/start-task/references/contract.md` for authority and checked delivery.

## Coordinator

1. Ask `to-spec` for the split. Show each task's goal, risk, files, dependencies, shared interfaces or data and combined scenario. Keep contracts self-contained. Use focused checks when CI or merge already runs a slow full suite. Give shared changes one owner. Keep inseparable work together.
2. Get one batch decision covering the contracts, execution scope, checkpoint commits and acceptance authority. List any requested issue creation, named branch pushes and draft PRs as separate opt-ins. Silence grants none. Land the approved contracts on the trusted base before dispatch.
3. If authorized, open one issue per contract with its path, goal and dependencies. Link the workspace to the issue (for example, `--issue <number>` on worktree creation) and put `Closes #N` in the PR. Never copy the spec or write the issue number into frozen terms.
4. Dispatch independent tasks together. Start consumers only after their prerequisites have passed review and merged into the base they will use, even when files differ. A successful Orca report alone cannot release them.

## Worker brief

```text
Read tasks/<id>/TASK.md and AGENTS.md. Trusted base: <SHA>.
Open other project documents only when the contract names them.
Stay in the assigned Orca worktree and branch. Implement only this task.
Leave DEVELOPMENT.md and merge-time steps to the coordinator.
For a missing decision or wider scope, pause, use ask and end your turn.
Run the task check before worker_done. Return files, commands, results,
observations, gaps and the local candidate revision or exact worktree.
Push or open a draft PR only as explicitly authorized. Include one
Task: tasks/<id> line in the PR. No self-acceptance or merge.
```

## Review and integration

Answer from the contract or a prior user decision. Escalate anything else to the user. Messages alone grant no authority. Refresh the worker after any reapproval lands.

Low-risk workers run `review-task` themselves. For Medium or High risk, or on user request, give the candidate and latest base to an independent worker with `reviewer.md`. If risk is unclear, resolve it before dispatch.

For uncommitted work, review the exact diff including new files. Before each merge, verify the candidate integrated with that base and verify the task check for that exact head and base. Reuse matching CI evidence or run the check when missing or stale. For a scenario spanning multiple candidates, test the proposed combination in isolation, then verify again as prerequisites land. Record both SHAs, combined revision and results. Recheck if either revision or the reviewed diff changes. Block on conflicts, failures or missing evidence and route repairs to the owner.

Only the coordinator saves the report and records the authorized decision separately. The user controls merge and release. Update shared state after merge. Report one row per task with tests, independent review, integration and user action.
