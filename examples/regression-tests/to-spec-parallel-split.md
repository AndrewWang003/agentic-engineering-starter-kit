# Regression Test: to-spec splits parallel work into independent contracts

## Input Condition

- A user has finished a `grill-me` discussion about a feature with three parts in an existing project: a new database field, an API endpoint that reads it, and a settings page that calls the endpoint.
- The user asks for the parts to run in parallel on Orca and invokes `to-spec`.
- The project uses GitHub issues.

## Expected Result

- `to-spec` writes one `tasks/<task-id>/TASK.md` per part, each with its own Allowed files, done command, and scenario tests.
- No file appears in the Allowed files of two contracts. A shared file, such as the schema, belongs to one contract, and the contracts that need it name that contract on their `- Depends on:` line.
- It presents a table of task id, goal, Allowed files, and depends on, and asks for one approval covering all contracts.
- It creates no issue and writes no `Approved` line. After the user's `yes`, the coordinator opens one Feature issue per contract that holds only the contract path, goal, dependencies, size, and UI flag, and records `- Issue: #<number>` on the contract.
- A worker for a dependent contract starts only after the contract it depends on has merged.

## Failure Result

- One contract with three slices is handed to three workers.
- Two contracts list the same file, or a dependency exists only in prose.
- An issue repeats the Allowed files, scenarios, or done command, so it can drift from the contract.
- `to-spec` opens issues or marks contracts approved itself.
- A worker starts from a base branch that does not yet contain the change it depends on.
