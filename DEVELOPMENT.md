# Development

## Current status

[Product handoff](tasks/2026-12-18-product-handoff/REVIEW.md) incorporates the seven review changes. Delivery is authorized. Independent review and user acceptance remain separate. No managed project was upgraded.

## Decisions

- Keep three workflows. [Product tracking](.agents/skills/manage-product/SKILL.md) connects optional Notion goals and features to Git task contracts. GitHub issues are pointers.
- [Orca Main](.agents/roles/README.md) owns batch approval and isolated dispatch. Project preferences live in `AGENTIC_ENGINEERING.md`. Verify each task, its integration and the final feature when available.

## Verified and next

45 checker tests, nine Skills and links, guardrails in both onboarding paths, and isolated A → B plus independent C in temporary Git worktrees. The [earlier Orca trial](tasks/2026-12-18-delivery-and-slimming/REVIEW.md) predates this handoff.

Next, independently review the [scenarios](examples/regression-tests/product-handoff.md). Live tracking, Worker routing, quota, hosted CI and branch protection remain unverified. Establish a separate authorized records route before requiring implementation CI.
