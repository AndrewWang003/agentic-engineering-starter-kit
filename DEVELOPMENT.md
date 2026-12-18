# Development

## Current status

[PR #14](https://github.com/AndrewWang003/agentic-engineering-starter-kit/pull/14) integrates parallel task splitting and [simplified delivery](tasks/2026-12-18-delivery-and-slimming/REVIEW.md) with the risk-based review and upgrade safeguards from #15 and #16. No existing managed project was upgraded.

## Completed work and decisions

- Keep project foundation, task contract and task review as the three workflows. Use short templates for low-risk work and expand only relevant checks.
- Use the [contract rules](.agents/skills/start-task/references/contract.md) for approval and closure, the [Orca handoff](.agents/roles/README.md) for risk-based review and integration. GitHub issues point to contracts.
- Preserve historical acceptance decisions in tasks/. Merges alone grant no acceptance.

## Verified

45 Bash 3.2 regression checks, both task templates, local workflow steps, fresh and appended instruction pointers, and one local two-worker Orca trial with independent review. See the linked review for scope and results.

## Limits and next gate

- Hosted Actions and protected branch policies remain untested. Establish a separate authorized records path before requiring CI.
- User acceptance of the pilot and any downstream upgrades remain separate decisions.
