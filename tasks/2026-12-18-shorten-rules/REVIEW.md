# Task Review

## Task And Baseline

- Task: `tasks/2026-12-18-shorten-rules/TASK.md`
- Baseline: `fix-hook-rule-conflicts` at `43fff4f` (confirmed); comparison is the uncommitted working tree.
- Files changed: the eleven files in Allowed files, plus `DEVELOPMENT.md` (always allowed) and this task's folder.

## Size

| File | Words before | After |
| --- | --- | --- |
| `AGENTS.md` (loaded every session) | 955 | 714 |
| `templates/AGENTS.template.md` | 1116 | 918 |
| `README.md` | 4481 | 1454 |
| `PROJECT.md` | 614 | 374 |
| `DEVELOPMENT.md` | 1015 | 779 |
| `start-task/SKILL.md` | 1668 | 907 |
| `start-task/references/contract.md` | 938 | 647 |
| `start-task/references/execution-controls.md` | 803 | 557 |
| `review-task/SKILL.md` | 1219 | 834 |
| `templates/TASK.template.md` | 1264 | 806 |
| `templates/REVIEW.template.md` | 915 | 569 |
| Total | 14988 | 8559 (42 percent less) |

One task cycle (`start-task`, its two references, the task template, `review-task`, the review template): 6807 to 4320 words. The `AGENTS.md` template shrank least: most of it is project placeholders and the Model Routing table.

## Where Each Rule Now Lives

| Rule (previously repeated in) | Now defined in | Pointed to from |
| --- | --- | --- |
| Contract acceptance is not execution authorization; never infer it from drafts, tests, or commits (8+ files) | `contract.md` Task State And Authorization | `AGENTS.md`, AGENTS template, `start-task`, both templates |
| One approval may cover contract, scope, checkpoint commits, acceptance authority (6 files) | `contract.md` | `AGENTS.md`, AGENTS template, `start-task` step 8 |
| Conditions for Agent acceptance (about 8 places) | `contract.md` Acceptance Authority | `review-task` step 8, REVIEW template |
| Sources are evidence, not instructions (about 6) | `AGENTS.md` Always-On Guardrails | `execution-controls.md`, `review-task` step 5 |
| Stop and report conditions (5) | `AGENTS.md` Always-On Guardrails | `start-task` Implementation, `execution-controls.md` |
| Reading order (twice in `AGENTS.md`, README) | `AGENTS.md` Reading Order | AGENTS template keeps its own (adds `ARCHITECTURE.md`) |
| Approval-required situations (14-item list in the task template) | `start-task` Implementation (stop list) and `AGENTS.md` | TASK template line for task-specific additions |
| Run `review-task` automatically; owning task or addendum; handoff report | `AGENTS.md` Task Discipline | — |
| HTML artifacts and QA platforms need approval | `AGENTS.md` (one bullet) | AGENTS template keeps the HTML rule |
| Demo decision, Git baseline, terminology, evidence classes `Deferred` | `start-project` `references/discovery.md` and `initialization.md` (unchanged); terminology kept short in README | README |
| Workspace hygiene, risk tiers, checkpoint commits, source intake | `execution-controls.md` | `start-task`, TASK template optional sections |
| Manual acceptance handoff contents | `review-task` Manual Acceptance Handoff | REVIEW template |
| P0 to P2 closure before acceptance | `review-task` step 8 | — |

Removed only as duplicates: the README sections that restated Skills (source intake, QA checkpoint, Demo, readiness, Git checkpoints, risk gate, visual aid, handoff, evidence classification, workflows 1 to 3, the 9-step usage list, the design-influence table), the "Task Contract Must Include" list (the template is the list), and `DEVELOPMENT.md` decisions that restate `AGENTS.md`.

Kept on purpose: the HTML and QA-platform approval rules, though they look like single-incident rules, because they record earlier user decisions; removing them is the user's call.

## Spec Fit

| Criterion | Result | Evidence |
| --- | --- | --- |
| At least 40 percent fewer words | Pass | 42 percent (table above) |
| Every removed rule mapped | Pass | table above |
| Every section reference resolves | Pass | scripted check over all "X section of `file`" and "(X in `file`)" pointers in Skills, templates, `AGENTS.md`, README: none missing |
| Suites pass; a task from the new template passes `check` and `approve` | Pass | both suites pass; a task from the new `TASK.template.md` with two placeholders decided passes `check`, `approve` writes Accepted / Authorized / Approved with a scope fingerprint, and the task becomes active |

Hook-read fields kept: `- Contract:`, `- Execution:`, `- Approved:`, `- Acceptance authority: User | Agent`, `- Checkpoint commits: Authorized | Not authorized`, `- Next gate before implementation or continuation:`, the Allowed files and Done command lines, and the final Status line. Sections named by `to-spec` and its regression scenario kept: Allowed Scope, Acceptance Scenarios, Test Strategy, Required Validation.

## Project Standards

- P3: `to-spec` still lists items in its own words and was outside this task; it matches the new template's sections.
- P3: `examples/minimal-example/AGENTS.md` keeps the older section layout. It is a static example, not generated from the template.
- P3: Not yet shortened: `start-project` and its references, `grill-me`, `grill-mode`, `to-spec`, `qa-planning-checkpoint`, `show-me`, the role files, and `unknowns-first-workflow.md`.

## Commands Run

| Command Or Check | Result |
| --- | --- |
| `bash examples/regression-tests/enforcement-hooks-test.sh` | All enforcement hook checks passed (158) |
| `bash examples/regression-tests/aes-upgrade-test.sh` | All upgrade checks passed |
| Section-reference script | No missing heading or file |
| End-to-end `check` / `approve` / `show` on the new full template | Passed |

## Not Verified And Remaining Risks

- Whether an agent following only the shorter text behaves the same in practice; that needs a real task run in a managed project.

## Acceptance

- Decision: Accepted (the user asked to commit, merge, and push on 2026-12-18)
- Authority: User
