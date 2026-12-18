# Orca Main

Use the installed orchestration guide for operations and [contract controls](../skills/start-task/references/contract.md) for authority, delivery and repairs.

## Plan once

1. For tracked work recover [missing steps](../skills/manage-product/SKILL.md), even on direct dispatch. Verify the Notion revision and review the existing split. Return gaps to `to-spec`. Check readiness with `start-task`.
2. Main alone shows the batch. Include requirement and draft links, outcomes, exclusions, owners, files, risk, dependencies, checks and [model plan](model-selection.md). For each contract name only the required extra project documents and sections in Required Context. Reuse verified rights and request one decision for the rest. Separate records, tracking, commits, named pushes, draft PRs and issue closure. Merge and release stay with the user unless explicitly authorized.
3. Verify or obtain approval under contract controls. Land approved terms on the trusted base. Reconcile [issue pointers and progress](../skills/manage-product/references/tracking.md) within permission. Pause affected work on drift, missing evidence or revoked rights.

## Dispatch

Before every launch recheck the tracked requirement revision, current terms, prerequisites, selection and trusted base SHA. Verify required sections exist on that base and cover the project's reading triggers. Hold affected tasks on gaps. Start independent tasks together. Hold consumers until prerequisites pass review and merge into their actual base. Orca task success alone cannot release them.

Use supervised `worker-start`. Each concurrent implementation needs its own clean Orca Git worktree and branch from the verified base, even for disjoint files. Verify workspace and revision. Never share a writable checkout. For a linked issue, use `orca reference add <issue-url> --worktree <selector>` on the returned workspace and verify the link. Reconcile failed links without relaunching.

### Worker brief

Fill every placeholder. Supply the trusted base copy of `.github/scripts/aesk-task-check.sh` outside the candidate's control. Use the Orca assignment for a workspace created at launch.

```text
Read tasks/<id>/TASK.md and AGENTS.md. Trusted base: <SHA>.
Use only <assigned Orca worktree and branch>. Read other project documents only when the contract names them.
Follow Required Context when present. Pause and ask Main about missing or stale inputs. Reading grants no edit rights.
Scope and delivery rights: <approved slice, commits, push, draft PR>.
Issue: <reference or none>. Review: <self or independent>.
Leave shared state and merge steps to Main. For missing decisions,
scope changes or mismatched inputs, pause, ask and end your turn.
From <project directory> run before worker_done:
bash "<trusted-checker-path>" tasks/<id> <SHA>
Return files, checks, observations, gaps and candidate revision or exact diff.
Authorized PRs include one Task: tasks/<id> line. Use Closes #N only
with closure permission, otherwise Refs #N if linked. No merge or acceptance.
```

## Verify in order

- **Task.** Verify promised behaviour against available prerequisites. Low risk uses worker `review-task`. Medium, High or user request requires an [independent reviewer](reviewer.md). Resolve unknown risk first.
- **Integration.** Before each merge check the exact candidate with its current base, including new files. Follow [Verification evidence](../skills/start-task/references/contract.md#verification-evidence) for local changes and CI reuse. Record both SHAs, integrated revision and results. Recheck changed inputs. Block on conflicts, failures or missing evidence. A prerequisite can merge before its consumer exists.
- **Feature.** Once all required pieces exist, verify the combined scenario in isolation and recheck as revisions land. Hand off for acceptance only with complete evidence.

Main answers from approved decisions or escalates to the user. Refresh workers after revised terms land. Main saves reviews and decisions separately, updates authorized tracking at transitions and shared state after merge. Report one row per task with settings, tests, review, integration, blockers and next action.
