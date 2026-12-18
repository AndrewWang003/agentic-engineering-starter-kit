# Running AESK Work On Orca

Orca runs the agents: worktrees, task dependencies, `ask` and `reply`,
decision gates, `worker_done`, and waking the coordinator. Its own guide
(`orca skills get orchestration`) gives the exact commands; follow it. This
page adds only what AESK decides: what a worker gets, what it must prove,
and what stays with the user.

## Before Any Worker Starts

```text
grill-me -> to-spec (one contract per parallel piece) -> user approves
  -> commit contracts -> one pointer issue per contract -> one worker per contract
  -> draft pull request (Closes #N) -> reviewer -> user accepts and merges
```

1. Write one task contract per piece of work (`start-task`, or the Parallel
   Split in `to-spec` for several at once). Pieces that run at the same time
   must not share Allowed files; otherwise one names the other on its
   `- Depends on:` line.
2. The user approves the contracts in chat. Record it on each contract's
   `- Approved: by <who> on <date>` line and commit them, so every new
   worktree has them.
3. If the project tracks work in GitHub issues, open one issue per contract
   with the Feature form, after the user agreed to it (the same `yes` can
   cover it when the approval summary says so). The issue is only a pointer
   for status and discussion: contract path, goal, dependencies. Never copy
   Allowed files, scenarios, or the done command into it; the contract is the
   source. With `gh issue create`, put those fields in `--body` (the CLI does
   not fill issue forms), and use `--label type:feature` only once the labels
   in `templates/github/LABELS.md` exist. Write `- Issue: #<number>` on the
   contract. Without issues, skip this step.
4. Start a worker once everything on its `Depends on` line has merged into
   the base branch, so its new worktree has those changes (Orca's `--deps`
   waits only for the earlier worker to finish, not for its merge). Create
   the worktree linked to the issue, for example
   `orca worktree create --name <task> --issue <number>`.

## Worker Brief

Pass this as the worker's spec file, one per task:

```text
Task contract: tasks/<task>/TASK.md (approved; read it first, then AGENTS.md).
Change only its Allowed files. Leave DEVELOPMENT.md and VER to the coordinator.
Need a file outside Allowed files, or a product decision? Use ask and end your turn; never guess.
Write the tests the contract names first, then the code.
Before worker_done, run: bash .github/scripts/aesk-task-check.sh tasks/<task> <base branch>
Deliverable: a draft pull request whose description has "Task: tasks/<task>" and, if the contract has an Issue line, "Closes #<number>".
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
