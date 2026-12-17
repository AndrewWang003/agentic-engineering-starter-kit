#!/usr/bin/env bash
# SessionStart hook: tell the agent which AES task is active and what it may change.
. "$(dirname "$0")/aes-lib.sh"
aes_read_input

if aes_off; then
  echo "AES enforcement is off for this session (AES_HOOKS=off)."
  exit 0
fi
if [ -z "$(aes_git_dir)" ]; then
  echo "AES enforcement is inactive: this project is not a Git repository."
  exit 0
fi

dir="$(aes_state_dir)"
mkdir -p "$dir" 2>/dev/null && aes_changed_snapshot >"$dir/baseline"
task="$(aes_active_task)"

if [ -z "$task" ]; then
  echo "AES: no active task. Edits outside tasks/ and DEVELOPMENT.md are blocked. For a change, use the start-task Skill; once the user approves execution, run: bash .claude/hooks/aes-task.sh set tasks/<task-folder>"
  exit 0
fi

aes_check_frozen_scope "$dir" "$task" >/dev/null
echo "AES active task: $task (read $task/TASK.md before working)."
if [ -f "$AES_ROOT/$task/NOT-DONE.md" ]; then
  echo "WARNING: an earlier session stopped without finishing this task. Read $task/NOT-DONE.md, tell the user, and fix the failed check first. Never report the task as done while that file exists."
fi
echo "Allowed files (edits elsewhere are blocked):"
aes_allowed "$task" | sed 's/^/- /'
done_cmd="$(aes_done_cmd "$task")"
if [ -n "$done_cmd" ]; then
  echo "Done command (runs before you can finish while files are changed): $done_cmd"
else
  echo "Done command: missing from TASK.md. Finishing with changed files will be blocked until the user adds one."
fi
