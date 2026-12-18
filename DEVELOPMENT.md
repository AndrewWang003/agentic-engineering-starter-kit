# Development

## Current status

The [handoff repairs](tasks/2026-12-18-handoff-repairs/REVIEW.md) address the six findings from the independent review of [PR #17](https://github.com/AndrewWang003/agentic-engineering-starter-kit/pull/17). User acceptance is pending. No managed project was upgraded.

## Decisions

- Only `*` acts as a wildcard within a path segment. Single-file reviews use the complete task name. Older short review paths require explicit scope.
- [Contract controls](.agents/skills/start-task/references/contract.md) require fresh verification for local edits and a new linked repair after merge.
- [Orca Main or the solo owner](.agents/skills/manage-product/references/tracking.md) maintains authorized progress records. Workers return evidence.

## Verified and next

60 Bash 3.2 regression cases passed. Checked scope, portable references and all nine Skills and links. Next, review [handoff scenarios 7–10](examples/regression-tests/product-handoff.md) before adopting the changes downstream. Live tracking, worker routing, quota and hosted CI remain unverified. Establish a separate authorized records route before requiring implementation CI.
