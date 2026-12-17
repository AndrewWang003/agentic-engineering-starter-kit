#!/usr/bin/env bash
# PreToolUse hook for Edit, Write, MultiEdit, NotebookEdit: block edits outside the active task's Allowed files.
# Exit 2 blocks the tool call and shows stderr to the agent. Paths outside the project are not checked.
. "$(dirname "$0")/aes-lib.sh"
aes_read_input
aes_off && exit 0
[ -n "$(aes_git_dir)" ] || exit 0

file="$(aes_json .tool_input.file_path)"
[ -n "$file" ] || file="$(aes_json .tool_input.notebook_path)"
[ -n "$file" ] || exit 0
case "$file" in /*) ;; *) file="$AES_ROOT/$file" ;; esac
case "$file" in "$AES_ROOT"/*) rel="${file#"$AES_ROOT"/}" ;; *) exit 0 ;; esac

case "$rel" in tasks/*NOT-DONE.md)
  echo "AESK: blocked edit to $rel. Only the Stop hook writes or removes it, once the done command passes." >&2
  exit 2 ;;
esac

task="$(aes_active_task)"
if [ -z "$task" ]; then
  aes_no_task_allowed "$rel" && exit 0
  {
    echo "AESK: blocked edit to $rel. There is no active task, so only tasks/, DEVELOPMENT.md, and these project documents may change:"
    aes_no_task_files | sed 's/^/- /'
    echo "For any other change, even a small one, use the start-task Skill (templates/TASK-SMALL.template.md suits a few-file change); the user approves it by running aes-task.sh approve in their own terminal. For a task they already approved (for example one handed to you in a worktree), run: bash .claude/hooks/aes/aes-task.sh set tasks/<task-folder or task.md>"
  } >&2
  exit 2
fi

if ! aes_check_frozen_scope "$(aes_state_dir)" "$task"; then
  echo "AESK: blocked edit to $rel. $AES_SCOPE_CHANGED_MSG" >&2
  exit 2
fi

aes_always_allowed "$rel" "$task" && exit 0
problem="$(aes_task_problem "$task")"
[ -n "$problem" ] || problem="$(aes_scope_unapproved "$task")"
if [ -n "$problem" ]; then
  printf 'AESK: blocked edit to %s. The active task %s cannot be enforced yet, so every other file is blocked. %s\n' "$rel" "$task" "$problem" >&2
  exit 2
fi

allowed="$(aes_allowed "$task")"
aes_path_allowed "$rel" "$task" "$allowed" && exit 0
{
  echo "AESK: blocked edit to $rel. It is not in the Allowed files of $task:"
  printf '%s\n' "$allowed" | sed 's/^/- /'
  echo "If this file must change, stop and ask the user to approve a scope change in $(aes_task_file "$task")."
} >&2
exit 2
