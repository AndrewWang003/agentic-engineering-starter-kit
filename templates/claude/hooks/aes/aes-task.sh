#!/usr/bin/env bash
# Check, approve, set, pause, show, or clear the active AESK task for this worktree. Run from the project root.
# A task is a folder holding TASK.md or a single Markdown file:
#   bash .claude/hooks/aes/aes-task.sh check tasks/T012-login.md     # validate the two fields; sets nothing
#   bash .claude/hooks/aes/aes-task.sh approve tasks/T012-login.md   # the user, in a terminal: approve + set
#   bash .claude/hooks/aes/aes-task.sh approve tasks/T012 tasks/T013 # the user: approve several with one yes; sets none
#   bash .claude/hooks/aes/aes-task.sh set tasks/2026-12-17-login    # set a task that approve has approved
#   bash .claude/hooks/aes/aes-task.sh pause "asked the dispatcher whether src/api.ts may change"   # write the PAUSED note
#   bash .claude/hooks/aes/aes-task.sh show
#   bash .claude/hooks/aes/aes-task.sh clear
. "$(dirname "$0")/aes-lib.sh"
g="$(aes_git_dir)" || { echo "Not a Git repository." >&2; exit 1; }
[ -n "$g" ] || { echo "Not a Git repository." >&2; exit 1; }
usage="Usage: aes-task.sh check|set tasks/<task-folder or task.md> | approve tasks/<task> [tasks/<task> ...] | pause \"<reason>\" | show | clear"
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
    a="$(aes_approval "$f")"
    s="$(aes_scope_unapproved "$t")"
    if [ -n "$s" ]; then echo "Approval: no longer valid. $s"
    elif [ -n "$a" ]; then echo "Approval: $a"
    else echo "Approval: not recorded. The user runs: bash .claude/hooks/aes/aes-task.sh approve $t"; fi
    ;;
  approve)
    need_task
    shift
    tasks=()
    for a in "$@"; do a="${a%/}"; tasks+=("${a#./}"); done
    files=()
    for task in "${tasks[@]}"; do
      problem="$(aes_task_problem "$task")"
      [ -z "$problem" ] || { printf 'Not approved. %s: %s\n' "$task" "$problem" >&2; exit 1; }
      f="$(aes_task_file "$task")"
      u="$(undecided "$f")"
      [ -z "$u" ] || { printf 'Not approved. Decide these lines in %s first:\n%s\n' "$f" "$u" >&2; exit 1; }
      files+=("$f")
    done
    if [ ! -t 0 ]; then
      echo "Not approved. Approval is the user's step: run this command yourself in a terminal. Agents must not run it." >&2
      exit 1
    fi
    for i in "${!tasks[@]}"; do
      echo "Task: ${files[$i]}"
      echo "Allowed files:"; aes_allowed "${tasks[$i]}" | sed 's/^/  - /'
      echo "Done command: $(aes_done_cmd "${tasks[$i]}")"
    done
    if [ "${#tasks[@]}" -eq 1 ]; then
      printf 'Approve this contract and its execution scope? Type yes: '
    else
      printf 'Approve these %d contracts and their execution scopes? Type yes: ' "${#tasks[@]}"
    fi
    read -r answer
    [ "$answer" = "yes" ] || { echo "Not approved."; exit 1; }
    who="$(git -C "$AES_ROOT" config user.name 2>/dev/null)"; [ -n "$who" ] || who="${USER:-unknown}"
    when="$(date -u '+%Y-%m-%d %H:%M UTC')"
    # The approval goes on its own "- Approved:" line, so the agent can later move Execution to In progress or
    # Paused without losing it. With no Approved line yet, it goes right after the Execution line.
    # The Approved line also records the scope fingerprint, so a later change to Allowed files or the done command
    # needs a new approval.
    for i in "${!files[@]}"; do
      f="${files[$i]}"
      tmp="$AES_ROOT/$f.aes-approve.$$"
      has=0; grep -q '^- Approved:' "$AES_ROOT/$f" && has=1
      awk -v by="by $who on $when, scope $(aes_scope_fingerprint "${tasks[$i]}") (aes-task.sh approve)" -v has="$has" '
        /^- Contract:/ { print "- Contract: Accepted"; next }
        /^- Execution:/ { print "- Execution: Authorized"; ex = 1; if (!has && !put) { print "- Approved: " by; put = 1 }; next }
        /^- Approved:/ { if (!put) { print "- Approved: " by; put = 1 }; next }
        /^- Next gate before implementation or continuation:/ { print "- Next gate before implementation or continuation: None; execution approved"; next }
        /^Contract: .*; Execution: .*; Acceptance: / { print "Contract: Accepted; Execution: Authorized; " substr($0, index($0, "Acceptance: ")); next }
        { print }
        END { if (!put) printf "\n## Approval\n\n%s- Approved: %s\n", (ex ? "" : "- Contract: Accepted\n- Execution: Authorized\n"), by }
      ' "$AES_ROOT/$f" >"$tmp" && mv "$tmp" "$AES_ROOT/$f" || { rm -f "$tmp"; echo "Could not update $f." >&2; exit 1; }
    done
    if [ "${#tasks[@]}" -eq 1 ]; then
      echo "$t" >"$(aes_git_file active-task)"
      echo "Approved by $who on $when and recorded in ${files[0]}. Active task: $t. Start a new Claude Code session to work on it."
    else
      echo "Approved by $who on $when and recorded in ${#files[@]} task files. No active task was set."
      echo "Commit these task files before creating worktrees from this branch; each worker then runs: bash .claude/hooks/aes/aes-task.sh set <its task>"
    fi
    ;;
  set)
    need_task
    problem="$(aes_task_problem "$t")"
    [ -z "$problem" ] || { printf 'Not set. %s\n' "$problem" >&2; exit 1; }
    if [ -z "$(aes_approval "$(aes_task_file "$t")")" ]; then
      printf 'Not set. %s has no "- Approved: by ... (aes-task.sh approve)" line. Ask the user to run, in their own terminal: bash .claude/hooks/aes/aes-task.sh approve %s\nIn a worktree, the approval must already be in the task file on this branch. Never write the Approved line yourself.\n' "$(aes_task_file "$t")" "$t" >&2
      exit 1
    fi
    s="$(aes_scope_unapproved "$t")"
    [ -z "$s" ] || { printf 'Not set. %s\n' "$s" >&2; exit 1; }
    echo "$t" >"$(aes_git_file active-task)"
    echo "Active task: $t. Edits are now limited to its Allowed files."
    ;;
  pause)
    # Writes the active task's PAUSED note, so the Stop hook lets the agent stop to wait for an answer and
    # session start, review, and CI all see that the task is paused. Remove the note once the question is answered.
    shift; reason="$(printf '%s' "$*" | tr '\n\t\r' '   ')"
    cur="$(aes_active_task)"
    [ -n "$cur" ] || { echo "Not paused. There is no active task in this worktree." >&2; exit 1; }
    [ -n "$(printf '%s' "$reason" | tr -d '[:space:]')" ] || {
      echo "Not paused. Give the question, for example: aes-task.sh pause \"asked the dispatcher whether src/api.ts may change\"" >&2; exit 1; }
    pf="$(aes_pause_file "$cur")"
    printf '# Paused\n\n%s\n' "$reason" >"$AES_ROOT/$pf" || { echo "Not paused. Cannot write $pf." >&2; exit 1; }
    echo "Paused $cur: wrote $pf. Set Execution: Paused in the task, then stop and wait. Once the question is answered, remove the note (rm $pf) and continue; the done command runs again at the next stop. Changes outside the Allowed files still block."
    ;;
  show)
    cur="$(aes_active_task)"; echo "${cur:-No active task.}"
    last="$(aes_git_file last-done)"
    [ -f "$last" ] && echo "Last done command: $(cat "$last")"
    ;;
  clear) rm -f "$(aes_git_file active-task)" "$(aes_git_file last-done)"; echo "No active task." ;;
  *) echo "$usage" >&2; exit 1 ;;
esac
