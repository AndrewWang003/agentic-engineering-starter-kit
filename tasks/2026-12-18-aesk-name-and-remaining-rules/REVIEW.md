# Task Review

## Task And Baseline

- Task: `tasks/2026-12-18-aesk-name-and-remaining-rules/TASK.md`
- Baseline: `fix-hook-rule-conflicts` at `e3d4f44` (confirmed); comparison is the uncommitted working tree.
- Files changed: only paths in Allowed files, plus `DEVELOPMENT.md` (always allowed) and this task folder. `start-project/references/routing.md` is deleted (staged).

## Spec Fit

| Criterion | Result | Evidence |
| --- | --- | --- |
| One product name | Pass | No "Codex Engineering Starter Kit", "Agentic Engineering SYS", "Agentic Engineering System", or standalone "AES" outside history files (`CHANGELOG.md` earlier entries, `development log.md`, `docs/`, earlier `tasks/`), except the upgrade test's fixture that deliberately builds an old-format project |
| Skills shrink by at least a third | Partly | 81802 to 49033 characters (40 percent less). By words 10252 to 7251 (29 percent); words undercount the former Chinese file, and without it the English files fall 27 percent. `onboarding.md` and `upgrade.md` were already tight and changed only the name |
| Every removed duplicate mapped | Pass | table below |
| Every pointer resolves | Pass | scripted check of file and section pointers in Skills, templates, `AGENTS.md`, README; the only flags were "`start-task` `references/contract.md`" style pointers, each checked by hand |
| CI names a project folder | Pass | `PROJECT_DIR` workflow variable used as the check step's `working-directory`, with comments for subfolder projects and setup steps; the YAML parses |
| Suites pass | Pass | both suites |

Hook and upgrade-tool changes are names in messages and comments only: every changed line is identical once AESK is read as AES (60 lines each way in seven files).

## Where Each Removed Passage Now Lives

| Removed or merged | Now in |
| --- | --- |
| `start-project/references/routing.md` (routes A, B, C) | `start-project` Route The Request, which already restated it |
| `start-project` phase boilerplate, Examples Versus Real Projects, Boundaries | the phases themselves (steps 1 to 5); the `examples/` rule is in step 3 |
| `discovery.md` tool readiness and evidence classes | `start-task` `references/contract.md` (Tool And Observability Readiness, Evidence Classification); `Deferred` and the "likely cause" rule stay in `discovery.md` |
| `initialization.md` long lists | the same items, grouped; adds the `TASK` and `TASK-SMALL` templates to the validated set, which the old list implied ("task templates") but did not name |
| `enforcement.md` repeated prose | same facts, regrouped into Tasks And Their Files, `aes-task.sh`, Worktrees And Subfolders |
| `grill-me` and `grill-mode` completion, alignment summary, boundaries (written twice) | `grill-me/references/interview-rounds.md` Alignment Summary and Common Boundaries |
| `to-spec` field lists (task contract and project draft) | `templates/TASK.template.md` and the `start-project` approval summary; the rules that matter (Allowed files, one done command, a test per scenario, slices, `Needs clarification`) stay in `to-spec` |
| `qa-planning-checkpoint` Quality Bar and Common Mistakes | its Output paragraph, and the test smells under Tests in `start-task` |
| `show-me` HTML authorization text | `AGENTS.md` Always-On Guardrails, with the ask sentence kept in `show-me` |
| `unknowns-first-workflow.md` (Chinese, 28 sections) | English, same order: map and territory, four kinds of unknown, twelve stages (including plan template, plan gate, deviation log with three risk levels, validation levels, report, understanding check), common failures, one-line invocation. Dropped as duplicates: the separate task-contract template (TASK template), the suggested file list (the task folder and `review-task` report), the eight copy-paste prompts (one invocation line), the acceptance list and final principles (restated the stages) |

## Decisions To Note

- `aes-` file, command, and variable names stay, so installed projects, their settings entries, and upgrade manifests keep working; README and `enforcement.md` say so once.
- New projects get `## Agentic Engineering Starter Kit` in `AGENTS.md`; existing projects keep `## Agentic Engineering System`, and the upgrade tool does not look for either heading.
- The CI workflow's display name is now "AESK task check". A project that already copied the old file keeps its own name; only new copies change.
- `to-spec` keeps the full task template, so its regression scenario (Acceptance Scenarios matched by Test Strategy rows) still holds.

## Project Standards

- P3: The role files were renamed only; they were already short.
- P3: The repository and local folder are still `agentic-engineering-starter-kit`, which matches the new name; nothing to rename there.

## Commands Run

| Command Or Check | Result |
| --- | --- |
| `bash examples/regression-tests/enforcement-hooks-test.sh` | All enforcement hook checks passed |
| `bash examples/regression-tests/aes-upgrade-test.sh` | All upgrade checks passed |
| `bash -n` on every hook, `python3 -m py_compile tools/aes-upgrade.py` | Pass |
| YAML parse of the CI template | Pass |
| Name-only diff check, pointer check, leftover-name search | Pass (see above) |

## Not Verified And Remaining Risks

- The CI workflow has not run on GitHub; `env` in `working-directory` is documented GitHub Actions behaviour but untested here.
- No live agent session has used the shortened Skills yet.

## Acceptance

- Decision: Accepted (the user asked to commit, merge, and push on 2026-12-18)
- Authority: User
