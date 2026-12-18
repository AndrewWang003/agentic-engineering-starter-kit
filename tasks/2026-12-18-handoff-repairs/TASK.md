# Task contract — handoff repairs

- Contract: Accepted
- Execution: Authorized
- Approved: by user on 2026-12-18 (in chat) for the six findings in the independent review of PR #17 and the kit
- Acceptance: Pending QA
- Acceptance authority: User
- Checkpoint commits: Not authorized
- Next gate: User QA after delivery
- Authorized scope and exclusions: Bounded follow-up to [delivery and slimming](../2026-12-18-delivery-and-slimming/TASK.md) and [product handoff](../2026-12-18-product-handoff/TASK.md). Preserve prior decisions. No downstream upgrades, new checker powers, dependencies, live tracking or worker launches.
- Delivery rights: One final commit, push codex/handoff-repairs and merge through a PR into main.

## Specification and validation

Local solo work from clean main 6c0c3d7. High risk because file matching controls scope before a command runs. Preserve the Bash 3.2 interface. Inspect the full diff before and after validation. Recovery is a separate revert of this delivery if approved.

| Scenario | Expected result and check |
| --- | --- |
| Literal routes and wildcard segments | Exercise positive and negative paths through the checker, including denied paths before commands run. |
| Single-file contracts sharing a prefix | Exercise full-stem review paths and require explicit scope for legacy aliases. |
| QA fails after merge | Test closed task rejection and a new linked active contract. Walk pre-merge and post-acceptance cases. |
| Matching SHAs with local changes | Exercise a changed worktree and audit the evidence rules for staged, unstaged and new files. |
| Tracked solo work | Walk authorized and read-only transitions without Orca. |
| Template and root references | Resolve the paths in a portable copy and inspect the source template. |

- Allowed files:
  - templates/github/scripts/aesk-task-check.sh
  - templates/AGENTS.template.md
  - templates/AGENTIC_ENGINEERING.template.md
  - examples/regression-tests/task-check-test.sh
  - examples/regression-tests/product-handoff.md
  - .agents/roles/README.md
  - .agents/roles/reviewer.md
  - .agents/skills/review-task/SKILL.md
  - .agents/skills/start-task/SKILL.md
  - .agents/skills/start-task/references/contract.md
  - .agents/skills/manage-product/SKILL.md
  - .agents/skills/manage-product/references/tracking.md
  - README.md
  - DEVELOPMENT.md
- Done command: `bash examples/regression-tests/task-check-test.sh && git diff --check`
- Other required checks: Bash syntax, security and scope review, staged whitespace, portable links, remote merge and tree comparison.
