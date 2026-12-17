#!/usr/bin/env bash
# Shared helpers for the AESK enforcement hooks.
# Keep this file Bash 3.2 compatible (the macOS default): no associative arrays, mapfile, or ${var,,}.

AES_ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
AES_INPUT=""

aes_read_input() { AES_INPUT="$(cat)"; }

# aes_json .a.b -> value of that JSON field from the hook input, or empty.
aes_json() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$AES_INPUT" | jq -r "$1 // empty" 2>/dev/null
    return
  fi
  if command -v python3 >/dev/null 2>&1; then
    printf '%s' "$AES_INPUT" | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(0)
for k in sys.argv[1].strip(".").split("."):
    d = d.get(k) if isinstance(d, dict) else None
if d is None or d is False:
    sys.exit(0)
print("true" if d is True else d)' "$1" 2>/dev/null
    return
  fi
  local key="${1##*.}"
  printf '%s' "$AES_INPUT" | tr -d '\n' | sed -n "s/.*\"$key\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" | head -n 1
}

aes_off() { [ "${AES_HOOKS:-on}" = "off" ]; }

aes_git_dir() { git -C "$AES_ROOT" rev-parse --absolute-git-dir 2>/dev/null; }

# The project's folder inside its repository: empty at the repository root, otherwise like "app/".
aes_prefix() { git -C "$AES_ROOT" rev-parse --show-prefix 2>/dev/null; }

# A per-worktree AESK state file in the Git folder (aes_git_file active-task). A project in a subfolder gets its own
# name, so several AESK projects in one repository keep separate active tasks.
aes_git_file() {
  local g p
  g="$(aes_git_dir)"; [ -n "$g" ] || return 1
  p="$(aes_prefix)"
  if [ -z "$p" ]; then printf '%s/aes-%s\n' "$g" "$1"
  else printf '%s/aes-%s-%s\n' "$g" "$1" "$(printf '%s' "$p" | cksum | cut -d ' ' -f 1)"; fi
}

# Active task, relative to the project root. Stored per worktree, never committed. A task is either a folder
# holding TASK.md (tasks/2026-12-17-login) or a single Markdown file (tasks/T012-login.md).
aes_active_task() {
  local f
  f="$(aes_git_file active-task)" || return 0
  [ -f "$f" ] && head -n 1 "$f" | tr -d '\r'
}

# The file holding the task contract, or nothing if it does not exist.
# Review reports, NOT-DONE records, and PAUSED notes sit beside tasks but are never task contracts.
aes_not_a_task() {
  case "$1" in *-review.md | *REVIEW.md | *NOT-DONE.md | *PAUSED.md) return 0 ;; esac
  return 1
}

aes_task_file() {
  case "$1" in
    *.md) aes_not_a_task "$1" || { [ -f "$AES_ROOT/$1" ] && printf '%s\n' "$1"; } ;;
    *) [ -f "$AES_ROOT/$1/TASK.md" ] && printf '%s\n' "$1/TASK.md" ;;
  esac
  return 0
}

# Where the Stop hook records that a task is not done.
aes_not_done_file() {
  case "$1" in *.md) printf '%s\n' "${1%.md}.NOT-DONE.md" ;; *) printf '%s\n' "$1/NOT-DONE.md" ;; esac
}

# Where the agent writes its question when it must stop and ask the user mid-task. While it exists the Stop hook
# lets the agent stop without running the done command; the agent removes it once the user has answered.
aes_pause_file() {
  case "$1" in *.md) printf '%s\n' "${1%.md}.PAUSED.md" ;; *) printf '%s\n' "$1/PAUSED.md" ;; esac
}

# The first line of the PAUSED note that is not blank or a heading, shortened for a one-line message.
aes_pause_reason() {
  awk 'NF && !/^#/ { print substr($0, 1, 200); exit }' "$AES_ROOT/$(aes_pause_file "$1")" 2>/dev/null | tr -d '\000-\037'
}

# The approval that only aes-task.sh approve writes ("by <who> on <when>, scope <fingerprint> (aes-task.sh approve)"),
# or nothing. Tasks approved before the separate Approved line existed carry it on their Execution line; both count.
aes_approval() {
  sed -n -E -e 's/^- Approved: (by .* \(aes-task\.sh approve\))$/\1/p' \
    -e 's/^- Execution: Authorized (by .* \(aes-task\.sh approve\))$/\1/p' "$AES_ROOT/$1" 2>/dev/null | head -n 1
}

# Fingerprint of a task's scope: its Allowed files and done command, exactly as the hooks read them.
aes_scope_fingerprint() {
  printf 'done=%s\n%s\n' "$(aes_done_cmd "$1")" "$(aes_allowed "$1")" | git hash-object --stdin 2>/dev/null | cut -c 1-12
}

# The scope fingerprint approve recorded, or nothing (approvals made before fingerprints have none).
aes_approved_fingerprint() {
  sed -n -E 's/^- Approved: by .*, scope ([0-9a-f]+) \(aes-task\.sh approve\)$/\1/p' "$AES_ROOT/$1" 2>/dev/null | head -n 1
}

# Why the task's current scope is not the scope the user approved, or nothing. Hooks fail closed while this prints.
aes_scope_unapproved() {
  local f want
  f="$(aes_task_file "$1")"; [ -n "$f" ] || return 0
  want="$(aes_approved_fingerprint "$f")"; [ -n "$want" ] || return 0
  [ "$want" = "$(aes_scope_fingerprint "$1")" ] && return 0
  printf 'The Allowed files or done command of %s changed after the user approved them. Change them back, or ask the user to approve the new scope by running, in their own terminal: bash .claude/hooks/aes/aes-task.sh approve %s' "$f" "$1"
}

# The two contract lines the hooks read, exactly (see AES_CONTRACT_HELP). Other lines that merely start the
# same way, such as prose in Acceptance Criteria, are ignored.
AES_ALLOWED_RE='^- Allowed files( [(][^)]*[)])?:[[:space:]]*$'
AES_DONE_RE='^- Done command( [(][^)]*[)])?: `[^`]+`[[:space:]]*$'

# Allowed files of a task: the indented list under the Allowed files line, one path or glob per line.
aes_allowed() {
  local f; f="$(aes_task_file "$1")"; [ -n "$f" ] || return 0
  awk -v re="$AES_ALLOWED_RE" '
    !inlist && $0 ~ re { inlist = 1; next }
    inlist && /^[[:space:]]+- / {
      sub(/^[[:space:]]+- /, ""); gsub(/`/, ""); sub(/[[:space:]]+$/, "")
      if ($0 != "" && $0 !~ /^Status:/) print
      next
    }
    inlist { exit }
  ' "$AES_ROOT/$f"
}

# Done command of a task: the command in backticks on the first correctly formatted Done command line.
aes_done_cmd() {
  local f; f="$(aes_task_file "$1")"; [ -n "$f" ] || return 0
  awk -v re="$AES_DONE_RE" '
    $0 ~ re {
      v = substr($0, index($0, ": `") + 3); sub(/`[[:space:]]*$/, "", v)
      if (v !~ /^Status:/) { print v; exit }
    }
  ' "$AES_ROOT/$f"
}

# Lines that look like an Allowed files or Done command line but are not in the exact format, as "line N: text".
aes_near_misses() {
  local f; f="$(aes_task_file "$1")"; [ -n "$f" ] || return 0
  awk -v a="$AES_ALLOWED_RE" -v d="$AES_DONE_RE" '
    /^[[:space:]]*[-*]?[[:space:]]*(Allowed files|Done command)/ && $0 !~ a && $0 !~ d {
      printf "line %d: %s\n", NR, substr($0, 1, 100)
    }
  ' "$AES_ROOT/$f"
}

# What a task still needs before the hooks can enforce it, or nothing. Hooks fail closed while this prints.
aes_task_problem() {
  local f miss what=""
  f="$(aes_task_file "$1")"
  if [ -z "$f" ]; then
    aes_not_a_task "$1" && { printf '%s is a review report, NOT-DONE record, or PAUSED note, not a task contract.' "$1"; return 0; }
    f="$1/TASK.md"
    case "$1" in *.md) f="$1" ;; esac
    printf 'The task contract %s does not exist.' "$f"
    return 0
  fi
  [ -n "$(aes_allowed "$1")" ] || what="Allowed files line with at least one path"
  if [ -z "$(aes_done_cmd "$1")" ]; then
    [ -n "$what" ] && what="$what, and no correctly formatted "
    what="${what}Done command line"
  fi
  [ -n "$what" ] || return 0
  printf 'No correctly formatted line was found: %s has no correctly formatted %s.' "$f" "$what"
  miss="$(aes_near_misses "$1")"
  [ -n "$miss" ] && printf '\nThese lines are close but not in the format the hooks read:\n%s' "$miss"
  printf '\n%s' "$AES_CONTRACT_HELP"
  return 0
}

# shellcheck disable=SC2034
AES_CONTRACT_HELP='The hooks read exactly these two items (any section; first match wins):
- Allowed files (one path or glob per line below; changing any other file is a scope expansion):
  - `path/or/glob`
- Done command (one command whose passing output proves the task is done): `the command`
Check a task with: bash .claude/hooks/aes/aes-task.sh check <task>'

# The task's own files (contract, NOT-DONE record, PAUSED note, review report) and DEVELOPMENT.md are always allowed.
# A single-file task tasks/T901-fix-x.md may write its review report as tasks/T901-fix-x-review.md or, by task id
# (the file name up to its first "-"), as tasks/T901-review.md.
aes_always_allowed() {
  local stem dir id
  case "$2" in
    *.md)
      stem="${2%.md}"; dir=""; case "$stem" in */*) dir="${stem%/*}/" ;; esac
      id="${stem##*/}"; id="$dir${id%%-*}"
      case "$1" in "$2" | "$stem.NOT-DONE.md" | "$stem.PAUSED.md" | "$stem-review.md" | "$id-review.md" | DEVELOPMENT.md) return 0 ;; esac ;;
    *) case "$1" in "$2"/* | DEVELOPMENT.md) return 0 ;; esac ;;
  esac
  return 1
}

# aes_match <relative path> <patterns, one per line>. A pattern's * also matches /; a folder covers its files.
aes_match() {
  local rel="$1" p
  while IFS= read -r p; do
    [ -z "$p" ] && continue
    p="${p%/}"
    # shellcheck disable=SC2254
    case "$rel" in $p | $p/*) return 0 ;; esac
  done <<EOF_PATTERNS
$2
EOF_PATTERNS
  return 1
}

# aes_path_allowed <relative path> <task> <patterns, one per line>.
aes_path_allowed() {
  aes_always_allowed "$1" "$2" && return 0
  aes_match "$1" "$3"
}

# Files that may change while no task is active, besides tasks/ and DEVELOPMENT.md: project documents that the
# spec, interview, merge, and upgrade steps write. A project replaces this list with its own
# .claude/aes-no-task-files.txt (one path or glob per line; # starts a comment). Source code always needs a task.
AES_NO_TASK_FILES_DEFAULT='PROJECT.md
ARCHITECTURE.md
CONTEXT.md
AGENTIC_ENGINEERING.md
VER
docs/adr/'

aes_no_task_files() {
  if [ -f "$AES_ROOT/.claude/aes-no-task-files.txt" ]; then
    sed -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$AES_ROOT/.claude/aes-no-task-files.txt"
  else
    printf '%s\n' "$AES_NO_TASK_FILES_DEFAULT"
  fi
}

aes_no_task_allowed() {
  case "$1" in tasks/* | DEVELOPMENT.md) return 0 ;; esac
  aes_match "$1" "$(aes_no_task_files)"
}

# Per-session state lives outside the repository.
aes_state_dir() {
  local sid key
  sid="$(aes_json .session_id)"; [ -n "$sid" ] || sid="nosession"
  key="$(printf '%s' "$AES_ROOT" | cksum | cut -d ' ' -f 1)"
  printf '%s/aes-hooks-%s/%s-%s' "${TMPDIR:-/tmp}" "$(id -u)" "$key" "$sid"
}

# Files changed in the project (tracked and untracked), one project-relative path per line. Git reports paths
# from the repository root, so a project in a subfolder drops its prefix and ignores changes outside it.
aes_changed_files() {
  local p f
  p="$(aes_prefix)"
  git -C "$AES_ROOT" status --porcelain --untracked-files=all -- . 2>/dev/null |
    sed -e 's/^...//' -e 's/^.* -> //' -e 's/^"\(.*\)"$/\1/' |
    while IFS= read -r f; do
      case "$f" in "$p"*) printf '%s\n' "${f#"$p"}" ;; esac
    done
}

# Changed files with a content hash ("path<TAB>hash"), so a file edited again after the session started
# counts as a new change even if it was already dirty then.
aes_changed_snapshot() {
  local f h
  aes_changed_files | while IFS= read -r f; do
    [ -n "$f" ] || continue
    if [ -e "$AES_ROOT/$f" ]; then
      h="$(git -C "$AES_ROOT" hash-object -- "$f" 2>/dev/null)" || h=unknown
    else
      h=deleted
    fi
    printf '%s\t%s\n' "$f" "$h"
  done
}

aes_scope_text() { printf 'task=%s\ndone=%s\n%s\n' "$1" "$(aes_done_cmd "$1")" "$(aes_allowed "$1")"; }

# Freeze the active task's scope for this session on first use. Returns 1 if it changed since.
aes_check_frozen_scope() {
  local dir="$1" task="$2" now
  mkdir -p "$dir" 2>/dev/null || return 0
  [ -f "$dir/baseline" ] || aes_changed_snapshot >"$dir/baseline"
  now="$(aes_scope_text "$task")"
  if [ ! -f "$dir/scope" ]; then
    printf '%s\n' "$now" >"$dir/scope"
    return 0
  fi
  [ "$(cat "$dir/scope")" = "$now" ]
}

# The Allowed files this session froze at its start (falls back to the task file if nothing was frozen).
aes_frozen_allowed() {
  if [ -f "$1/scope" ]; then tail -n +3 "$1/scope"; else aes_allowed "$2"; fi
}

# shellcheck disable=SC2034 # used by the hook scripts that source this file
AES_SCOPE_CHANGED_MSG="The active task or its Allowed files or done command changed after this session loaded them. Stop and ask the user to approve the change; the new scope takes effect in a new Claude Code session."
