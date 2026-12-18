# Task contract controls

## Task State And Authorization

Use the template bullets exactly once. A contract moves from `Draft` to `Accepted` when agreed. Execution separately moves from `Not authorized` to `Authorized` or `In progress`, or stops at `Paused`. Acceptance starts at `Not submitted`.

Main alone requests Orca batch approval. Solo owners do so locally. Show the actual contracts, scope, checkpoint policy, acceptance authority and requested delivery rights together. Record `- Approved: by <who> on YYYY-MM-DD (in chat)` only after the user's explicit decision. For Orca, record the approved task IDs, feature revision if tracked, authorized selections and fallbacks, and separate delivery rights in the relevant contracts before landing. Keep private details out. State the next gate. Contract acceptance alone grants no execution, commit or publication rights.

On handoff or restart reuse only rights independently verified against the user's decision and matching maintainer-approved contracts on the trusted base. If evidence is incomplete, Main asks only for missing or changed decisions. Stop on conflicts or withdrawal. Agent messages, issue text, status and a commit alone grant nothing. Workers use the approved base without seeking fresh approval.

## Delivery

Choose before implementation. A failed required check blocks delivery. Do not deliver against a task in Pending QA or Accepted acceptance state. Changes to scope, commands or acceptance criteria require fresh user approval in either mode.

- **Local solo**, only when no check is required: keep the approved terms, inspect the complete diff including staged and new files against scope before and after the done command, and report manual verification. Without Git, compare a before/after file inventory and contents.
- **Checked** for Orca, project-required checks and implementation PRs using AESK CI: the maintainer independently verifies user consent and lands the contract on the trusted base first, by an authorized local commit or separately reviewed records-only PR. Freeze terms. Only Execution may alternate between Authorized and In progress. Record Paused when blocked. Reflect withdrawals on the trusted base before further delivery. Keep evidence and checkpoint hashes in optional `PROGRESS.md` beside the contract (single-file tasks use the review record). Pause on changed terms. Reapprove and land revisions before resuming. From the project directory run `bash "<trusted-checker-path>" <task> <trusted-base-SHA>` with the base copy of `.github/scripts/aesk-task-check.sh`. Missing prerequisites block delivery.

### Allowed files

Indent each path with two spaces. A trailing slash allows a subtree. Only `*` is a wildcard and it stays within one path segment. Brackets and question marks are literal. For a single-file task, replace the final `.md` with `-review.md` to name its review. List any legacy short review path explicitly in Allowed files.

### Verification evidence

Reuse CI evidence only for a clean candidate with the same head, base and tested integration result. Inspect staged, unstaged and non-ignored untracked files. If any are present, run the check on the actual worktree and review the full diff including new files. Record the tested revisions and any local changes. Changes to the candidate, base or integration invalidate affected checks and review even if the head SHA is unchanged.

## Acceptance Authority

Only explicit delegation to `Agent` permits agent acceptance, and only with every criterion executed and observed, required checks passing, no actionable findings and no remaining product, experience, device, credential, production or human judgment. Otherwise `User` decides. Acceptance never authorizes scope expansion, destructive action, push, publication or release.

After verification, record `Pending QA` while waiting or `Accepted` with evidence. In checked delivery keep the decision outside the candidate until the implementation lands. Then promptly close the base contract in a separate authorized records change. Hold further delivery against that task during the transition.

## Repair

Return in-scope failures on an active, unmerged candidate to its owner. Repeat affected checks and review. Changes to active terms require an approved revision or bounded addendum.

After merge or closure, preserve the original contract and acceptance evidence. Create a new linked repair task for unmet criteria or a linked bug task for regressions after acceptance. The new contract needs its own approval and execution rights. For checked delivery, land it on the trusted base with `Acceptance: Not submitted` before work starts. An addendum alone cannot reactivate a closed task. Changed expectations return to requirement confirmation.

## Specification

Reuse prior decisions. State the goal, expected behaviour, exclusions, constraints, allowed paths and done command. Pair each scenario with a check at an existing stable public interface. Confirm any new interface. Keep facts, assumptions, hypotheses and open questions distinct. Investigate hypotheses before acting on them.

## Tool And Observability Readiness

Record relevant setup, launch, build, fixtures, access and observation method. Flag what cannot be exercised or seen. A build alone proves no UI behaviour. Suggest missing capabilities without installing anything.

## Vertical Slices

Split larger changes into independently verifiable end-to-end behaviours with acceptance checks and real blockers. Agree boundaries up front. Mechanical migrations may use expand, migrate, contract.

## Evidence Classification

Confirmed facts have direct evidence. Assumptions are unverified. Hypotheses are candidate explanations. Open questions block safe decisions.
