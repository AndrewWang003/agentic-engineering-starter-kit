# Task contract — 2026-12-18-progressive-context

- Contract: Accepted
- Execution: Authorized
- Approved: by the user on 2026-12-18 (in chat) for the proposed AESK step one, including drafting and immediate implementation
- Acceptance: Pending QA
- Acceptance authority: User
- Checkpoint commits: One verified AESK commit authorized by the user on 2026-12-18 after review
- Next gate: User trial after integration. See [task review](REVIEW.md).
- Authorized scope and exclusions: Step one only. Change AESK guidance, templates and examples. No managed project changes, new Skill, script, automation, dependency, runtime configuration or checker changes.
- Delivery rights: Local solo, manual scope comparison. The user authorized commit, push and merge on 2026-12-18. Publish the task branch and integrated main. No release. Downstream adoption is a separate task.

## Specification

Keep essential instructions visible across agents and load project knowledge by task. Today the template invites detailed manuals, onboarding appends without measuring, and workers lack a place to find required references. Preserve safety, permissions, branch and deployment limits, acceptance, project exceptions and existing approvals. Keep the three workflows.

Use the agreed AESK budgets as design limits. The [Codex discovery guide](https://developers.openai.com/codex/guides/agents-md/) (2026-12-18, “How Codex discovers guidance”) gives a default 32 KiB combined limit. Other clients and the reported runtime failure remain unverified.

## Acceptance Scenarios and Test Strategy

| Given | When | Then | Check |
| --- | --- | --- | --- |
| A new foundation | Fill the template | Root at most 8 KiB, hard limits and valid local routes visible | Measure a filled sample and inspect its rules |
| Existing rules and overrides | Adopt, upgrade or revise | Detect growth and cumulative overflow before writes, preserve originals and propose a safe split | Byte boundaries, nested paths, shadowed rules and large-project dry run |
| A trivial edit or growing status file | Select documents | Skip unrelated manuals, retain current decisions and gates | Trace template and example routes |
| Two Orca workers | Assign different inputs or omit a needed one | Main verifies scoped references, workers pause on gaps without gaining rights | Trace contracts through dispatch and review |
| Existing workflows | Review the diff | Preserve guardrails, reference integrity, checker behaviour and portable files | Manual security and link review, Bash regression |

## Required Validation

- Allowed files:
  - AGENTS.md
  - README.md
  - DEVELOPMENT.md
  - CHANGELOG.md
  - templates/AGENTS.template.md
  - templates/DEVELOPMENT.template.md
  - templates/TASK.template.md
  - .agents/skills/start-project/references/context.md
  - .agents/skills/start-project/references/initialization.md
  - .agents/skills/start-project/references/onboarding.md
  - .agents/skills/start-task/SKILL.md
  - .agents/skills/to-spec/SKILL.md
  - .agents/skills/review-task/SKILL.md
  - .agents/roles/README.md
  - examples/minimal-example/AGENTS.md
  - examples/regression-tests/progressive-context.md
- Done command: `bash examples/regression-tests/task-check-test.sh && git diff --check`
- Other required checks: Inspect all changed and new files against scope before and after validation. Exercise the Markdown scenarios using synthetic inputs and record limitations.

## Risk and delivery

Medium risk from downstream rule visibility. Clean main at `092ea0c`, branch `codex/progressive-context`. Verify routing and budgets first, then handoff and review together. Use local Markdown, shell and disposable byte samples. Revert only task edits if requested. Live trial and acceptance remain with the user.
