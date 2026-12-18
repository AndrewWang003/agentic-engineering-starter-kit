#!/usr/bin/env bash
# From the project directory: bash .github/scripts/aesk-task-check.sh tasks/<id> <trusted-base>
# Bash 3.2. The caller supplies a trusted base containing the approved contract.
set -eu
fail() { printf '%s\n' "$*" >&2; exit 1; }
[ "$#" -eq 2 ] || fail "Usage: aesk-task-check.sh tasks/<id or file.md> <trusted-base>"
task="${1#./}"; task="${task%/}"
[[ "$task" =~ ^tasks/[a-zA-Z0-9_-][a-zA-Z0-9._-]*$ ]] || fail "Invalid task path"
case "$task" in
  *.md) file="$task"; review="${task%.md}-review.md" ;;
  *) file="$task/TASK.md"; review="$task/REVIEW.md" ;;
esac
case "$2" in -*) fail "Invalid base" ;; esac
base=$(git rev-parse --verify "$2^{commit}") || fail "Invalid base"
prefix=$(git rev-parse --show-prefix)
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
git show "$base:$prefix$file" > "$tmp/base" || fail "Approve and land $file on the trusted base first."

# Only live execution progress may differ. Keep evidence and review outside the contract.
normalize() {
  awk '
    /^- Contract:/ { c++; if ($0 != "- Contract: Accepted") bad=1 }
    /^- Acceptance:/ { n++; if ($0 != "- Acceptance: Not submitted") bad=1 }
    /^- Execution:/ {
      e++; if ($0 !~ /^- Execution: (Authorized|In progress)$/) bad=1
      $0="- Execution: active"
    }
    /^- Approved:/ { a++; if ($0 !~ /^- Approved: by [^<>]+ on [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]([ (].*)?$/) bad=1 }
    /^- Allowed files/ { s++ }
    /^- Done command/ { d++ }
    { print }
    END { if (bad || c!=1 || n!=1 || e!=1 || a!=1 || s!=1 || d!=1) exit 1 }
  ' "$1" || fail "Require an approved active contract with Acceptance: Not submitted, one scope and one command ($file)."
}
normalize "$tmp/base" > "$tmp/approved"
awk '
  /^- Allowed files( [(][^)]*[)])?:[[:space:]]*$/ { list=1; next }
  list && /^  - / {
    sub(/^  - /,""); sub(/[[:space:]]+$/,"")
    if (/^`.*`$/) { sub(/^`/,""); sub(/`$/,"") }
    if ($0 == "" || /^Status:/) exit 1
    print; next
  }
  list { exit }
' "$tmp/base" > "$tmp/allowed" || fail "Invalid Allowed files"
[ -s "$tmp/allowed" ] || fail "Missing Allowed files"
done_cmd=$(awk '/^- Done command( [(][^)]*[)])?: `[^`]+`[[:space:]]*$/ {
  sub(/^[^`]*`/,""); sub(/`[[:space:]]*$/,""); if (!/^Status:/) print
}' "$tmp/base")
[ -n "$done_cmd" ] || fail "Missing done command"

# Only '*' is a wildcard. Quote each literal chunk so Bash cannot interpret
# route names like [id], question marks or extended glob expressions.
matches_segment() {
  local value="$1" pattern="$2" chunk
  if [[ "$pattern" != *'*'* ]]; then
    [[ "$value" == "$pattern" ]]
    return
  fi
  chunk="${pattern%%\**}"
  [[ "$value" == "$chunk"* ]] || return 1
  value="${value#"$chunk"}"
  pattern="${pattern#*\*}"
  while [[ "$pattern" == *'*'* ]]; do
    chunk="${pattern%%\**}"
    [[ "$value" == *"$chunk"* ]] || return 1
    value="${value#*"$chunk"}"
    pattern="${pattern#*\*}"
  done
  [[ "$value" == *"$pattern" ]]
}

# Match a glob segment at a time. A trailing slash grants the entire subtree.
matches() {
  local path="$1" pattern="$2" part
  while [[ "$pattern" == */* ]]; do
    part="${pattern%%/*}"
    [[ "$path" == */* ]] && matches_segment "${path%%/*}" "$part" || return 1
    pattern="${pattern#*/}"; path="${path#*/}"
    [ -n "$pattern" ] || return 0
  done
  [[ "$path" != */* ]] && matches_segment "$path" "$pattern"
}
allowed_path() {
  local rel="$1" p
  case "$rel" in
    "$file"|"$review") return 0 ;;
    DEVELOPMENT.md|VER) grep -Fxq "$rel" "$tmp/allowed"; return $? ;;
  esac
  if [[ "$task" != *.md && "$rel" == "$task/"* ]]; then return 0; fi
  while IFS= read -r p; do
    matches "$rel" "$p" && return 0
  done < "$tmp/allowed"
  return 1
}

check_terms() {
  normalize "$1" > "$tmp/current"
  cmp -s "$tmp/approved" "$tmp/current" || fail "Contract differs from approved base. Request reapproval."
}

check_delivery() {
  local approved blob
  [ -f "$file" ] && [ ! -L "$file" ] && [ ! -L "$task" ] && [ ! -L tasks ] || fail "Missing or linked contract: $file"
  # Resolve all three blobs together. Only changed terms need normalization.
  git rev-parse "$base:$prefix$file" "HEAD:$prefix$file" ":$prefix$file" > "$tmp/blobs" || fail "Missing contract in HEAD or index"
  {
    read -r approved
    while read -r blob; do
      [ "$blob" != "$approved" ] || continue
      git cat-file blob "$blob" > "$tmp/version"
      check_terms "$tmp/version"
    done
  } < "$tmp/blobs"
  cmp -s "$tmp/base" "$file" || check_terms "$file"

  # Include both ends of moves and staged, working-tree and untracked paths.
  git diff --no-renames --name-only -z --relative "$base"...HEAD -- > "$tmp/paths"
  git diff --no-renames --name-only -z --relative --cached HEAD -- >> "$tmp/paths"
  git diff --no-renames --name-only -z --relative -- >> "$tmp/paths"
  git ls-files -z --others --exclude-standard -- . >> "$tmp/paths"
  while IFS= read -r -d '' path; do
    allowed_path "$path" || fail "Outside the Allowed files of $file: $path"
  done < "$tmp/paths"
}

check_delivery
printf 'Scope and approval checked against %s. Running done command: %s\n' "$base" "$done_cmd"
bash -c "$done_cmd" || fail "Done command failed."
check_delivery
echo "Task check passed."
