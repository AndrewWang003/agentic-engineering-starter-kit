# Task Contract Controls

Detail for `start-task` steps 3, 7, 8, and 10. Read the section the step points to.

## Tool And Observability Readiness

Before implementation, record only the capabilities relevant to this task:

- install, development, test, build, and launch commands;
- the test interface through which Codex must observe the real result;
- required fixtures, sample files, test accounts, credentials, devices, or services;
- whether Codex can execute the behaviour and whether it can observe the outcome;
- relevant Skills already available and missing capabilities worth recommending;
- behaviours that remain unverified because a capability is unavailable.

Running a command is not the same as observing the product. For example, a successful web build does not verify browser interaction, and a successful desktop compilation does not verify the application window. Recommend a relevant Skill when it would close a material validation gap. Do not install Skills or plugins without user approval, and do not claim completion for behaviour Codex could neither exercise nor observe.

## Specification

Synthesize the current conversation and repository evidence into the task contract. Do not restart discovery from zero.

If `to-spec` already created a task contract, verify it against the live repository and reuse it. Ask only about newly discovered high-impact gaps; do not repeat the completed interview.

The specification should state:

- the user-visible or system-visible problem;
- the expected solution and behaviours;
- user value, when relevant;
- implementation decisions that materially constrain the work;
- the stable public behaviour or interface through which the result will be tested;
- testing decisions and comparable existing tests;
- acceptance scenarios and test strategy when behavior correctness needs an explicit checkpoint;
- explicit out-of-scope behaviour.

Prefer an existing stable testing interface over introducing a new one. Confirm a new public interface with the user before implementation.

## Task State And Authorization

Keep task contract acceptance separate from execution authorization.

The task contract should state:

- `Contract`: `Draft` or `Accepted`;
- `Execution`: `Not authorized`, `Authorized`, `In progress`, or `Paused`;
- `Approved`: who approved and when, written only by `aes-task.sh approve` when the hooks are installed; the agent never writes it, and updating `Execution` leaves it in place;
- `Acceptance`: `Not submitted`, `Pending QA`, or `Accepted`;
- `Acceptance authority`: `Agent` or `User`;
- authorized slice or scope;
- next gate before implementation or continuation.
- whether checkpoint commits are authorized and their intended boundary.

Do not infer authorization from a draft contract, an accepted-but-unapproved contract, passing tests, a later commit, or an existing implementation. If authoritative files disagree about status or permission to proceed, stop and ask the user to reconcile them before editing or broadening scope.

Logically separate approvals may share one user interaction. When the approval summary clearly identifies the contract, execution scope, checkpoint policy, and acceptance authority, one explicit approval can authorize all four; do not ask for them again during ordinary in-scope execution.

## Acceptance Authority

Record who may make the final acceptance decision:

- `Agent`: Use only when every acceptance criterion can be reliably executed and observed by Codex, all required validation passes, review has no unresolved actionable findings, and no product judgment, user experience, production observation, real credential, device, or other human-only evidence remains.
- `User`: Use when any acceptance criterion depends on human judgment or on behaviour Codex cannot reliably execute and observe.

Default to `User` unless the task contract explicitly delegates acceptance to `Agent`. Acceptance authority does not authorize production, release, push, publication, destructive action, or scope expansion. Changing the recorded authority requires user approval.

## Vertical Slices

For work that cannot be completed safely as one small change, create a short sequence of vertical slices.

Each slice should:

- deliver a narrow but complete path through the affected layers;
- be independently demoable or verifiable;
- fit within one focused implementation pass;
- list genuine blockers;
- carry its own acceptance criteria.

Do not split ordinary feature work into separate data, backend, frontend, and test phases. A broad mechanical refactor may instead use an expand, migrate, contract sequence when individual vertical slices cannot remain valid.

Ask the user to approve the granularity and blockers as part of task-contract approval.

## Task Contract Must Include

- Task ID and name
- Background
- User value, when relevant
- Goal
- Current behaviour, when relevant
- Expected behaviour
- Specification summary
- Testing interface
- Tool and observability readiness, including relevant or suggested Skills and unverified behaviour
- Source and evidence intake, when external artifacts materially affect the task
- Acceptance scenarios and test strategy, when relevant
- Vertical slices and blockers, when needed
- Task state and authorization: `Contract`, `Execution`, `Acceptance`, authorized scope, and next gate
- Acceptance authority and the evidence conditions that make Agent acceptance safe, when delegated
- Risk and delivery profile, when the tier changes execution controls
- Checkpoint commit policy and recorded slice checkpoints, when relevant
- Owning task or addendum, when cross-task behaviour is affected
- Allowed scope
- Forbidden scope
- Acceptance criteria
- Required validation
- Approval-required situations
- Assumptions
- Working hypotheses, when relevant
- Status

## Evidence Classification

Keep verified facts separate from theories:

- Use `Confirmed` for repository behaviour directly observed in code, data, or commands.
- Use `Assumptions` for reasonable operating assumptions that are not yet verified.
- Use `Working hypotheses` for possible root causes, likely explanations, or suspected failure sources.
- Use `Open questions` for facts that must be answered before safe implementation.

Do not record possible root causes as confirmed facts. Do not recommend implementation changes before the relevant working hypotheses are investigated or accepted as the basis for the task.
