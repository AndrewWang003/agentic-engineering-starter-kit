# AESK · Agentic Engineering Starter Kit

AESK helps you use coding agents on small projects while keeping control of scope, evidence and decisions. I built it while developing FillNest, a browser extension. The kit travels with each project as Markdown, local Skills and a Bash task check.

## Start here

| What you want | What to ask your agent |
| --- | --- |
| Start a project | “Use `start-project` to define the first version. Show me the summary and destination before writing.” |
| Adopt AESK | “Use `start-project` to inspect my existing repo. Show the proposed additions and conflicts first.” |
| Change a managed project | “Use `start-task` to fix empty search results. Show the scope and how you will prove the fix.” |
| Verify a change | “Use `review-task` to compare the result with the contract and flag anything I need to try.” |

For a new project, approve the destination and summary including the Git baseline. An existing project keeps its code and notes. Check ignored paths and conflicting project rules before approving changes by path. Future kit updates require an [explicit upgrade](.agents/skills/start-project/references/onboarding.md).

## How much process?

- **Trivial local edit** — state assumptions, edit and verify. Skip paperwork when project rules allow.
- **Small, low-risk task** — use the [short contract](templates/TASK-SMALL.template.md). For example, reproduce a sorting bug, define the expected order and test both duplicates and empty input.
- **Complex, sensitive or parallel change** — use the [full contract](templates/TASK.template.md). Keep only relevant risk, dependency and evidence sections.

If the idea is unclear, `grill-me` helps resolve decisions. Use `grill-mode` for deeper discussion, `to-spec` for a draft, `qa-planning-checkpoint` for consequential edge cases and `show-me` for a diagram. Skip aids you do not need.

Approve the scope, execution, checkpoint commits and acceptance authority in one decision. The agent verifies each slice. The [task review](templates/REVIEW.template.md) reports spec fit and project standards separately, with observations, gaps and any manual checks in your language. You decide acceptance unless explicitly delegated under the [contract rules](.agents/skills/start-task/references/contract.md).

## Local or checked delivery

Choose before work starts. Solo work without a required check can use a manual scope comparison and the done command. For Orca or checked PRs, use a trusted Git base. A failed required check blocks delivery.

| Change | Who handles it | How it lands |
| --- | --- | --- |
| Approval or revised terms | Maintainer verifies consent and the exact command | Authorized records-only commit on the trusted base, or a separately reviewed records PR |
| Implementation | Worker changes only the agreed scope | Check against the approved base, then review and verify the combined result |
| Final records | Coordinator or solo owner records the actual decision | Separate authorized records change after implementation lands. Pending and accepted tasks are closed to further delivery |

The optional CI template checks **implementation PRs**. It runs on every PR when installed. A new contract, changed approval or final record cannot authorize itself through this check. If every PR must pass it and there is no separately authorized path for records, leave this workflow disabled. Never skip checks based on a PR label or description.

In a managed project, use a trusted copy of the checker from the project directory.

```sh
bash .github/scripts/aesk-task-check.sh tasks/<id> <trusted-base-SHA>
```

- Preserve the template bullets, including `Acceptance: Not submitted`, and use a dated approval. Migrate older contracts before dispatch. Indent paths with two spaces. `src/` covers a subtree and `src/*.js` matches one level.
- The check compares terms and scope before and after the command. It includes both sides of moves, staged and unstaged changes and non-ignored new files. Task records are implicit. List shared `DEVELOPMENT.md` and `VER` explicitly for coordinator work.
- Include one `Task: tasks/<id>` line in the PR body. CI reads the checker and contract from the base SHA. For a subfolder set `PROJECT_DIR` and review paths outside it separately.
- Review the task mapping, consent, workflow and setup independently. Tests can run changed code. Use isolated runners without secrets. The check cannot authenticate chat consent or prevent edits.

## Running on Orca

Orca manages worktrees, dependencies and messages. AESK defines the [worker brief and handoff](.agents/roles/README.md). Review one batch plan, then one result row per task. Low-risk workers review their own changes. Medium and High risk tasks and user requests get an independent reviewer. Only reuse CI results for matching head and base revisions. Optional GitHub issues point to the contract. Only explicitly authorized branches and draft PRs may be published.

## Try the kit

See the [minimal example](examples/minimal-example/README.md), real contracts in [tasks](tasks/) and [regression scenarios](examples/regression-tests/). Run `bash examples/regression-tests/task-check-test.sh` in this repository to exercise the checker in temporary Git repositories.

## How to stop using AESK

Use the onboarding record to identify kit-owned additions. Remove older hooks first as described in the upgrade guide. After approval, remove only the kit's links, Skills, roles, templates and optional GitHub files. Preserve existing project material and any useful decisions or evidence. Remove only the added import or sections from shared instruction files.

## Credits And License

This kit is released under the MIT License (see `LICENSE`). Parts are adapted from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT) and AIHero's Main Flow, and the review smell list comes from Martin Fowler's *Refactoring*. See `THIRD_PARTY_NOTICES.md` for what was adapted and the original licence notice.
