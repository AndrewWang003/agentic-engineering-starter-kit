---
name: to-spec
description: Turn an aligned conversation into a project draft or one or more local task contracts.
---

# To spec

Read relevant project guidance, decisions, evidence and tests. Reuse agreed terms without re-interviewing. Never implement, approve or publish. For a chat-only draft, write no files.

- New project: give the `start-project` approval summary in chat. Never assume a destination.
- Existing project: draft `tasks/<id>/TASK.md` using the template selection in `start-task` and Specification in its `references/contract.md`. Map each acceptance scenario to at least one named check. Include Allowed files and one done command. Keep `Contract: Draft` and flag missing facts or checks. Ask only about consequential gaps.

## Parallel work

Default to one contract with sequential vertical slices. For requested parallel work, split independently verifiable pieces into separate contracts using the full template. Compare paths including globs, interfaces, stored data and behaviour. Give shared writes one owner. Record prerequisite task IDs under `Depends on`, including dependencies across disjoint files. Keep inseparable changes together. Define a combined scenario. Follow `.agents/roles/README.md` for the batch handoff.

Report the drafts and open questions. Hand off to `start-task` for QA planning where needed, approval and execution.
