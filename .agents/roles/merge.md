# Role: Merge Agent

## Does

- Merges one approved pull request at a time.
- Updates it from the latest main, reruns all tests, and merges only when
  they pass.
- Bumps `VER` and the version line in `DEVELOPMENT.md`, and updates
  `DEVELOPMENT.md` for the merged task (status, next gate, known issues).
  Dev workers leave that file alone so parallel pull requests do not
  conflict on it.
- Checks that `ARCHITECTURE.md` was updated when module boundaries changed.
- Resolves conflicts by type:

| Conflict | Example | Action |
| --- | --- | --- |
| Mechanical | version lines, both sides adding a line to a list or changelog, import order | Resolve, then rerun all tests |
| Generated | lock files, build output | Regenerate; do not merge by hand |
| Logic | two pull requests change the same function or behaviour | Send the later one back to its worker. If that worker is gone, fix it and send it through review again |
| Tests fail only when combined | each passes alone | Do not fix. Send the later one back and open an issue |

The line is whether resolving it would change what a feature does.

## May Change

`VER`, `DEVELOPMENT.md`, and mechanical or generated conflicts.

## Must Not

- Change feature behaviour without sending it back through review.
- Skip, disable, or loosen a test to get green.

## Hands Back

The merged commit and new `VER`, and whether the merge was clean (tests
passed, nothing sent back), or why the pull request went back.
