#!/usr/bin/env bash
# Set, show, or clear the active AES task for this worktree. Run from the project root.
#   bash .claude/hooks/aes-task.sh set tasks/<task-folder>
#   bash .claude/hooks/aes-task.sh show
#   bash .claude/hooks/aes-task.sh clear
. "$(dirname "$0")/aes-lib.sh"
g="$(aes_git_dir)" || { echo "Not a Git repository." >&2; exit 1; }
[ -n "$g" ] || { echo "Not a Git repository." >&2; exit 1; }
case "$1" in
  set)
    t="${2%/}"
    [ -f "$AES_ROOT/$t/TASK.md" ] || { echo "No TASK.md in $t." >&2; exit 1; }
    [ -n "$(aes_allowed "$t")" ] || { echo "$t/TASK.md lists no Allowed files." >&2; exit 1; }
    [ -n "$(aes_done_cmd "$t")" ] || { echo "$t/TASK.md has no done command." >&2; exit 1; }
    echo "$t" >"$g/aes-active-task"
    echo "Active task: $t. Edits are now limited to its Allowed files."
    ;;
  show) t="$(aes_active_task)"; echo "${t:-No active task.}" ;;
  clear) rm -f "$g/aes-active-task"; echo "No active task." ;;
  *) echo "Usage: aes-task.sh set tasks/<task-folder> | show | clear" >&2; exit 1 ;;
esac
