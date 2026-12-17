#!/usr/bin/env bash
# Check, approve, set, show, or clear the active AES task for this worktree. Run from the project root.
# A task is a folder holding TASK.md or a single Markdown file:
#   bash .claude/hooks/aes/aes-task.sh check tasks/T012-login.md     # validate the two fields; sets nothing
#   bash .claude/hooks/aes/aes-task.sh approve tasks/T012-login.md   # the user, in a terminal: approve + set
#   bash .claude/hooks/aes/aes-task.sh set tasks/2026-12-17-login    # set an already approved task
#   bash .claude/hooks/aes/aes-task.sh show
#   bash .claude/hooks/aes/aes-task.sh clear
. "$(dirname "$0")/aes-lib.sh"
g="$(aes_git_dir)" || { echo "Not a Git repository." >&2; exit 1; }
[ -n "$g" ] || { echo "Not a Git repository." >&2; exit 1; }
usage="Usage: aes-task.sh check|approve|set tasks/<task-folder or task.md> | show | clear"
t="${2%/}"; t="${t#./}"

need_task() { [ -n "$t" ] || { echo "$usage" >&2; exit 1; }; }

# Decision lines still showing the template's choices ("User | Agent"), as "line N: text".
undecided() {
  awk '/^- (Acceptance authority|Checkpoint commits):/ && /\|/ { printf "line %d: %s\n", NR, $0 }' "$AES_ROOT/$1"
}

case "$1" in
  check)
    need_task
    problem="$(aes_task_problem "$t")"
    [ -z "$problem" ] || { printf 'Not ready. %s\n' "$problem" >&2; exit 1; }
    f="$(aes_task_file "$t")"
    echo "OK: $f can be enforced."
    echo "Allowed files:"; aes_allowed "$t" | sed 's/^/  - /'
    echo "Done command: $(aes_done_cmd "$t")"
    miss="$(aes_near_misses "$t")"
    [ -z "$miss" ] || printf 'Ignored lines that look similar (not read by the hooks):\n%s\n' "$miss"
    u="$(undecided "$f")"
    [ -z "$u" ] || printf 'Still to decide before approval:\n%s\n' "$u"
    ;;
  approve)
    need_task
    problem="$(aes_task_problem "$t")"
    [ -z "$problem" ] || { printf 'Not approved. %s\n' "$problem" >&2; exit 1; }
    f="$(aes_task_file "$t")"
    u="$(undecided "$f")"
    [ -z "$u" ] || { printf 'Not approved. Decide these lines in %s first:\n%s\n' "$f" "$u" >&2; exit 1; }
    if [ ! -t 0 ]; then
      echo "Not approved. Approval is the user's step: run this command yourself in a terminal. Agents must not run it." >&2
      exit 1
    fi
    echo "Task: $f"
    echo "Allowed files:"; aes_allowed "$t" | sed 's/^/  - /'
    echo "Done command: $(aes_done_cmd "$t")"
    printf 'Approve this contract and its execution scope? Type yes: '
    read -r answer
    [ "$answer" = "yes" ] || { echo "Not approved."; exit 1; }
    who="$(git -C "$AES_ROOT" config user.name 2>/dev/null)"; [ -n "$who" ] || who="${USER:-unknown}"
    when="$(date -u '+%Y-%m-%d %H:%M UTC')"
    tmp="$AES_ROOT/$f.aes-approve.$$"
    awk -v by="Authorized by $who on $when (aes-task.sh approve)" '
      /^- Contract:/ { print "- Contract: Approved"; next }
      /^- Execution:/ { print "- Execution: " by; seen = 1; next }
      /^- Next gate before implementation or continuation:/ { print "- Next gate before implementation or continuation: None; execution approved"; next }
      /^Contract: .*; Execution: .*; Acceptance: / { print "Contract: Approved; Execution: Authorized; " substr($0, index($0, "Acceptance: ")); next }
      { print }
      END { if (!seen) printf "\n## Approval\n\n- Contract: Approved\n- Execution: %s\n", by }
    ' "$AES_ROOT/$f" >"$tmp" && mv "$tmp" "$AES_ROOT/$f" || { rm -f "$tmp"; echo "Could not update $f." >&2; exit 1; }
    echo "$t" >"$g/aes-active-task"
    echo "Approved by $who on $when and recorded in $f. Active task: $t. Start a new Claude Code session to work on it."
    ;;
  set)
    need_task
    problem="$(aes_task_problem "$t")"
    [ -z "$problem" ] || { printf 'Not set. %s\n' "$problem" >&2; exit 1; }
    echo "$t" >"$g/aes-active-task"
    echo "Active task: $t. Edits are now limited to its Allowed files."
    ;;
  show)
    cur="$(aes_active_task)"; echo "${cur:-No active task.}"
    [ -f "$g/aes-last-done" ] && echo "Last done command: $(cat "$g/aes-last-done")"
    ;;
  clear) rm -f "$g/aes-active-task" "$g/aes-last-done"; echo "No active task." ;;
  *) echo "$usage" >&2; exit 1 ;;
esac
