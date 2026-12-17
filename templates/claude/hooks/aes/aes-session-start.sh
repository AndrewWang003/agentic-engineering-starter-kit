#!/usr/bin/env bash
# SessionStart hook: tell the agent which AESK task is active and what it may change.
. "$(dirname "$0")/aes-lib.sh"
aes_read_input

if aes_off; then
  echo "AESK enforcement is off for this session (AES_HOOKS=off)."
  exit 0
fi
if [ -z "$(aes_git_dir)" ]; then
  echo "AESK enforcement is inactive: this project is not a Git repository."
  exit 0
fi

dir="$(aes_state_dir)"
mkdir -p "$dir" 2>/dev/null && aes_changed_snapshot >"$dir/baseline"
task="$(aes_active_task)"

if [ -z "$task" ]; then
  echo "AESK: no active task in this worktree. Only tasks/, DEVELOPMENT.md, and these project documents may change: $(aes_no_task_files | tr '\n' ' ')"
  echo "For any other change, even a small one, use the start-task Skill; the user approves it by running aes-task.sh approve in their own terminal; for a task they already approved (for example one handed to you in a worktree), run: bash .claude/hooks/aes/aes-task.sh set tasks/<task-folder or task.md>"
  exit 0
fi

aes_check_frozen_scope "$dir" "$task" >/dev/null
problem="$(aes_task_problem "$task")"
[ -n "$problem" ] || problem="$(aes_scope_unapproved "$task")"
if [ -n "$problem" ]; then
  printf 'AESK active task: %s. It cannot be enforced yet, so edits outside the task file and DEVELOPMENT.md are blocked. %s\n' "$task" "$problem"
  exit 0
fi
echo "AESK active task: $task (read $(aes_task_file "$task") before working)."
nd="$(aes_not_done_file "$task")"
if [ -f "$AES_ROOT/$nd" ]; then
  echo "WARNING: an earlier session stopped without finishing this task. Read $nd, tell the user, and fix the failed check first. Never report the task as done while that file exists."
fi
pf="$(aes_pause_file "$task")"
if [ -f "$AES_ROOT/$pf" ]; then
  echo "PAUSED: an earlier session paused this task to ask the user: $(aes_pause_reason "$task") Read $pf. Once the user has answered, remove it (rm $pf) and continue; while it exists the task is not done."
fi
echo "Allowed files (edits elsewhere are blocked):"
aes_allowed "$task" | sed 's/^/- /'
echo "Done command (runs before you can finish while files are changed): $(aes_done_cmd "$task")"
