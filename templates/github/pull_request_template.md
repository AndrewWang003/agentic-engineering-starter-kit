Closes #
Task: tasks/

<!-- Closes: the task's pointer issue; delete the line if the task has none. Task: the task folder or file, read by the task check. -->

## What Changed

[One or two sentences.]

## Scenarios

| Scenario | Test or check | Result |
| --- | --- | --- |
| | | |

## Commands Run

```
[done command and other required checks, with their output]
```

## Self-Check

- [ ] `bash .github/scripts/aesk-task-check.sh <task> <base>` passes (Allowed files, approval, done command).
- [ ] VER and DEVELOPMENT.md are untouched when other pull requests run in parallel; they are updated after merge.
- [ ] ARCHITECTURE.md is updated if a module or its boundaries changed.
- [ ] No failures beyond the known-failures list.
- [ ] The ui label is set if the user interface changed.
