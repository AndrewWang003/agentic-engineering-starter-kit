#!/usr/bin/env bash
# Set, show, or clear the active AES task for this worktree. Run from the project root.
# A task is a folder holding TASK.md or a single Markdown file:
#   bash .claude/hooks/aes/aes-task.sh set tasks/2026-12-17-login
#   bash .claude/hooks/aes/aes-task.sh set tasks/T012-login.md
#   bash .claude/hooks/aes/aes-task.sh show
#   bash .claude/hooks/aes/aes-task.sh clear
. "$(dirname "$0")/aes-lib.sh"
g="$(aes_git_dir)" || { echo "Not a Git repository." >&2; exit 1; }
[ -n "$g" ] || { echo "Not a Git repository." >&2; exit 1; }
case "$1" in
  set)
    t="${2%/}"; t="${t#./}"
    [ -n "$t" ] || { echo "Usage: aes-task.sh set tasks/<task-folder or task.md>" >&2; exit 1; }
    problem="$(aes_task_problem "$t")"
    [ -z "$problem" ] || { printf 'Not set. %s\n' "$problem" >&2; exit 1; }
    echo "$t" >"$g/aes-active-task"
    echo "Active task: $t. Edits are now limited to its Allowed files."
    ;;
  show) t="$(aes_active_task)"; echo "${t:-No active task.}" ;;
  clear) rm -f "$g/aes-active-task"; echo "No active task." ;;
  *) echo "Usage: aes-task.sh set tasks/<task-folder or task.md> | show | clear" >&2; exit 1 ;;
esac
