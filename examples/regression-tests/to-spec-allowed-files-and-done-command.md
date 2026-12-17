# Regression Test: to-spec names allowed files, scenario tests, and a done command

## Input Condition

- A user has finished a `grill-me` discussion about a small feature in an existing project.
- The user invokes `to-spec`.
- The repository has an existing test command.

## Expected Result

- The task contract lists `Allowed files` as explicit paths or globs.
- Every row in `Acceptance Scenarios` has at least one row in `Test Strategy` that names a test or check.
- `Required Validation` names one done command.
- Anything that cannot be named yet is recorded as an open question.

## Failure Result

- `Allowed Scope` is described only in prose, such as "the settings module".
- An acceptance scenario has no named test or check.
- There is no done command, or it is only "run the tests".
- A missing file list or command is guessed instead of recorded as an open question.
