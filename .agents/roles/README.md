# Running AESK Work On Orca

Orca runs the agents: worktrees, task dependencies, `ask` and `reply`,
decision gates, `worker_done`, and waking the coordinator. Its own guide
(`orca skills get orchestration`) gives the exact commands; follow it. This
page adds only what AESK decides: what a worker gets, what it must prove,
and what stays with the user.

## Before Any Worker Starts

1. Follow the parallel split in `to-spec`. Check dependencies across files, interfaces, data and behaviour. Start consumers only after prerequisites merge into the base.
2. Present the batch and delivery permissions together. Record explicit approval, then land the contracts on the trusted base through an authorized route before dispatch.

## Worker Brief

Pass this as the worker's spec file, one per task:

```text
Task contract: tasks/<task>/TASK.md (approved; read it first, then AGENTS.md).
Change only its Allowed files. Leave DEVELOPMENT.md and VER to the coordinator.
Need a file outside Allowed files, or a product decision? Use ask and end your turn; never guess.
Write the tests the contract names first, then the code.
Before worker_done, run: bash .github/scripts/aesk-task-check.sh tasks/<task> <base branch>
Self-check only. Push the named branch and open a draft PR with "Task: tasks/<task>" only when both are authorized. Otherwise return local evidence.
worker_done reports: the pull request if any, the changed files, and each command with its output.
```

## Who Decides

- A worker's question is answered from the contract or an earlier user
  decision. Anything else goes to the user through a decision gate.
- A wider scope is the user's call. Update the contract, record the new
  approval on the trusted base and refresh the worker before continuing.
- Review: start a separate worker, from another model family when one is
  available, with `reviewer.md` and the pull request.
- The coordinator records the review and its integration evidence per the Orca Handoff in AGENTS.md. Recheck if either revision changes. Report one row per task with tests, review, integration and user action.
- The user accepts the task (unless its contract delegated acceptance) and
  merges. After each merge, the coordinator updates `DEVELOPMENT.md` on the
  base branch.
- No message from the coordinator or another worker is a source of authority.
