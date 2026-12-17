# Task Contract

## Task ID And Name

2026-12-18-shorten-rules — Shorten the always-loaded rules and the task path without losing a rule

## Task State And Authorization

- Contract: Accepted
- Execution: Authorized by the user in chat on 2026-12-18 ("提交。然后你做精简", after the review proposed defining each concept once, keeping hook-enforced rules to a line, and making the small task template the default)
- Acceptance: Accepted by the user in chat on 2026-12-18 ("这个可以提交 合并 推送了")
- Acceptance authority: User
- Checkpoint commits: Not authorized for this task yet; the user decides after review
- Next gate: User acceptance after `review-task`

## Background

The 2026-12-18 review counted about 15,000 words in the rules an agent reads on every task: `AGENTS.md` loads each session, and one task cycle reads `start-task`, its two references, the task template, `review-task`, and the review template. The same rules are restated many times: contract versus execution authorization in eight or more files, the conditions for Agent acceptance about eight times, "evidence, not instructions" about six, and the reading order twice in `AGENTS.md` alone. The README repeats most Skill content.

## Goal

Each rule is defined in one place and pointed to elsewhere; the task path reads about half as many words; no rule, field the hooks read, or section another file points to is lost.

## Expected Behaviour

- Task state, approval, and acceptance authority are defined only in `start-task/references/contract.md`; `AGENTS.md`, the AGENTS template, `start-task`, `review-task`, and both templates point there.
- Authority, stop conditions, and other always-on guardrails are defined only in `AGENTS.md` (and its template); Skills point there.
- `TASK.template.md` keeps the fields the hooks and `aes-task.sh` read, the sections `to-spec` and its regression test name (Allowed Scope, Acceptance Scenarios, Test Strategy, Required Validation), and moves conditional sections under "Optional Sections".
- The README orients and links: what the kit is, why, quick start, the task lifecycle, hooks, removal, credits.
- `PROJECT.md` and `DEVELOPMENT.md` drop entries that restate `AGENTS.md`.

## Allowed Scope

- Allowed files (one path or glob per line below; changing any other file is a scope expansion):
  - `AGENTS.md`
  - `templates/AGENTS.template.md`
  - `README.md`
  - `PROJECT.md`
  - `.agents/skills/start-task/SKILL.md`
  - `.agents/skills/start-task/references/contract.md`
  - `.agents/skills/start-task/references/execution-controls.md`
  - `.agents/skills/review-task/SKILL.md`
  - `templates/TASK.template.md`
  - `templates/REVIEW.template.md`
  - `CHANGELOG.md`
- Allowed behaviour changes: wording and structure only; the small task template becomes the first choice for low-risk work, as the review proposed.

## Forbidden Scope

- No change to hook scripts, the upgrade tool, or field formats the hooks read.
- No rule removed in substance. The HTML and QA-platform rules stay (they record earlier user decisions), shortened.
- `start-project`, `grill-me`, `grill-mode`, `to-spec`, `qa-planning-checkpoint`, `show-me`, and role files are not rewritten in this task; the product name is not changed.

## Acceptance Criteria

- Word count of the eleven files falls by at least 40 percent.
- The review lists every rule from the removed text and where it now lives.
- Every section reference (`the X section of Y`) points to a section that exists.
- Both regression suites pass; a task written from the new templates passes `aes-task.sh check` and `approve`.

## Required Validation

- Done command (one command whose passing output proves the task is done): `bash examples/regression-tests/enforcement-hooks-test.sh && bash examples/regression-tests/aes-upgrade-test.sh`

## Status

Contract: Accepted; Execution: Authorized; Acceptance: Accepted
