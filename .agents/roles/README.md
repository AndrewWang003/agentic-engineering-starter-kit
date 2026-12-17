# Agent Roles

Optional role files for running several agents through an external
orchestrator such as Orca. The kit does not run agents itself.

The dispatcher hands a worker its role file together with the issue, so any
model playing a role follows the same rules. Keep one copy of each role here;
do not repeat it in tool-specific agent files.

| Role | Stage | File |
| --- | --- | --- |
| Spec agent | discuss, spec, split into issues | `spec.md` |
| Dispatcher | assign workers | `dispatcher.md` |
| Dev worker | implement one issue | `dev-worker.md` |
| Reviewer | check spec compliance, then quality | `reviewer.md` |
| Merge agent | merge one pull request at a time | `merge.md` |
| Release agent | release what is on main | `release.md` |
| Routing maintainer | propose model routing changes | `routing-maintainer.md` |

Every role also follows `AGENTS.md`. Where a role file and `AGENTS.md`
disagree, `AGENTS.md` wins and the agent stops to ask.

The user approves specs, direction changes, routing changes, and on-device
checks of user interface changes. No role can approve on the user's behalf.
