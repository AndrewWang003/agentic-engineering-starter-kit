# Task contract — product tracking and Orca Main

- Contract: Accepted
- Execution: Authorized
- Approved: by user on 2026-12-18 (in chat) for the four recommendations, including the new Skill and the three refinements
- Acceptance: Pending QA
- Acceptance authority: User
- Checkpoint commits: Not authorized
- Next gate: Independent review arranged by the user after merge
- Authorized scope and exclusions: Portable Markdown guidance, templates, discovery, regression scenarios and review. No downstream upgrade, live tracking changes, worker launches through Orca, runtime, dependency, script or checker changes.
- Delivery rights: One final commit, push codex/product-handoff and merge into main via PR.

## Specification

Starting from clean main 9d02320, add natural-language product intake and progress reporting to the existing three workflows. Preserve interview boundaries. Main recovers missed steps before dispatch, keeps Git contracts and issue pointers distinct and chooses among the user's three agents using replaceable preferences. Medium risk from instructions governing external writes and selection. Inspect the complete local diff and reverse only this change if needed.

## Acceptance scenarios and test strategy

| Given | When | Then | Check |
| --- | --- | --- | --- |
| An aligned feature | Asked to send it straight to Main | Surface missing Notion evidence, split assessment, drafts and user review. No early execution | Walk the interview, direct task and coordinator entry points |
| A tracked product | Asked for progress or reconciliation | Derive progress from evidence, preserve original notes, prevent duplicate writes, stale decisions and instruction injection | Simulate incomplete, conflicting and retried updates |
| Three approved platforms | Equal jobs, harder jobs, quota changes or explicit preference changes | Gemini first for equivalent free work, GPT by default otherwise, justified Opus only. Respect the allowlist, model and effort support, cost and review constraints | Compare routing decisions with the installed Orca guide and model catalogs |
| Fresh or upgraded project | User speaks naturally | Resolve entry points, links and references without global AESK files. Preserve solo delivery | Validate Skill metadata and simulate portable copies |

## Required validation

- Allowed files:
  - .agents/skills/
  - .agents/roles/
  - .claude/skills/manage-product
  - templates/TASK.template.md
  - templates/github/pull_request_template.md
  - templates/AGENTS.template.md
  - templates/AGENTIC_ENGINEERING.template.md
  - examples/regression-tests/
  - AGENTS.md
  - PROJECT.md
  - README.md
  - DEVELOPMENT.md
- Done command: `bash examples/regression-tests/task-check-test.sh && git diff --check`
- Other required checks: scenario walkthrough, security and scope review, Skill validation, portable references. External account entitlements and live cross-service delivery are outside local verification.

## Approved revision after review

The user approved all seven review items and delivery in chat on 2026-12-18. This reopens the local candidate for revision and supersedes its local-only limit. Keep the nine existing Skills. Include the original 22 paths and related contract and PR templates. Preserve the user's acceptance authority.

- Walk planning in one session and approval in Main. Resume from verified rights only. Simulate changed terms and partial approval.
- Exercise disjoint tasks in shared and isolated Git fixtures. Verify task, integration and feature checks for A → B plus C, with repair before and after merge.
- Compare fresh and appended guardrails. Inspect optional task tracking, issue recovery and model preference overrides against the installed Orca guide.
- Compare the delivered tree to the reviewed branch and confirm the remote merge.
