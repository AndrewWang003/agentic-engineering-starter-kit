# AESK · Agentic Engineering Starter Kit

AESK helps you use coding agents on small projects while keeping control of scope, evidence and decisions. I built it while developing FillNest, a browser extension. The kit travels with each project as Markdown, local Skills and a Bash task check.

## Start here

Ask in your own language. Main is the project coordinator in Orca.

| Ask | What happens |
| --- | --- |
| “Start a project” or “Adopt AESK here” | Review destination, existing rules, proposed files and Git baseline before writing |
| “Connect this Notion project” | Map [goals and features](.agents/skills/manage-product/references/tracking.md). Agree on maintenance rights. Engineering tasks can stay in GitHub |
| “What's left?” | Read-only summary of accepted features, merged tasks, blockers, QA and decisions |
| “Discuss favorites and save our decisions” | Clarify gaps, preserve the original and verify the authorized Notion update |
| “Prepare the next batch” | Draft tasks with dependencies, scope and tests |
| “Send it to Main” | Recover missed steps. Main shows one plan with model choices and permissions before dispatch |
| “Prefer GPT this batch” | Override [project preferences](templates/AGENTIC_ENGINEERING.template.md) for that batch only |
| “Review the change” | Compare evidence with the contract and provide manual checks |

[Product tracking](.agents/skills/manage-product/SKILL.md) is optional. Orca Main or the solo owner updates authorized records at handoffs. Existing projects adopt kit changes through an [approved upgrade](.agents/skills/start-project/references/onboarding.md).

## What loads at startup?

Keep permissions, safety, delivery limits, acceptance and reading triggers in `AGENTS.md`. Aim for 4–8 KiB. The [size checks](.agents/skills/start-project/references/context.md) cover filled templates, existing rules, overrides and nested directories. They are manual workflow steps. A large existing project gets a split proposal before any unsafe append.

Read only the sections needed for the action. For example, a typo needs its local rules and surrounding text. Planning a storage change also needs module ownership and the migration requirements. Main lists those sections in the [task contract](templates/TASK.template.md) under Required Context. Workers report missing inputs to Main. Reading a file grants no permission to change it.

Keep current gates in `DEVELOPMENT.md` and history in task records. Reuse existing manuals for tests and releases. See the [context scenarios](examples/regression-tests/progressive-context.md) for boundary cases.

## How much process?

- **Trivial local edit** — state assumptions, edit and verify. Skip paperwork when project rules allow.
- **Small, low-risk solo task** — use the [short contract](templates/TASK-SMALL.template.md). For example, reproduce a sorting bug, define the expected order and test both duplicates and empty input.
- **Complex, sensitive or Orca change** — use the [full contract](templates/TASK.template.md). Keep only relevant risk, dependency and evidence sections.

If the idea is unclear, `grill-me` helps resolve decisions. Use `grill-mode` for deeper discussion, `to-spec` for a draft, `qa-planning-checkpoint` for consequential edge cases and `show-me` for a diagram. Skip aids you do not need.

Approve the scope, execution, checkpoint commits and acceptance authority in one decision. The agent verifies each slice. The [task review](templates/REVIEW.template.md) reports spec fit and project standards separately, with observations, gaps and any manual checks in your language. You decide acceptance unless explicitly delegated under the [contract rules](.agents/skills/start-task/references/contract.md).

## Local or checked delivery

Choose before work starts. Solo work without a required check can use a manual scope comparison and the done command. For Orca or checked PRs, use a trusted Git base. A failed required check blocks delivery.

| Change | Who handles it | How it lands |
| --- | --- | --- |
| Approval or revised terms | Maintainer verifies consent and the exact command | Authorized records-only commit on the trusted base, or a separately reviewed records PR |
| Implementation | Worker changes only the agreed scope | Check against the approved base, then review and verify the combined result |
| Final records | Coordinator or solo owner records the actual decision | Separate authorized records change after implementation lands. Use a new linked repair task after merge |

The optional CI template checks **implementation PRs**. It runs on every PR when installed. A new contract, changed approval or final record cannot authorize itself through this check. If every PR must pass it and there is no separately authorized path for records, leave this workflow disabled. Never skip checks based on a PR label or description.

In a managed project, use a trusted copy of the checker from the project directory.

```sh
bash .github/scripts/aesk-task-check.sh tasks/<id> <trusted-base-SHA>
```

- Preserve the template bullets, including `Acceptance: Not submitted`, and use a dated approval. Migrate older contracts before dispatch. Indent paths with two spaces. `src/` covers a subtree and `src/*.js` matches one level. Only `*` is a wildcard. Paths such as `app/[id]/page.tsx` are literal.
- The check compares terms and scope before and after the command. It includes both sides of moves, staged and unstaged changes and non-ignored new files. Task records are implicit. For `tasks/T9-login.md` use `tasks/T9-login-review.md`. Older short review names need explicit scope. List shared `DEVELOPMENT.md` and `VER` explicitly for coordinator work.
- Include one `Task: tasks/<id>` line in the PR body. CI reads the checker and contract from the base SHA. For a subfolder set `PROJECT_DIR` and review paths outside it separately.
- Reuse CI only for a clean candidate and matching [verification evidence](.agents/skills/start-task/references/contract.md#verification-evidence). Review the task mapping, consent, workflow and setup independently. Tests can run changed code. Use isolated runners without secrets. The check cannot authenticate chat consent or prevent edits.

## Running on Orca

[Main](.agents/roles/README.md) verifies the batch decision and [model choices](.agents/roles/model-selection.md). Each concurrent implementation gets a separate worktree and branch. Review prerequisites before consumers start. Check integration at each merge and the complete feature when its pieces exist. Medium and High risk or user request requires independent review.

## Try the kit

See the [minimal example](examples/minimal-example/README.md), real contracts in [tasks](tasks/) and [regression scenarios](examples/regression-tests/). Run `bash examples/regression-tests/task-check-test.sh` in this repository to exercise the checker in temporary Git repositories.

## How to stop using AESK

Use the onboarding record to identify kit-owned additions. Remove older hooks first as described in the upgrade guide. After approval, remove only the kit's links, Skills, roles, templates and optional GitHub files. Preserve existing project material and any useful decisions or evidence. Remove only the added import or sections from shared instruction files.

## Credits And License

This kit is released under the MIT License (see `LICENSE`). Parts are adapted from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT) and AIHero's Main Flow, and the review smell list comes from Martin Fowler's *Refactoring*. See `THIRD_PARTY_NOTICES.md` for what was adapted and the original licence notice.
