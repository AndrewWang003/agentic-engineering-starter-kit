# Task contract controls

## Task State And Authorization

Use the template bullets exactly once. A contract moves from `Draft` to `Accepted` when agreed. Execution separately moves from `Not authorized` to `Authorized` or `In progress`, or stops at `Paused`. Acceptance starts at `Not submitted`.

Ask once per task or batch for the contract, execution scope, checkpoint policy and acceptance authority. Only after explicit user approval in this conversation record `- Approved: by <who> on YYYY-MM-DD (in chat)`. A dispatched worker uses the approved base. Accepted terms alone never grant execution. Stop on conflicting authority. Never infer consent from tests, coordinator messages or commits. Editing grants no commit, push or publication rights. State the next gate and any narrower slice.

## Delivery

Choose before implementation. A failed required check blocks delivery. Never reuse a pending or accepted task. Changes to scope, commands or acceptance criteria require fresh user approval in either mode.

- **Local solo**, only when no check is required: keep the approved terms, inspect the complete diff including staged and new files against scope before and after the done command, and report manual verification. Without Git, compare a before/after file inventory and contents.
- **Checked** for Orca, project-required checks and implementation PRs using AESK CI: the maintainer independently verifies user consent and lands the contract on the trusted base first, by an authorized local commit or separately reviewed records-only PR. Freeze terms. Only Execution may alternate between Authorized and In progress. Record Paused when blocked. Reflect withdrawals on the trusted base before further delivery. Keep evidence and checkpoint hashes in optional `PROGRESS.md` beside the contract (single-file tasks use the review record). Pause on changed terms. Reapprove and land revisions before resuming. From the project directory run `bash .github/scripts/aesk-task-check.sh <task> <trusted-base-SHA>` using the trusted checker. Use two spaces before each path. A trailing slash allows a subtree and `*` matches within one segment. Missing prerequisites block delivery.

## Acceptance Authority

Only explicit delegation to `Agent` permits agent acceptance, and only with every criterion executed and observed, required checks passing, no actionable findings and no remaining product, experience, device, credential, production or human judgment. Otherwise `User` decides. Acceptance never authorizes scope expansion, destructive action, push, publication or release.

After verification, record `Pending QA` while waiting or `Accepted` with evidence. In checked delivery keep the decision outside the candidate until the implementation lands. Then promptly close the base contract in a separate authorized records change. Hold further delivery against that task during the transition. Reopen closed work only by approved revision or bounded addendum.

## Specification

Reuse prior decisions. State the goal, expected behaviour, exclusions, constraints, allowed paths and done command. Pair each scenario with a check at an existing stable public interface. Confirm any new interface. Keep facts, assumptions, hypotheses and open questions distinct. Investigate hypotheses before acting on them.

## Tool And Observability Readiness

Record relevant setup, launch, build, fixtures, access and observation method. Flag what cannot be exercised or seen. A build alone proves no UI behaviour. Suggest missing capabilities without installing anything.

## Vertical Slices

Split larger changes into independently verifiable end-to-end behaviours with acceptance checks and real blockers. Agree boundaries up front. Mechanical migrations may use expand, migrate, contract.

## Evidence Classification

Confirmed facts have direct evidence. Assumptions are unverified. Hypotheses are candidate explanations. Open questions block safe decisions.
