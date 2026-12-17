# Changelog

## Unreleased

- Hook scope hardening: hooks and the CI check now work in a project that is a subfolder of a repository (paths compared project-relative, changes elsewhere ignored, one active task per project folder; a project at the repository root keeps its existing state files). `approve` records a fingerprint of the approved Allowed files and done command on the `Approved` line; if either changes later, `set` refuses the task, the active task blocks edits and finishing, and `check`, session start, and CI say so until the user approves again. The CI check now also fails for a task with no recorded approval, so tasks approved only in chat need one `approve` before their pull requests pass. The README's "How To Stop Using The Kit" lists everything AES adds and says to uninstall the hook entries before deleting the scripts.
- Hooks and rules agree: `aes-task.sh approve` records the approval on its own `- Approved: by ... (aes-task.sh approve)` line and sets `Contract: Accepted` (the rules' word, not `Approved`) and `Execution: Authorized`, so the agent can move `Execution` to `In progress` or `Paused` without `set` refusing the task later; older Execution-line approvals still count, in the hooks and in `tools/aes-upgrade.py`. An agent that must stop and ask the user writes the task's PAUSED note (`PAUSED.md` or `<task>.PAUSED.md`): the `Stop` hook lets it stop without the done command and without a NOT-DONE record, still blocks out-of-scope changes, and tells the user why; session start shows the note and CI and `review-task` treat the task as not done. With no active task, `PROJECT.md`, `ARCHITECTURE.md`, `CONTEXT.md`, `AGENTIC_ENGINEERING.md`, `VER`, and `docs/adr/` may now be edited (a project can replace the list with `.claude/aes-no-task-files.txt`), so the spec, interview, merge, and upgrade steps work; source changes, however small, still need an approved task, as `start-task` and the README now say. The merge role bumps `VER` on main after merging and resolves conflicts under the pull request's task.
- Orca parallel readiness: `aes-task.sh set` now refuses a task until `aes-task.sh approve` has recorded its approval, so an orchestrated worker can start only approved work; `approve` takes several tasks with one `yes` (setting no active task) so a batch of issues can be approved before workers start; `check` reports whether approval is recorded. The dispatcher no longer grants files outside Allowed files (the user does, then the worker restarts), dev workers set their approved task and leave `DEVELOPMENT.md` to the merge agent, the spec agent writes one contract per issue for batch approval, `.agents/roles/README.md` maps the roles to Orca, and `AGENTS.template.md` gains the Model Routing table the roles cite. `tools/aes-upgrade.py plan` warns how many complete, unaccepted tasks lack recorded approval, since the user must run `approve` for them once after upgrading.
- Task usability, from a live CatchStamp run: the hooks read only correctly formatted `Allowed files` and `Done command` lines (the done command in backticks), so prose no longer counts, and a refusal lists near-miss lines with their numbers. New `aes-task.sh check` validates without setting anything; new `aes-task.sh approve`, for the user in a terminal, updates the approval fields, records who and when, and sets the active task. A single-file task's report (`tasks/T901-review.md` by task id, or `<file stem>-review.md`) is allowed while it is active, `review-task` names the path with an example, and review files are never counted or set as tasks. A passing done command blocks one stop so the agent hears it before its final report (at most twice per session), and is kept for `aes-task.sh show`. `start-task` shows the exact field format, and `templates/TASK-SMALL.template.md` covers low-risk small tasks.
- Upgrades: `tools/aes-upgrade.py` brings an onboarded project to the kit's current commit. `plan` is read only; `apply` takes the approved plan id, adds missing AES files, updates only AES files that are unchanged since AES installed them, and records `.agents/aes-manifest.txt` (AES version plus a Git blob hash per AES-owned file). Files changed in the project, or of unknown origin, wait for the user's `keep` or `take`; nothing is deleted and project-owned files are never written. `--from <commit>` recognises files from an onboarding that predates manifests. `plan` warns when `.gitignore` hides paths it writes, when the hooks would block tasks that lack `Allowed files` or a `Done command` (with a count), and when new `.github/` files would be visible on GitHub; `apply` and later plans keep listing the manual items still open. Route C sends already-onboarded projects to the new `start-project/references/upgrade.md`.
- Hooks now live in `.claude/hooks/aes/` with `aes-` names, beside the project's own hooks; `aes-install.sh --uninstall` removes only the AES entries. They accept single-file tasks (`tasks/T012-login.md`, NOT-DONE file `tasks/T012-login.NOT-DONE.md`) and fail closed when the active task has no Allowed files or done command. `enforcement.md` explains how the active task works across worktrees.
- Enforcement: Claude Code hooks in `templates/claude/hooks/` (installed by `start-project`, merged into `.claude/settings.json` without overwriting) inject the active task at session start, block edits outside its Allowed files, and block finishing until the done command passes (after three failed attempts they stop and record the task as not done in `NOT-DONE.md`); a CI workflow template runs the same checks for Codex and Gemini. `AGENTS.template.md` gains a Precedence section (project knowledge decides what, AES decides how), and onboarding adds a read-only conflict audit. The kit's no-scripts rule now names the hooks as the one exception. The dispatcher role asks, after a clean merge, whether to release or delete the finished worker's terminal.
- Existing-project onboarding (Route C) now has its own reference: inventory first, keep an existing `CLAUDE.md` and `AGENTS.md` and only add to them, never touch code or memory files, skip any path that already exists, and record what was added.
- Context budget: `AGENTS.md` keeps only always-on guardrails (95 to 67 lines after the merged role line); `start-task` (220 to 118) and `start-project` (259 to 136) move step-specific detail into references loaded at that step; added an English `unknowns-first-quick-start.md` so the default path no longer opens the 1,309-line full workflow.
- Added `.agents/roles/` with seven role files (spec, dispatcher, dev worker, reviewer, merge, release, routing maintainer) for use through an external orchestrator; `start-project` copies them.
- `start-project` now creates `ARCHITECTURE.md`, GitHub issue and pull request templates, and Claude Code loading files (`CLAUDE.md`, `.claude/skills/`); label commands live in `templates/github/LABELS.md`.
- Task contracts now name allowed files as an explicit path list, one test or check per acceptance scenario, and one done command; `to-spec`, `start-task`, and the review template check them.
- Narrowed the multi-agent scope rule: the kit still contains no runtime, scheduler, or queue of its own, but may describe how to run several agents through an external orchestrator such as Orca.
- Refreshed against `mattpocock/skills` `49dd158`: interviews now ask the decision frontier in numbered rounds with recommended answers, from one shared `grill-me/references/interview-rounds.md`.
- Added implementation-coupled, tautological, and horizontal-slicing test anti-patterns, seam notes, and a reproduce-first rule for hard bugs.
- Moved conditional `start-task` controls and `start-project` initialization into reference files behind explicit pointers.
- Added a judgement-only smell baseline to the `review-task` Project Standards axis and mechanical-versus-judgement classification for lessons.
- Added `qa-planning-checkpoint` as an optional project-local skill for behavior-changing tasks.
- Added `show-me` as an optional project-local skill for compact visual explanations.
- Added lightweight handoff, authorization-gate, and cross-task repair-ownership guidance adapted from applying the workflow in FillNest.
- Clarified task state fields, `DEVELOPMENT.md` update boundaries, explanatory HTML exceptions, and P0/P1/P2 review closure.
- Added conditional source-and-evidence intake guidance that preserves provenance, separates extraction from interpretation and authority, and escalates consequential uncertainty.
- Added a proportional risk-and-delivery gate covering risk tiers, optional isolation, security-validation triggers, repair-stop conditions, and human-controlled delivery.
- Refined project initialization with a conditional Demo decision, tool-and-observability readiness, a `DEVELOPMENT.md` foundation template, and an approved Git baseline.
- Added authorized checkpoint commits after complete verified vertical slices and a localized manual acceptance checklist and test guide.
- Added acceptance scenario and test strategy fields to task and review templates.
- Added `DEVELOPMENT.md` as the current project continuity file.
- Added bundled task authorization, automatic post-implementation review, and explicit User-or-Agent acceptance authority for fully observable work.
- Added portable source-kit bootstrap guidance, managed-project identity, and local workflow-package initialization rules.

## 0.3.0 - 2026-08-03

- Added project-adapted `grill-me`, `grill-with-docs`, and `to-spec` as optional requirement-entry skills.
- Made both grill skills self-contained instead of depending on separately installed `grilling` or `domain-modeling` skills.
- Adapted `to-spec` to create local project-definition drafts or task contracts instead of requiring an issue tracker.
- Added explicit handoffs from the entry skills to `start-project` and `start-task` while preserving the three core workflows.
- Added project-local Skill UI metadata and kept the entry skills explicitly invoked.

## 0.2.0 - 2026-08-03

- Adapted the AIHero Main Flow into the existing three-workflow Starter Kit without adding new Skills or infrastructure.
- Added decision-focused clarification and repository-first investigation to project and task discovery.
- Added concise specification, stable testing-interface, vertical-slice, blocker, and implementation-discipline guidance to `start-task`.
- Added one-behaviour-at-a-time red-green guidance for tasks where automated tests are appropriate.
- Split `review-task` into independent Spec Fit and Project Standards axes and added baseline confirmation.
- Updated project, task, and review templates to carry the new workflow outputs.

## 0.1.0 - 2026-07-14

- Reduced the project from the broader Agentic Engineering System concept into the minimal Codex Engineering Starter Kit.
- Kept only three workflows: start project, start task, and review task.
- Replaced central governance, system improvement, and evaluation structure with short templates and three practical Codex skills.
- Added `start-project` routing for new projects, existing-project changes, and existing-project onboarding.
- Added evidence classification guidance for working hypotheses.
