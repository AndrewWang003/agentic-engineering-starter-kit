# Development

## Current status

[Progressive context loading](tasks/2026-12-18-progressive-context/REVIEW.md) is approved for integration. User testing will follow in a separate managed project worktree. The [handoff repairs](tasks/2026-12-18-handoff-repairs/REVIEW.md) also await user acceptance.

## Decisions

- Keep hard limits in active instructions. Use [manual size checks](.agents/skills/start-project/references/context.md) and assign extra project sections per task through Required Context.
- Only `*` acts as a wildcard within a path segment. Single-file reviews use the complete task name. Older short review paths require explicit scope.
- [Contract controls](.agents/skills/start-task/references/contract.md) require fresh verification for local edits and a new linked repair after merge.
- [Orca Main or the solo owner](.agents/skills/manage-product/references/tracking.md) maintains authorized progress records. Workers return evidence.

## Verified and next

60 Bash 3.2 cases passed. Checked byte boundaries, synthetic contracts, portable references and all nine Skill links. Next, try the [context scenarios](examples/regression-tests/progressive-context.md) and review [handoff scenarios 7–10](examples/regression-tests/product-handoff.md) before downstream adoption. Live client loading, tracking, worker routing, quota and hosted CI remain unverified. Establish a separate authorized records route before requiring implementation CI.
