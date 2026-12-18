# Development

## Current Status

Task `2026-12-18-parallel-controls` awaits user acceptance. The checker and managed project templates use a trusted base contract, risk-based review and combined verification. No managed project was upgraded.

The kit is a file-based, portable workflow for starting projects, contracting and implementing tasks, and reviewing them with evidence. It keeps three core workflows (`start-project`, `start-task`, `review-task`) plus optional requirement-entry, QA-planning, and visual-explanation Skills. Work runs through Orca; `.agents/roles/README.md` gives the worker brief and who decides what. `templates/github/scripts/aesk-task-check.sh` checks a task's Allowed files, approval, and done command, run by the worker before reporting and by CI on every pull request. The Claude Code hooks, the upgrade tool, and six role files were removed on branch `aesk-slim` (task `2026-12-18-orca-slim`) because Orca already does what they duplicated. Task `2026-12-18-orca-efficiency` (pull request #15, merged 2026-12-18 at the user's request; its task record still awaits user acceptance) narrows what an Orca worker reads, makes the separate reviewer risk-based, and makes onboarding and upgrades check `.gitignore` and process-rule conflicts, from the review of the planned FishCam upgrade.

`main` is published to `origin` (GitHub) and work arrives through pull requests. Task `2026-12-17-orca-parallel-readiness` is merged (pull request #11, 2026-12-18); its task record still awaits user acceptance. Task `2026-12-17-orca-worker-handoff` is merged (pull request #12, 2026-12-18) at the user's request before the user ran the acceptance checks; its task record still awaits user acceptance. Branch `fix-hook-rule-conflicts` (tasks `2026-12-18-hook-rule-conflicts`, `2026-12-18-hook-scope-hardening`, `2026-12-18-shorten-rules`, `2026-12-18-aesk-name-and-remaining-rules`, accepted by the user) is merged into `main` on 2026-12-18 at the user's request, with #12's one-shot `pause` folded into the PAUSED note.

## Completed Work

- Core kit: project, task, review, and development templates; requirement-entry, QA-planning, and `show-me` Skills; source-evidence intake, risk-and-delivery gate, Git checkpoints, tool-and-observability readiness, and acceptance authority (task records in `tasks/2026-09-*` and `tasks/2026-10-15-*`).
- Portable source kit: managed-project manifest, local Skills as the source of truth, and the project-factory regression scenario.
- Pull requests #1 to #10 (2026-12): Claude Code loading files; external-orchestrator scope rule; Allowed files and done command in task contracts; `ARCHITECTURE.md` and GitHub templates; role files; on-demand references to cut context; safe onboarding of existing projects; enforcement hooks; the upgrade route; and task usability (`check`, `approve`, small task template). See `CHANGELOG.md`.
- Pull requests #11 and #12 and branch `fix-hook-rule-conflicts` (2026-12-17 to 18): fitted the hooks and role files to Orca workers (approval, pause, scope fingerprints, subfolder projects). Superseded by `aesk-slim`, which removes the hooks; see `CHANGELOG.md`.
- Shorter rules: each rule defined once; the always-on rules, task path, and README cut by 42 percent.
- AESK name and remaining rules: one product name, AESK (Agentic Engineering Starter Kit), with `aes-` file and command names kept for compatibility; `start-project`, the interview Skills, `to-spec`, `qa-planning-checkpoint`, `show-me`, and the unknowns-first reference shortened; the CI workflow takes a `PROJECT_DIR` for subfolder projects.

## Key Decisions

Rules that `AGENTS.md` already states (authority, stop conditions, guardrails, task discipline) are not repeated here.

- Keep the kit file-based and removable, with three core workflows (project start, task start, task review) and optional checkpoints around them. No own agent runtime, scheduler, workflow engine, database, web UI, or QA automation platform; describing an external orchestrator such as Orca is allowed.
- `.agents/skills/` is the repository-local source of truth; an agent reads the local Skill even when machine-global Skills are unavailable.
- Each rule is defined in one place: always-on rules in `AGENTS.md`, task state and acceptance authority in `start-task/references/contract.md`, conditional controls in Skill `references/` behind pointers with trigger conditions.
- Interviews ask the decision frontier in numbered rounds; "yes" accepts recommendations but never authorizes action, and high-risk alignment still needs explicit confirmation.
- Low-risk work stays lightweight; isolation, security validation, approval, and delivery controls grow only with risk.
- Git commits are explicit, approved recovery points: one initial foundation commit and, when authorized, one per verified vertical slice.
- A Demo is mentioned only when it could reduce consequential uncertainty; the user decides.
- Only the user approves a task's execution, in chat; the agent then records it on the task's `Approved` line. The task check refuses a task without it.
- Scope is enforced at pull request time (worker self-check and CI), not per edit: each Orca worker has its own worktree, so an out-of-scope change costs a rejected pull request, not damage.
- In parallel work, workers leave `DEVELOPMENT.md` to the coordinator.
- Use `DEVELOPMENT.md` for current state, `CHANGELOG.md` for release history, and ADRs for major decisions.

## Test Results

- `bash examples/regression-tests/task-check-test.sh`: 30 of 30 pass on the combined candidate (2026-12-18), under macOS Bash 3.2.
- Older per-task validation evidence lives in each task's `REVIEW.md`; the removed hook and upgrade tests are in Git history before `aesk-slim`.

## Known Issues

- Four task records still show `Acceptance: Pending QA` (`2026-09-09-source-evidence-risk-delivery-gates`, `2026-09-14-git-observability-demo-manual-qa`, `2026-09-19-portable-project-factory`, `2026-10-15-upstream-skills-refresh`), although their work is merged. Only the user can accept them or record documented limitations.
- Work from pull requests #1 to #10 has no task records in `tasks/`; its evidence is in the pull requests and `CHANGELOG.md`.
- `development log.md` remains as historical material; new continuity updates use this file.
- The Orca page in `.agents/roles/README.md` has not yet been exercised in a live Orca Run.
- Branch `fix-hook-review-gaps` holds uncommitted hook fixes that `aesk-slim` makes obsolete; the user decides whether to drop it.

## Next Steps

- Confirm a separate contract approval route before enabling required CI. Exercise a dependent Orca run and the hosted workflow before rollout.

- User: accept, or accept with limitations, `2026-12-17-orca-parallel-readiness` (merged in #11).
- User: accept `2026-12-18-orca-slim` (branch `aesk-slim`); if accepted, the open acceptance of `2026-12-17-orca-worker-handoff` (#12) becomes moot, since its hooks are removed.
- Run one real task in a managed project with the shortened rules and the AESK name, and compare the agent's behaviour with earlier tasks.
- Optional: rename the GitHub repository and local folder if the name AESK should show there too.
- User: accept, or accept with limitations, the four pending task records.
- User: accept, or accept with limitations, `2026-12-18-orca-efficiency` (merged in #15).
- Pull request #14 now conflicts with `main` in `README.md` (Running On Orca), `CHANGELOG.md`, and this file; merge `main` into it by hand before merging it.
- Upgrade FishCam as its own approved FishCam task (its `AGENTIC_ENGINEERING.md` requires one), following Upgrading in `onboarding.md`: list FishCam's branch, commit, worktree, local-merge, and `VER` rules under Exceptions; decide `.claude/skills/` against its `.claude/*` ignore rule; hold the CI workflow back, since none of its 131 task records has the lines the check reads.
- Try one small Orca Run in a managed project with the slim kit and record what breaks; add back only what that run needs.
- Consider archiving `development log.md` after user approval.
