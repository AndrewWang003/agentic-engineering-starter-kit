# Task Contract

For a low-risk change of a few files, use `TASK-SMALL.template.md`. Delete optional sections that do not apply.

## Task ID And Name

Status: Not yet defined

## Task State And Authorization

- Contract: Draft
- Execution: Not authorized
- Approved: Not yet; filled as `by <who> on <date>` only after the user's explicit yes
- Acceptance: Not submitted
- Acceptance authority: User | Agent
- Checkpoint commits: Authorized | Not authorized
- Authorized slice or scope: Status: Not yet defined
- Depends on: None
- Shared interfaces, data and behaviour affected: None
- Combined scenario and check (parallel work): Not applicable
- Delivery: No push or draft PR unless explicitly approved for named branches
- Next gate before implementation or continuation: User approval of contract, execution scope, checkpoint commits, acceptance authority and any requested delivery rights

These fields are defined in `.agents/skills/start-task/references/contract.md`.

## Background And Goal

- Background: Status: Not yet defined
- Goal: Status: Not yet defined
- User value: Status: Not relevant or not yet defined
- Current behaviour: Status: Not relevant or not yet defined
- Expected behaviour: Status: Not yet defined

## Specification

- Summary: Status: Not yet defined
- Implementation decisions: Status: Not yet defined
- Testing interface (stable public behaviour) and comparable existing tests: Status: Not yet defined

## Acceptance Scenarios

| Scenario | Given | When | Then | Priority |
| --- | --- | --- | --- | --- |
| Status: Not yet defined | Status: Not yet defined | Status: Not yet defined | Status: Not yet defined | Status: Not yet defined |

## Test Strategy

Every acceptance scenario needs at least one row that names its test or check in `Command Or Check`.

| Scenario | Validation Level | Command Or Check | Notes |
| --- | --- | --- | --- |
| Status: Not yet defined | Status: Not yet defined | Status: Not yet defined | Status: Not yet defined |

## Allowed Scope

- Allowed files (one indented path per line, trailing / for a subtree, * within one segment):
  - Status: Not yet defined
- Allowed behaviour changes: Status: Not yet defined
- Forbidden scope: Status: Not yet defined
- Approval-required situations beyond the stop list in `start-task`: Status: None

## Acceptance Criteria

- Status: Not yet defined

## Required Validation

- Done command (one command whose passing output proves the task is done): `Status: Not yet defined`
- Other required checks: Status: Not yet defined

The task check (`.github/scripts/aesk-task-check.sh`) reads the Allowed files list and the Done command line exactly as written above; keep their format.

## Facts And Unknowns

- Confirmed facts: Status: Not yet defined
- Assumptions: Status: Not yet defined
- Working hypotheses: Status: None yet
- Open questions: Status: Not yet defined

## Optional Sections

### Vertical Slices

| Slice | Complete Behaviour | Acceptance Criteria | Blocked By | Status | Checkpoint |
| --- | --- | --- | --- | --- | --- |
| Status: Not yet defined | Status: Not yet defined | Status: Not yet defined | None | Draft | Not yet verified or committed |

### Risk And Delivery Profile

- Risk tier and drivers: Low | Medium | High; Status: Not yet defined
- Base state (branch, commit, relevant pre-existing changes): Status: Not yet recorded
- Isolation: Not required | Branch | Worktree | Other approved boundary
- Security validation triggers: None known | Credentials | Permissions | Dependencies | Untrusted input | Sensitive data | External network | Other
- Delivery method: Direct local change | Reviewable branch | Pull request | Human-controlled release
- Stop conditions beyond those in `AGENTS.md`: None

### Checkpoint Commits

- Commit boundary: After each complete verified slice | Task completion only
- Base branch and commit: Status: Not yet recorded
- Commit-message convention: Status: Project convention or not yet defined

### Tool And Observability Readiness

- Install, launch, test, and build commands: Status: Not yet defined
- Interface through which the real result is observed: Status: Not yet defined
- The agent can execute the behaviour / observe the outcome: Yes | Partial | No
- Required fixtures, accounts, credentials, devices, or services: Status: Not yet defined
- Relevant or suggested Skills: Status: None known
- Behaviour that will remain unverified: Status: None known

### Source And Evidence Intake

| Source And Version | Format And Reader | Useful Locator | Extracted Claim | Confidence Or Conflict | Intended Use |
| --- | --- | --- | --- | --- | --- |
| Status: Not yet defined | Status: Not yet defined | Status: Not yet defined | Status: Not yet defined | Status: Not yet defined | Status: Not yet defined |

### Owning Task Or Addendum

- Related accepted behaviour affected, cross-task repairs, and required addendum: Status: None known

### Workspace Hygiene

- Pre-existing worktree state, expected durable files, rebuildable output, and cleanup decision: Status: Not yet defined
