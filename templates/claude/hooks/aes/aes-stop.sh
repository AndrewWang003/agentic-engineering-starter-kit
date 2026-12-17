#!/usr/bin/env bash
# Stop hook: while the task has changes, block finishing until every new change is in scope and the done command passes.
# After 3 blocked attempts in a row it stops blocking so it cannot loop forever, but records the task as NOT done:
# it writes the task's NOT-DONE file (seen by the next session, review, and CI) and tells the user which check failed.
# An agent that must stop to ask the user writes the task's PAUSED note first (by hand or with aes-task.sh pause): the scope check still applies, but
# the done command is skipped and nothing is recorded as NOT done; the user is told the task is paused and why.
. "$(dirname "$0")/aes-lib.sh"
aes_read_input
aes_off && exit 0
[ -n "$(aes_git_dir)" ] || exit 0
task="$(aes_active_task)"
[ -n "$task" ] || exit 0

dir="$(aes_state_dir)"
nd="$(aes_not_done_file "$task")"
pf="$(aes_pause_file "$task")"
paused=""; [ -f "$AES_ROOT/$pf" ] && paused=1
mkdir -p "$dir" 2>/dev/null
[ "$(aes_json .stop_hook_active)" = "true" ] || echo 0 >"$dir/retries"

block() {
  local n
  n=$(( $(cat "$dir/retries" 2>/dev/null || echo 0) + 1 ))
  echo "$n" >"$dir/retries"
  if [ "$n" -gt 3 ]; then
    {
      echo "# NOT DONE"
      echo
      echo "The Stop hook gave up after 3 failed attempts on $(date -u '+%Y-%m-%d %H:%M UTC')."
      echo "This task is not done. Do not accept or merge it until this file is gone."
      echo "The Stop hook deletes this file once every change is in scope and the done command passes."
      echo
      echo "## Failed check"
      echo
      printf '%s\n' "$1"
      [ -n "$2" ] && printf '\n```text\n%s\n```\n' "$2"
    } 2>/dev/null >"$AES_ROOT/$nd"
    printf '{"systemMessage": "AESK: %s is NOT done. The agent stopped after 3 failed attempts. Failed check: %s See %s."}\n' "$task" "$(printf '%s' "$1" | tr '\n' ' ' | sed 's/[\\"]/\\&/g')" "$nd"
    exit 0
  fi
  echo "AESK: you cannot finish yet. $1" >&2
  [ -n "$2" ] && printf '%s\n' "$2" >&2
  exit 2
}

# A changed scope is a reason to stop and ask, so a paused task may stop; its changes are still checked against
# the scope this session started with.
aes_check_frozen_scope "$dir" "$task" || [ -n "$paused" ] || block "$AES_SCOPE_CHANGED_MSG"

allowed="$(aes_frozen_allowed "$dir" "$task")"
snapshot="$(aes_changed_snapshot)"
# New changes: files whose content differs from when the session started. Only these are scope-checked,
# so a file that was already dirty and untouched does not block.
if [ -f "$dir/baseline" ]; then
  changed="$(printf '%s\n' "$snapshot" | grep -v -x -F -f "$dir/baseline" | cut -f 1)"
else
  changed="$(printf '%s\n' "$snapshot" | cut -f 1)"
fi
# The done command also runs when a file in the Allowed files was already changed when the session
# started (a resumed task), and whenever the NOT-DONE file exists, so it can be cleared. The task's own files
# and DEVELOPMENT.md that were already changed do not count on their own.
needs_check=""
[ -n "$changed" ] && needs_check=1
[ -f "$AES_ROOT/$nd" ] && needs_check=1
if [ -z "$needs_check" ]; then
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    aes_always_allowed "$f" "$task" && continue
    aes_path_allowed "$f" "$task" "$allowed" && { needs_check=1; break; }
  done <<EOF_ALL
$(printf '%s\n' "$snapshot" | cut -f 1)
EOF_ALL
fi
[ -n "$needs_check" ] || exit 0
problem="$(aes_task_problem "$task")"
[ -n "$problem" ] || problem="$(aes_scope_unapproved "$task")"
[ -z "$problem" ] || [ -n "$paused" ] || block "The active task $task cannot be enforced yet. $problem"
state_now() { (git -C "$AES_ROOT" diff --relative HEAD 2>/dev/null; aes_changed_snapshot) | cksum; }

outside=""
while IFS= read -r f; do
  [ -z "$f" ] && continue
  aes_path_allowed "$f" "$task" "$allowed" || outside="$outside$f
"
done <<EOF_CHANGED
$changed
EOF_CHANGED
[ -z "$outside" ] || block "These changed files are outside the Allowed files of $task. Revert them or ask the user to approve a scope change:" "$outside"

if [ -n "$paused" ]; then
  echo 0 >"$dir/retries"
  printf '{"systemMessage": "AESK: %s is paused and not done, waiting for your answer: %s (see %s; the done command was not run)."}\n' "$task" "$(aes_pause_reason "$task" | sed 's/[\\"]/\\&/g')" "$pf"
  exit 0
fi

done_cmd="$(aes_done_cmd "$task")"

state="$(state_now)"
[ "$state" = "$(cat "$dir/passed" 2>/dev/null)" ] && exit 0

log="$dir/done.log"
last="$(aes_git_file last-done)"
if (cd "$AES_ROOT" && bash -c "$done_cmd") >"$log" 2>&1; then
  rm -f "$AES_ROOT/$nd"
  state="$(state_now)"
  echo "$state" >"$dir/passed"
  echo 0 >"$dir/retries"
  printf 'passed on %s for %s: %s\n' "$(date -u '+%Y-%m-%d %H:%M UTC')" "$task" "$done_cmd" >"$last" 2>/dev/null
  # Tell the agent before it reports: block this one Stop. The next Stop sees the same state and passes, and a
  # session is told at most twice, so this cannot loop.
  n=$(( $(cat "$dir/announced" 2>/dev/null || echo 0) + 1 ))
  if [ "$n" -le 2 ]; then
    echo "$n" >"$dir/announced"
    echo "AESK: the done command passed ($done_cmd). Now give your final report and say that the done command passed." >&2
    exit 2
  fi
  printf '{"systemMessage": "AESK: the done command passed for %s: %s"}\n' "$task" "$(printf '%s' "$done_cmd" | sed 's/[\\"]/\\&/g')"
  exit 0
fi
printf 'failed on %s for %s: %s\n' "$(date -u '+%Y-%m-%d %H:%M UTC')" "$task" "$done_cmd" >"$last" 2>/dev/null
block "The done command failed: $done_cmd. Fix the cause, or report the failure to the user. Last lines of its output:" "$(tail -n 30 "$log")"
