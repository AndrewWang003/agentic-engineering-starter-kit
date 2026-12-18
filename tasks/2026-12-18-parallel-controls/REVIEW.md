# Task review — parallel controls

Baseline: clean main at 471c760. User authorized commit and push in follow-up. No production or managed-project changes. User acceptance pending.

## Spec fit

The task check, CI workflow, regression suite, project and development notes, README, managed AGENTS, both task contracts, review and PR templates changed within scope. The managed handoff covers the proposed roles. Six corresponding source edits were applied in an isolated checkout after the original directory rejected writes.

| Scenario | Observed evidence |
| --- | --- |
| Contract and command integrity | In the first expanded suite the old script failed 13 of 23 cases. The replacement blocked changed scope, paused states and replacement commands without creating the marker. |
| Paths | Tests check both sides of a rename, staging, untracked paths, non-ASCII names, shared files and glob depth. |
| Delivery | Walkthrough: A changes storage, B consumes it and C edits unrelated copy. Dispatch A and C after approval. Start B from the merged A. If C merges after B's check, invalidate B's evidence and rerun against the new base. The reviewer returns evidence, the coordinator persists it, the user controls merge. This is a document walkthrough only. |
| CI | Parsed workflow YAML with Ruby. Ran both shell steps locally under Bash with eight PR body inputs and two template-based Git fixtures. Both valid candidates passed. Substituted PR checker was rejected in both and its marker stayed absent. |

## Project standards

Pending integration. No new runtime or dependency. The CLI still accepts a task and base. Reviewed changes against allowed paths. Reconciled with #15 at dd9fb92. Low risk uses self-review unless the user requests a reviewer. Medium and High require a separate reviewer. CI evidence must match both revisions. User acceptance remains open.

- Done command: bash examples/regression-tests/task-check-test.sh && git diff --check — 30 passed, 0 failed, no tracked whitespace errors.
- Bash 3.2 syntax checks for both scripts and git apply --check for agents.patch passed.
- Trusted approvals require a separate authorized route to the base. Existing tasks may need exact state lines and a dated approval. The workflow itself, project setup and code invoked by tests still require isolation and review. The checker covers the project directory and cannot authenticate a chat decision.
- No live Orca, GitHub Actions, branch protection or external project checks. No hosted setup or credentials used.

## 人工验收

1. 确认没有覆盖并行拆分分支。运行 bash examples/regression-tests/task-check-test.sh，预期 30 项通过。
2. 在测试项目先确认合同可独立审批入库。用已批准的两个独立任务和一个依赖任务试跑。依赖任务应等前置合并，未授权时不推送。
3. 在测试 PR 验证暂停、修改范围和移动范围外文件均被拦截。主分支变化后重新验证组合场景。记录失败的任务、两个提交号和实际输出。
4. 选择接受、需要修复或接受已记录的限制。
