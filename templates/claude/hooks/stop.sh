#!/usr/bin/env bash
# Stop hook: while files are changed, block finishing until every change is in scope and the done command passes.
# After 3 blocked attempts in a row it lets the agent stop and warns the user, so a failing check cannot loop forever.
. "$(dirname "$0")/aes-lib.sh"
aes_read_input
aes_off && exit 0
[ -n "$(aes_git_dir)" ] || exit 0
task="$(aes_active_task)"
[ -n "$task" ] || exit 0

dir="$(aes_state_dir)"
mkdir -p "$dir" 2>/dev/null
[ "$(aes_json .stop_hook_active)" = "true" ] || echo 0 >"$dir/retries"

block() {
  local n
  n=$(( $(cat "$dir/retries" 2>/dev/null || echo 0) + 1 ))
  echo "$n" >"$dir/retries"
  if [ "$n" -gt 3 ]; then
    printf '{"systemMessage": "AES: the task is not verified. %s Check %s before accepting the work."}\n' "$(printf '%s' "$1" | sed 's/[\\"]/\\&/g')" "$task"
    exit 0
  fi
  echo "AES: you cannot finish yet. $1" >&2
  [ -n "$2" ] && printf '%s\n' "$2" >&2
  exit 2
}

aes_check_frozen_scope "$dir" "$task" || block "$AES_SCOPE_CHANGED_MSG"

changed="$(aes_changed_files | grep -v -x -F -f "$dir/baseline" 2>/dev/null)"
[ -f "$dir/baseline" ] || changed="$(aes_changed_files)"
[ -n "$changed" ] || exit 0

allowed="$(aes_allowed "$task")"
outside=""
while IFS= read -r f; do
  [ -z "$f" ] && continue
  aes_path_allowed "$f" "$task" "$allowed" || outside="$outside$f
"
done <<EOF_CHANGED
$changed
EOF_CHANGED
[ -z "$outside" ] || block "These changed files are outside the Allowed files of $task. Revert them or ask the user to approve a scope change:" "$outside"

done_cmd="$(aes_done_cmd "$task")"
[ -n "$done_cmd" ] || block "$task/TASK.md has no done command. Ask the user to add one."

state="$( (git -C "$AES_ROOT" diff HEAD 2>/dev/null; printf '%s\n' "$changed") | cksum)"
[ "$state" = "$(cat "$dir/passed" 2>/dev/null)" ] && exit 0

log="$dir/done.log"
if (cd "$AES_ROOT" && bash -c "$done_cmd") >"$log" 2>&1; then
  echo "$state" >"$dir/passed"
  echo 0 >"$dir/retries"
  exit 0
fi
block "The done command failed: $done_cmd. Fix the cause, or report the failure to the user. Last lines of its output:" "$(tail -n 30 "$log")"
