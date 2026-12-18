# Task Contract (small)

## Task ID And Name

`2026-12-18-orca-efficiency`: Make Orca runs cheaper and make upgrades of existing managed projects (FishCam first) safe.

## Task State And Authorization

- Contract: Accepted
- Execution: Authorized (implemented; awaiting acceptance)
- Approved: by the user in chat on 2026-12-18 ("你直接起草合同然后直接开始工作吧", after the review of AESK under Orca and of the FishCam upgrade)
- Acceptance: Pending QA
- Acceptance authority: User
- Checkpoint commits: Authorized by the user in chat on 2026-12-18 ("推送并开 PR"): one commit, push, and a pull request from branch `aesk-orca-efficiency` (from `main` at `471c760`); no merge
- Next gate before implementation or continuation: User acceptance and merge

## Background

Findings of the review on 2026-12-18 (in chat):

- Confirmed: the worker brief tells a worker to read the contract and `AGENTS.md`, but the managed-project `AGENTS.md` Working Rules tell it to read `PROJECT.md`, `ARCHITECTURE.md`, `DEVELOPMENT.md`, and `README.md` too for medium and large work. In FishCam that is about 110 KB before work starts, per worker.
- Confirmed: the done command runs in the worker's task check, again in the reviewer's, and again in CI; a project's own CI often runs the full suite on push as well. FishCam's full browser suite has a 45-minute CI limit.
- Confirmed: every pull request gets a separate reviewer worker, whatever its risk.
- Confirmed: the generic worker brief names `VER`, a FishCam-only version field.
- Confirmed: FishCam's `.gitignore` hides `.claude/*`, so `.claude/skills/` links would never be committed and Orca worktrees would lack them; onboarding does not check for this.
- Confirmed: FishCam's `AGENTS.md` has process rules that the AESK Precedence section with `Exceptions: none` would override: the agent commits and pushes task branches itself, the agent creates its own worktree under `../FishCam-wt/`, the user merges locally after testing on a phone, and `VER` is raised at merge.
- Confirmed: FishCam's `AGENTIC_ENGINEERING.md` requires upgrades to run as an approved task in FishCam; the kit's Upgrading steps do not mention that. None of FishCam's 131 task records has the `Allowed files`, `Done command`, or `Approved: by` lines the task check reads.

## Goal

1. The Orca worker brief limits reading to the contract and `AGENTS.md` (other documents only when the contract names them), tells the worker to stay in the worktree Orca gave it, and leaves `DEVELOPMENT.md` and merge-time steps to the coordinator without naming `VER`. The managed-project `AGENTS.md` template says the same for Orca workers.
2. The Orca page and `start-task` say the done command holds the task's focused checks when the full suite is slow and already runs in the project's CI or at merge.
3. A separate reviewer worker is for tasks whose contract records Medium or High risk, or when the user asks; otherwise the worker's own `review-task` is enough. The reviewer reads the task check's CI result for the pull request's current head and reruns it only when CI did not run it.
4. Onboarding checks whether `.gitignore` hides AESK paths, audits process-rule conflicts by name (commits and pushes, worktrees and branches, pull request versus local merge, merge-time steps, task record format) and records each kept rule under Exceptions. Upgrading follows the project's own upgrade rule, reruns the conflict audit, and offers the CI workflow only for new tasks, saying that older task records fail the check.
5. `README.md`, `CHANGELOG.md`, and `DEVELOPMENT.md` describe the change.

## Scope And Done

- Allowed files (one path or glob per line below, indented; changing any other file is a scope expansion):
  - `.agents/roles/README.md`
  - `.agents/roles/reviewer.md`
  - `.agents/skills/start-task/SKILL.md`
  - `.agents/skills/start-project/references/onboarding.md`
  - `templates/AGENTS.template.md`
  - `README.md`
  - `CHANGELOG.md`
- Done command (one command whose passing output proves the task is done): `bash examples/regression-tests/task-check-test.sh && ! grep -nw VER .agents/roles/README.md templates/AGENTS.template.md && grep -q 'only when the contract names them' .agents/roles/README.md templates/AGENTS.template.md && grep -q 'check-ignore' .agents/skills/start-project/references/onboarding.md`
- Acceptance check: the user reads the diff, then uses the updated onboarding Upgrading steps on FishCam and one small Orca task there.

## Out Of Scope

- FishCam itself is not changed; its upgrade is a separate FishCam task.
- The task check script, the CI workflow template, and `to-spec` (open pull request #14 changes `to-spec`) are not changed.
- No new Skill, script, or dependency.

## Known Overlap

Pull request #14 (`aesk-issues-parallel-pr`) also edits `.agents/roles/README.md`, `README.md` ("Running On Orca"), `CHANGELOG.md`, and `DEVELOPMENT.md`. Edits here avoid its lines where possible; the `README.md` paragraph, `CHANGELOG.md`, and `DEVELOPMENT.md` will need a small manual merge with whichever lands second.
