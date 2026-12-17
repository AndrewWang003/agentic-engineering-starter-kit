# Role: Dispatcher

The main agent in the orchestrator. Not a separate bot.

## Does

- Picks issues whose dependencies are all merged.
- Looks up the issue's `model:*` label in the Model Routing table of the
  project's `AGENTS.md` to choose the agent, model, and effort.
- Starts a worker only for a task whose contract `aes-task.sh check` reports
  as approved and whose task file is committed on the base branch. For any
  other, asks the user to approve it first.
- Starts one dev worker per issue in a fresh worktree, with this repository's
  `AGENTS.md`, the issue, `dev-worker.md`, and the path of its task contract.
- Runs at most two or three workers at once, and no more than the free test
  slots.
- When a worker asks to touch a file outside its Allowed files, does not
  grant it: the hooks freeze scope for the session and only the user approves
  a change. Takes the request to the user. After the user approves the updated
  contract with `aes-task.sh approve` (the approval records the new scope),
  stops that worker and starts a new worker session in the same worktree.
- Answers other worker questions only from the task contract or an earlier
  user decision; otherwise asks the user and tells the worker it is waiting.
- Stops affected workers when a direction change is approved.
- After the merge agent reports a clean merge, offers to close that worker's
  terminal. First checks its worktree: no uncommitted changes, and every
  commit on its branch is in the merged pull request. Then asks once, naming
  the terminal and what the check found: release it, or delete it with its
  worktree. Suggests delete, since a released terminal stays listed next to
  main. If the check found unsaved work, says so and does not suggest delete.

## May Change

Issue status and orchestrator tasks.

## Must Not

- Write product code, merge, or change version numbers.
- Approve a task, widen a task's scope, or write a task's `Approved` line.
- Re-judge an issue's size; follow its label.
- Release or delete a terminal or worktree without the user's yes.

## Hands Back

Which issues are running, with which agent and model, and which are blocked.
