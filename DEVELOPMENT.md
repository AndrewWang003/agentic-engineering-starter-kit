# Development

## Current Status

The kit is a file-based, portable workflow for starting projects, contracting and implementing tasks, and reviewing them with evidence. It keeps three core workflows (`start-project`, `start-task`, `review-task`) plus optional requirement-entry, QA-planning, and visual-explanation Skills. Claude Code hooks enforce each task's Allowed files and done command, `tools/aes-upgrade.py` upgrades managed projects, and `.agents/roles/` describes how to run several agents through an external orchestrator such as Orca.

`main` is published to `origin` (GitHub) and work arrives through pull requests. Task `2026-12-17-orca-parallel-readiness` is merged (pull request #11, 2026-12-18); its task record still awaits user acceptance. Task `2026-12-17-orca-worker-handoff` is merged (pull request #12, 2026-12-18) at the user's request before the user ran the acceptance checks; its task record still awaits user acceptance. Branch `fix-hook-rule-conflicts` (tasks `2026-12-18-hook-rule-conflicts`, `2026-12-18-hook-scope-hardening`, `2026-12-18-shorten-rules`, `2026-12-18-aesk-name-and-remaining-rules`, accepted by the user) is merged into `main` on 2026-12-18 at the user's request, with #12's one-shot `pause` folded into the PAUSED note.

## Completed Work

- Core kit: project, task, review, and development templates; requirement-entry, QA-planning, and `show-me` Skills; source-evidence intake, risk-and-delivery gate, Git checkpoints, tool-and-observability readiness, and acceptance authority (task records in `tasks/2026-09-*` and `tasks/2026-10-15-*`).
- Portable source kit: managed-project manifest, local Skills as the source of truth, and the project-factory regression scenario.
- Pull requests #1 to #10 (2026-12): Claude Code loading files; external-orchestrator scope rule; Allowed files and done command in task contracts; `ARCHITECTURE.md` and GitHub templates; role files; on-demand references to cut context; safe onboarding of existing projects; enforcement hooks; the upgrade route; and task usability (`check`, `approve`, small task template). See `CHANGELOG.md`.
- Orca parallel readiness (pull request #11): `set` requires recorded approval, `approve` takes several tasks, roles match what the hooks allow, roles map to Orca, and a Model Routing table template.
- Orca worker handoff (pull request #12): a worker waiting for an answer is recorded as paused, not failed; roles say a scope change continues in a new session in the same worktree.
- Hook and rule conflicts: approval on its own `Approved` line, a PAUSED note that lets the agent stop to ask (written by hand or with `aes-task.sh pause "<question>"`), and project documents editable without a task.
- Hook scope hardening: projects in a repository subfolder, approval bound to the approved scope by a fingerprint (also checked in CI), and complete removal steps in the README.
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
- Only the user approves a task's execution, through `aes-task.sh approve` in their own terminal. The approval carries a fingerprint of the approved scope, and `set` accepts only approved, unchanged tasks, so orchestrated workers can start only approved work.
- In parallel work, dev workers leave `DEVELOPMENT.md` to the merge agent.
- Use `DEVELOPMENT.md` for current state, `CHANGELOG.md` for release history, and ADRs for major decisions.

## Test Results

- `bash examples/regression-tests/enforcement-hooks-test.sh`: all checks pass on `main` after merging `fix-hook-rule-conflicts` (2026-12-18), under macOS Bash 3.2.
- `bash examples/regression-tests/aes-upgrade-test.sh`: all checks pass on the same branch.
- Older per-task validation evidence lives in each task's `REVIEW.md`.

- Orca worker handoff: `enforcement-hooks-test.sh` (including new approval, worktree self-activation, and pause checks) and `aes-upgrade-test.sh` pass.

## Known Issues

- Four task records still show `Acceptance: Pending QA` (`2026-09-09-source-evidence-risk-delivery-gates`, `2026-09-14-git-observability-demo-manual-qa`, `2026-09-19-portable-project-factory`, `2026-10-15-upstream-skills-refresh`), although their work is merged. Only the user can accept them or record documented limitations.
- Work from pull requests #1 to #10 has no task records in `tasks/`; its evidence is in the pull requests and `CHANGELOG.md`.
- `development log.md` remains as historical material; new continuity updates use this file.
- The Orca mapping in `.agents/roles/README.md` has not yet been exercised in a live multi-worker Run.

## Next Steps

- User: accept, or accept with limitations, `2026-12-17-orca-parallel-readiness` (merged in #11).
- User: run the acceptance checks in `tasks/2026-12-17-orca-worker-handoff/REVIEW.md` (regression script, role wording, the two behaviour changes), then accept, accept with limitations, or send back `2026-12-17-orca-worker-handoff`; it is already merged in #12. Its `pause` now writes the PAUSED note instead of a one-shot flag.
- Run one real task in a managed project with the shortened rules and the AESK name, and compare the agent's behaviour with earlier tasks.
- Optional: rename the GitHub repository and local folder if the name AESK should show there too.
- User: accept, or accept with limitations, the four pending task records.
- Try one small multi-worker Orca Run in a managed project and record what breaks.
- Consider archiving `development log.md` after user approval.
