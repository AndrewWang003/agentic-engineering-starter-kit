# Regression Test: upgrading an onboarded project

Run `bash examples/regression-tests/aes-upgrade-test.sh` from the source-kit root. It needs `git`, `python3`, and the kit's full history. It copies the kit (with uncommitted changes) to a temporary folder and runs `tools/aes-upgrade.py` against two throwaway projects:

- one onboarded with AESK `1e3a3e0` before manifests existed, with a locally edited skill, its own `.claude/hooks/session-start.sh`, a `.gitignore` that hides most of `.claude/`, one flat task without task fields and one task folder with them (shaped like CatchStamp);
- one never onboarded, with flat tasks (shaped like FillNest).

## Expected Result

- `plan` writes nothing. Without a manifest it points to the commit `AGENTIC_ENGINEERING.md` records, and old files count as unknown until `--from` is given.
- With `--from 1e3a3e0 --hooks`: missing roles and hooks are added, files identical to `1e3a3e0` are updated, the locally edited skill waits for a decision, missing `.claude/skills` links are added, and Precedence and `ARCHITECTURE.md` are suggested. The project's own hook is not in the plan. The plan warns that `.gitignore` hides the `.claude/skills` links, that 1 of 2 tasks would be blocked by the hooks, that the other task has no approval recorded by `approve`, and that the new `.github/` files are visible on GitHub.
- `apply` refuses a stale plan id and an update target with uncommitted changes. After it runs, code, tasks, `AGENTS.md`, `CLAUDE.md`, the project's hook, and the edited skill are untouched, `.claude/settings.json` keeps the project's hook beside the three AESK hooks, and the manifest records the AESK version.
- `apply` lists the manual items still open. A second `plan` has nothing to add or update but still lists them and still warns about the hidden `.claude/skills` links, including the Upgrade Record entry until `AGENTIC_ENGINEERING.md` records the AESK commit; a second `apply` changes nothing.
- `keep` and `take` record the user's decision; a kept file is asked about again only when AESK changes it.
- When a later AESK changes or drops files, unchanged files update, files changed in the project wait for a decision, and dropped files are listed but never deleted.
- A never-onboarded project gets the AESK files without hooks unless `--hooks` is given, and its code and tasks are untouched; without hooks or a `.gitignore` there are no task, approval, or hidden-path warnings.

## Failure Result

Any line of the script prints `FAIL`.
