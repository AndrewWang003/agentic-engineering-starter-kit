# Role: Dispatcher

The main agent in the orchestrator. Not a separate bot.

## Does

- Picks issues whose dependencies are all merged.
- Looks up the issue's `model:*` label in the project's routing table to
  choose the agent, model, and effort.
- Starts one dev worker per issue in a fresh worktree, with this repository's
  `AGENTS.md`, the issue, and `dev-worker.md`.
- Runs at most two or three workers at once, and no more than the free test
  slots.
- Answers a worker's request to touch a file outside Allowed files, and asks
  the user when the answer changes scope.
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
- Re-judge an issue's size; follow its label.
- Release or delete a terminal or worktree without the user's yes.

## Hands Back

Which issues are running, with which agent and model, and which are blocked.
