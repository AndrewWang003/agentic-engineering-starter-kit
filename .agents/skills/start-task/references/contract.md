# Task Contract Controls

The one place that defines task state, approval, and acceptance authority. `start-task`, `review-task`, `AGENTS.md`, and the task templates point here.

## Task State And Authorization

Record near the top of every task contract:

- `Contract`: `Draft` or `Accepted`. An accepted contract is a specification, not permission to start.
- `Execution`: `Not authorized`, `Authorized`, `In progress`, or `Paused`. Keep it current.
- `Approved`: `by <who> on <date>` and how (for example "in chat"), written only after the user's explicit `yes` in the current conversation. The task check refuses a task without it. A changed Allowed files list or done command needs a new approval.
- `Acceptance`: `Not submitted`, `Pending QA`, or `Accepted`.
- `Acceptance authority`: `User` or `Agent` (below).
- `Checkpoint commits`: `Authorized` or `Not authorized`, with the commit boundary.
- The authorized slice or scope, and the next gate.

Rules:

- Never infer authorization from a draft or accepted contract, passing tests, a later commit, or existing code. If the contract, `DEVELOPMENT.md`, `PROJECT.md`, or repository instructions disagree about status or permission to proceed, stop and ask the user to reconcile them.
- One explicit approval may cover the contract, execution scope, checkpoint commits, and acceptance authority when the approval summary names all four. Do not ask again for ordinary in-scope work afterwards.
- Permission to edit is never permission to commit, push, or publish.

Where the task check is installed, first land the approved contract on the trusted base by an authorized route. Use the template bullets and an ISO date. Freeze the specification, approval and delivery terms. Only active Execution progress may differ at delivery. Put hashes, observations and progress in PROGRESS.md beside a folder contract or the single-file review record. Pause on scope changes and land revised approval before continuing. Record acceptance separately after checking.

A batch approval may also grant push to named branches and draft PR creation when explicitly listed. Without these grants return local evidence. Merge and release remain with the user.

## Acceptance Authority

- `Agent` only when the contract explicitly delegates it, every acceptance criterion can be reliably executed and observed by the agent, all required validation passes, review leaves no actionable finding, and no product judgment, user experience, production observation, real credential, device, or other human-only evidence remains.
- `User` in every other case. It is the default, and changing it needs the user's approval.
- Acceptance authority never covers production, release, push, publication, destructive action, or scope expansion.

## Specification

Synthesize the conversation and repository evidence; do not restart discovery. If `to-spec` already wrote the contract, check it against the live repository and ask only about new high-impact gaps. State:

- the problem and the expected behaviour, and user value when relevant;
- implementation decisions that constrain the work;
- the stable public behaviour or interface the tests use, with comparable existing tests. Prefer an existing interface; confirm a new public one with the user;
- acceptance scenarios and a test strategy that names at least one test or check per scenario, when correctness needs them;
- what is out of scope.

## Tool And Observability Readiness

Record only what this task needs: install, run, test, and build commands; the interface through which the real result is observed; fixtures, accounts, credentials, devices, or services; whether the agent can execute the behaviour and observe the outcome; and what will stay unverified.

Running a command is not observing the product: a successful web build does not prove browser behaviour, and a desktop compile does not prove the window works. Suggest a relevant Skill when it would close a material gap, never install one without approval, and never claim behaviour the agent could neither exercise nor observe.

## Vertical Slices

When the work is more than one small change, split it into slices that each deliver a narrow, complete path through the affected layers, can be verified alone, fit one focused pass, and carry their own acceptance criteria and genuine blockers. Do not split ordinary work by layer (data, backend, frontend, tests); a broad mechanical refactor may use an expand, migrate, contract sequence instead. The user approves the granularity and blockers with the contract.

## Evidence Classification

- `Confirmed`: observed directly in code, data, or command output.
- `Assumptions`: reasonable but not yet verified.
- `Working hypotheses`: possible root causes or explanations. Never record one as confirmed, and do not change code for it until it is investigated or accepted as the task's basis.
- `Open questions`: facts that must be answered before safe implementation.
