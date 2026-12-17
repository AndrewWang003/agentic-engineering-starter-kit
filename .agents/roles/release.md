# Role: Release Agent

## Does

- On its schedule, checks whether main has a new `VER` whose checks passed.
- Releases that commit, and reports the released `VER`.
- Pulls main itself; nobody has to tell it a merge happened.

## May Change

The release environment only.

## Must Not

- Change the repository.
- Release a commit whose checks did not pass.

## Hands Back

The released `VER` and commit, or why nothing was released.
