#!/usr/bin/env bash
# Shared helpers for the AES enforcement hooks.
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

# Active task, relative to the project root. Stored per worktree, never committed. A task is either a folder
# holding TASK.md (tasks/2026-12-17-login) or a single Markdown file (tasks/T012-login.md).
aes_active_task() {
  local g
  g="$(aes_git_dir)" || return 0
  [ -f "$g/aes-active-task" ] && head -n 1 "$g/aes-active-task" | tr -d '\r'
}

# The file holding the task contract, or nothing if it does not exist.
aes_task_file() {
  case "$1" in
    *.md) [ -f "$AES_ROOT/$1" ] && printf '%s\n' "$1" ;;
    *) [ -f "$AES_ROOT/$1/TASK.md" ] && printf '%s\n' "$1/TASK.md" ;;
  esac
  return 0
}

# Where the Stop hook records that a task is not done.
aes_not_done_file() {
  case "$1" in *.md) printf '%s\n' "${1%.md}.NOT-DONE.md" ;; *) printf '%s\n' "$1/NOT-DONE.md" ;; esac
}

# Allowed files of a task: the indented list under "- Allowed files", one path or glob per line.
aes_allowed() {
  local f; f="$(aes_task_file "$1")"; [ -n "$f" ] || return 0
  awk '
    /^- Allowed files/ { inlist = 1; next }
    inlist && /^[[:space:]]+- / {
      sub(/^[[:space:]]+- /, ""); gsub(/`/, ""); sub(/[[:space:]]+$/, "")
      if ($0 != "" && $0 !~ /^Status:/) print
      next
    }
    inlist { exit }
  ' "$AES_ROOT/$f"
}

# Done command of a task: the text after "): " on the "- Done command" line.
aes_done_cmd() {
  local f; f="$(aes_task_file "$1")"; [ -n "$f" ] || return 0
  awk '
    /^- Done command/ {
      i = index($0, "): "); if (i == 0) exit
      v = substr($0, i + 3); sub(/^`/, "", v); sub(/`[[:space:]]*$/, "", v)
      if (v !~ /^Status:/) print v
      exit
    }
  ' "$AES_ROOT/$f"
}

# What a task still needs before the hooks can enforce it, or nothing. Hooks fail closed while this prints.
aes_task_problem() {
  local f; f="$(aes_task_file "$1")"
  if [ -z "$f" ]; then
    f="$1/TASK.md"
    case "$1" in *.md) f="$1" ;; esac
    printf 'The task contract %s does not exist.' "$f"
    return 0
  fi
  [ -n "$(aes_allowed "$1")" ] || { printf '%s has no Allowed files. %s' "$f" "$AES_CONTRACT_HELP"; return 0; }
  [ -n "$(aes_done_cmd "$1")" ] || printf '%s has no done command. %s' "$f" "$AES_CONTRACT_HELP"
  return 0
}

# shellcheck disable=SC2034
AES_CONTRACT_HELP='Ask the user to add these two items to the task file, then start a new session:
- Allowed files (one path or glob per line below; changing any other file is a scope expansion):
  - `path/or/glob`
- Done command (one command whose passing output proves the task is done): `the command`'

# The task's own files and DEVELOPMENT.md (the project status file) are always allowed.
aes_always_allowed() {
  case "$2" in
    *.md) case "$1" in "$2" | "${2%.md}.NOT-DONE.md" | DEVELOPMENT.md) return 0 ;; esac ;;
    *) case "$1" in "$2"/* | DEVELOPMENT.md) return 0 ;; esac ;;
  esac
  return 1
}

# aes_path_allowed <relative path> <task> <patterns, one per line>. A pattern's * also matches /.
aes_path_allowed() {
  local rel="$1" task="$2" p
  aes_always_allowed "$rel" "$task" && return 0
  while IFS= read -r p; do
    [ -z "$p" ] && continue
    p="${p%/}"
    # shellcheck disable=SC2254
    case "$rel" in $p | $p/*) return 0 ;; esac
  done <<EOF_PATTERNS
$3
EOF_PATTERNS
  return 1
}

# Per-session state lives outside the repository.
aes_state_dir() {
  local sid key
  sid="$(aes_json .session_id)"; [ -n "$sid" ] || sid="nosession"
  key="$(printf '%s' "$AES_ROOT" | cksum | cut -d ' ' -f 1)"
  printf '%s/aes-hooks-%s/%s-%s' "${TMPDIR:-/tmp}" "$(id -u)" "$key" "$sid"
}

# Files changed in the worktree (tracked and untracked), one relative path per line.
aes_changed_files() {
  git -C "$AES_ROOT" status --porcelain --untracked-files=all 2>/dev/null |
    sed -e 's/^...//' -e 's/^.* -> //' -e 's/^"\(.*\)"$/\1/'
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

# shellcheck disable=SC2034 # used by the hook scripts that source this file
AES_SCOPE_CHANGED_MSG="The active task or its Allowed files or done command changed after this session loaded them. Stop and ask the user to approve the change; the new scope takes effect in a new Claude Code session."
