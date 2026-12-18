# Task review — delivery and simplification

Baseline main 471c760 with the pre-existing parallel-controls edits. Compared against the initial local snapshot as well as HEAD. Preserved the old task files, branch and patch. This review covers the AESK working tree. Independent Orca review covered the two trial tasks only.

## Spec fit — pass for the local scope

| Check | Observed evidence |
| --- | --- |
| Bash 3.2 task check | `bash examples/regression-tests/task-check-test.sh && git diff --check` passed with 45 checks and no whitespace errors. Closed and malformed states, file generation and masked contract edits reproduced before fixes. Both rendered templates pass. |
| Workflow and onboarding | Parsed five YAML files. Ran both CI shell steps locally with eight PR bodies and two Git fixtures (root and subfolder). A replacement checker never ran. Candidate acceptance blocked. New and appended rules resolve three handoff references. Eight Skill links resolve. |
| Simplification | The same six files fell from 4,129 to 1,759 whitespace-separated words (57.4%). Short contract 190 to 60, review 611 to 82. No throughput claim. |
| Orca trial | Registered the approved temporary local CLI. Two development workers started from 147d2b6. Independent review passed both candidates. Local integration commits 9410530 and a68d89d. The coordinator needed a follow-up for records. Commit 12e69cb saved only the reviews, pending decisions and shared state. The final checker then rejected both tasks on that base before running commands. No source kit commit or remote operation. |

## Project standards — pass with rollout limits

Scope covers the roles, task and review Skills, onboarding, templates, regression examples, README, PROJECT, DEVELOPMENT and these task records. No dependency, permanent automation, new Skill or new workflow. GitHub issues point to contracts. The PR integration below reconciles the parallel branch.

The trial used a committed temporary snapshot of the portable package. The final checker additionally validates protected terms in HEAD and the index. It passed again on A (0fe66af, seven CLI tests) and B (00ed84b, exact sample output) against the original base. Combined stdout matched the three expected lines including case and duplicates. Blank query returned 2. Both trial reviews repeated the integration table. For this small example, orchestration and reporting took substantially more effort than the CLI itself. Prefer solo delivery for similar changes. The final wording clarifies cross-candidate verification and reapproval.

Timing on this Mac with one untracked in-scope file and a no-op done command (10 interleaved runs per version, median): 80 ms for the initial worktree, 165 ms with repeated contract parsing and 116 ms after batching Git object lookups. The extra pre/post checks remain measurable. This is a local fixture, not a measure of end-to-end productivity.

Hosted CI, branch protection, real project upgrades and a live dependent consumer were not exercised. Required CI needs a separate authorized route for records. The checkout, workflow and test environment remain trust boundaries. Local scope checks cannot authenticate consent. Trial data under the temporary directory may be cleared by the OS.

## PR integration

Resolved seven conflicts against main d2d875e on the parallel branch fdcbaf2. Preserved risk-based review, exact head and base CI reuse, the bounded worker brief, upgrade safeguards and historical task records. The local pre-merge snapshot retains the old patch. The final six files total 1,814 words, down 56.1% from the initial 4,129.

Reran all 45 checks, shell syntax, whitespace checks against both parents, five YAML parses, eight PR inputs, both Git fixtures and the handoff link checks. Verified the issue forms omit scope fields and the full template records dependencies. The delivery addendum replaces the old Issue field assertions with workspace and PR references. The historical task remains pending QA. The live trial predates this reconciliation and did not test risk-based dispatch.

## User acceptance

Pending user decision. From the trial directory, run `python3 notes.py tea < sample.txt`. Expect Tea time, Green TEA and Tea time in that order. Compare the two review records to the result. Capture differing output and the revision on failure. Accept, request repair or accept with documented limits.
