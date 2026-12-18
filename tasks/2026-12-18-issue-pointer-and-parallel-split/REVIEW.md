# Task Review

## Task And Baseline

- Task: `2026-12-18-issue-pointer-and-parallel-split`
- Baseline: `main` at `48c05ea` (confirmed), compared with the uncommitted working tree on branch `aesk-issues-parallel`
- Files changed: `.agents/roles/README.md`, `.agents/skills/start-task/SKILL.md`, `.agents/skills/to-spec/SKILL.md`, `templates/TASK.template.md`, `templates/TASK-SMALL.template.md`, `templates/github/ISSUE_TEMPLATE/feature.yml`, `templates/github/ISSUE_TEMPLATE/bug.yml`, `templates/github/pull_request_template.md`, `README.md`, `CHANGELOG.md`, `DEVELOPMENT.md`; new `examples/regression-tests/to-spec-parallel-split.md` and this task folder

## Spec Fit

Verdict: Pass, pending the user's re-approval of the corrected done command

| Criterion Or Scenario | Result | Evidence |
| --- | --- | --- |
| 1. `to-spec` writes one contract per parallel piece with disjoint Allowed files and `Depends on`; one contract with sequential slices otherwise | Pass | `to-spec` Route The Output, step 6, and the new Parallel Split section; scenario in `to-spec-parallel-split.md` |
| 2. `TASK.md` is the only source for scope; Feature form is a pointer; Bug form is intake | Pass | Feature form fields: contract path, goal, depends on, size, UI. Bug form has no Allowed files. Done command greps the field ids; Ruby YAML parse passes for all three forms |
| 3. Orca page: issue after approval only, `- Issue:` on the contract, worktree linked to the issue, PR closes it | Pass | `.agents/roles/README.md` steps 3 and 4 and the worker brief; `orca worktree create --issue` confirmed in `orca worktree create --help` |
| 4. `- Issue:` and `- Depends on:` lines in both templates, ignored by the check | Pass | Both templates; `task-check-test.sh` 8 of 8 still passes; `start-task` states the check ignores them |
| 5. README, `DEVELOPMENT.md`, `CHANGELOG.md` describe the flow; `aesk-slim` no longer called unmerged | Pass | diff of the three files |

- Changed files match `Allowed files`: yes, the task check reports every changed file in scope.
- Done command run, and its output: `Task check passed.` (8 of 8 regression cases, then the field and YAML checks).
- Planned validation covered, and deviations: the done command was corrected during implementation (see the contract's Deviation line); it needs the user's re-approval.
- Scope deviations: none. `tools/__pycache__/` (left from the removed upgrade tool, gitignored) is outside scope and was not deleted.

## Project Standards

Verdict: Pass with one P3 note

- P3: Orca's `--deps` waits for a worker to finish, not for its merge, so "start after the dependency merges" stays a coordinator step. The Orca page says why rather than repeating Orca's dependency feature, which keeps to `AGENTS.md`'s "never repeats what Orca already does".
- No new Skill, script, dependency, or automation; issue creation stays a user-approved coordinator step.

## Process Checks

- Authorization: approved in chat ("你直接来做吧"); no commit, push, or pull request made; checkpoint commits not authorized.
- Observation: the issue and Orca steps are documentation; no real issue, worktree, or Orca Run was created. They remain unverified until a live Orca Run.
- Workspace: cleanup candidates `tools/__pycache__/` and `tasks/.DS_Store` (both ignored), not deleted.

## Commands Run

```
bash templates/github/scripts/aesk-task-check.sh tasks/2026-12-18-issue-pointer-and-parallel-split main
  Scope: every changed file is in the Allowed files ...
  8 passed, 0 failed
  Task check passed.
```

## Manual Acceptance Handoff (中文)

目标：确认"grill-me → to-spec → 批准 → 指针 Issue → Orca worker → PR 关闭 Issue"这条流程写得清楚、可以照做。自动检查已证明：改动没超出范围，回归测试 8/8，Issue 表单 YAML 合法，不再要求重复填写范围。

1. 打开 `.agents/roles/README.md`，读顶部流程图和第 1–4 步。预期：你能照着做，不需要猜。通过 / 不通过：
2. 打开 `templates/github/ISSUE_TEMPLATE/feature.yml`。预期：只有合同路径、目标、依赖、大小、UI 这几项。通过 / 不通过：
3. 打开 `.agents/skills/to-spec/SKILL.md` 的 Parallel Split 一节。预期：拆分规则（文件不重叠、`Depends on`、一次批准）符合你的想法。通过 / 不通过：
4. 确认修正后的 done command（合同里的 Deviation 一行）。通过 / 不通过：

已知限制：Issue 和 Orca 这两步还没在真实运行里验证。最终选择：`Accepted`、`Needs repair` 或 `Accepted with documented limitations`。
