---
name: to-spec
description: Turn agreed requirements into a project draft or local task contracts, including task splitting and validation planning.
---

# Specification

Read relevant project guidance, decisions, code and tests. Reuse agreements. Never implement, approve or publish. Chat-only drafts stay in chat. For a new project provide the `start-project` summary without assuming a destination.

For tracked changes verify [recording](../manage-product/SKILL.md) first. Include a safe feature reference, revision and confirmed decisions in each draft. Return missing evidence to the planner.

1. Own the split. Prefer one contract with verifiable slices. For tracked batches or parallel requests assess independent delivery. Compare globs, interfaces, data and behaviour. Give shared writes one owner. Keep inseparable changes together.
2. Before presenting drafts, use `qa-planning-checkpoint` when boundary cases or verification could change the solution. Map each scenario to a named check. Separate task checks from integration and final feature checks.
3. Draft `tasks/<id>/TASK.md` using [start-task](../start-task/SKILL.md) template rules and [contract controls](../start-task/references/contract.md). Include Allowed files and one focused done command. In full contracts use Required Context for any extra project documents the task needs. For parallel tasks record `Depends on` IDs and the final combined scenario. Require only behaviours available at that task's stage.
4. Return draft links, split rationale, dependencies and open questions to Main or the solo owner for `start-task`. Keep every draft unapproved. Flag unknown paths or checks rather than guessing.
