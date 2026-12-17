#!/usr/bin/env bash
# AESK task check. Run it in CI on every pull request, and as a worker before reporting done.
# Usage: bash .github/scripts/aesk-task-check.sh tasks/<task-folder or task.md> <base-ref>
# Run from the project folder. Fails when the task contract has no Allowed files, no done command, or no
# "- Approved: by ..." line, when a changed file since <base-ref> is outside its Allowed files, or when the
# done command fails. The task's own files and DEVELOPMENT.md are always allowed.
# Bash 3.2 compatible (the macOS default).
set -u
task="${1:-}"; base="${2:-}"
task="${task%/}"; task="${task#./}"
[ -n "$task" ] && [ -n "$base" ] || { echo "Usage: aesk-task-check.sh tasks/<task-folder or task.md> <base-ref>" >&2; exit 2; }
case "$task" in *.md) file="$task" ;; *) file="$task/TASK.md" ;; esac
[ -f "$file" ] || { echo "The task contract $file does not exist." >&2; exit 1; }

# Allowed files: the indented list under "- Allowed files ...:". Done command: the backticked command on "- Done command ...: `...`".
allowed="$(awk '
  !inlist && /^- Allowed files( [(][^)]*[)])?:[[:space:]]*$/ { inlist = 1; next }
  inlist && /^[[:space:]]+- / { sub(/^[[:space:]]+- /, ""); gsub(/`/, ""); sub(/[[:space:]]+$/, ""); if ($0 != "" && $0 !~ /^Status:/) print; next }
  inlist { exit }' "$file")"
done_cmd="$(awk '/^- Done command( [(][^)]*[)])?: `[^`]+`[[:space:]]*$/ {
  v = substr($0, index($0, ": `") + 3); sub(/`[[:space:]]*$/, "", v); if (v !~ /^Status:/) { print v; exit } }' "$file")"

status=0
[ -n "$allowed" ] || { echo "$file has no Allowed files list (format: '- Allowed files:' then indented '  - \`path\`' lines)."; status=1; }
[ -n "$done_cmd" ] || { echo "$file has no done command (format: '- Done command: \`command\`')."; status=1; }
grep -qE '^- Approved: by ' "$file" || { echo "$file has no '- Approved: by ...' line: the user has not approved it."; status=1; }
[ "$status" = 0 ] || exit 1

allowed_path() {
  local rel="$1" p
  case "$task" in
    *.md) case "$rel" in "$task" | "${task%.md}"-review.md | "${task%%-*}"-review.md | DEVELOPMENT.md) return 0 ;; esac ;;
    *) case "$rel" in "$task"/* | DEVELOPMENT.md) return 0 ;; esac ;;
  esac
  while IFS= read -r p; do
    [ -n "$p" ] || continue; p="${p%/}"
    # shellcheck disable=SC2254
    case "$rel" in $p | $p/*) return 0 ;; esac
  done <<EOF
$allowed
EOF
  return 1
}

changed="$(git diff --name-only --relative "$base"...HEAD)" || { echo "Cannot diff against $base." >&2; exit 2; }
changed="$(printf '%s\n%s\n%s\n' "$changed" "$(git diff --name-only --relative HEAD)" "$(git ls-files --others --exclude-standard)" | sort -u)"
outside="$(printf '%s\n' "$changed" | while IFS= read -r f; do [ -z "$f" ] || allowed_path "$f" || echo "$f"; done)"
if [ -n "$outside" ]; then printf 'Outside the Allowed files of %s:\n%s\n' "$file" "$outside"; status=1
else echo "Scope: every changed file is in the Allowed files of $file."; fi

echo "Running done command: $done_cmd"
bash -c "$done_cmd" || { echo "Done command failed."; status=1; }
[ "$status" = 0 ] && echo "Task check passed."
exit "$status"
