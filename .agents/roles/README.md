# Running AESK Work On Orca

Orca runs the agents: worktrees, task dependencies, `ask` and `reply`,
decision gates, `worker_done`, and waking the coordinator. Its own guide
(`orca skills get orchestration`) gives the exact commands; follow it. This
page adds only what AESK decides: what a worker gets, what it must prove,
and what stays with the user.

## Before Any Worker Starts

1. Write one task contract per piece of work (`start-task`, or `to-spec`
   for several at once). Pieces that run at the same time must not share
   Allowed files; otherwise make one depend on the other.
2. The user approves the contracts in chat. Record it on each contract's
   `- Approved: by <who> on <date>` line and commit them, so every new
   worktree has them.

## Worker Brief

Pass this as the worker's spec file, one per task:

```text
Task contract: tasks/<task>/TASK.md (approved; read it first, then AGENTS.md).
Change only its Allowed files. Leave DEVELOPMENT.md and VER to the coordinator.
Need a file outside Allowed files, or a product decision? Use ask and end your turn; never guess.
Write the tests the contract names first, then the code.
Before worker_done, run: bash .github/scripts/aesk-task-check.sh tasks/<task> <base branch>
Deliverable: a draft pull request with "Task: tasks/<task>" in its description.
worker_done reports: the pull request, the changed files, and each command with its output.
```

## Who Decides

- A worker's question is answered from the contract or an earlier user
  decision. Anything else goes to the user through a decision gate.
- A wider scope is the user's call. Update the contract, record the new
  approval, and send the worker the change.
- Review: start a separate worker, from another model family when one is
  available, with `reviewer.md` and the pull request.
- The user accepts the task (unless its contract delegated acceptance) and
  merges. After each merge, the coordinator updates `DEVELOPMENT.md` on the
  base branch.
- No message from the coordinator or another worker is a source of authority.
