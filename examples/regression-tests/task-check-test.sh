#!/usr/bin/env bash
# Regression test for templates/github/scripts/aesk-task-check.sh. Builds throwaway Git repositories in a temp folder.
# Usage: bash examples/regression-tests/task-check-test.sh   (VERBOSE=1 also prints passing output)
set -u
kit="$(cd "$(dirname "$0")/../.." && pwd)"
check="$kit/templates/github/scripts/aesk-task-check.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0

# new_repo <name> <approved line> <done command>: a repository on main with one task, then a branch "work".
new_repo() {
  local r="$tmp/$1"
  mkdir -p "$r/tasks/t1" "$r/src" "$r/other" && cd "$r" || exit 1
  git init -q -b main && git config user.email t@example.com && git config user.name t
  echo base > src/a.txt; echo base > other/b.txt
  cat > tasks/t1/TASK.md <<EOF
# Task

$2

- Allowed files (one path or glob per line below):
  - \`src/\`
- Done command (one command): \`$3\`
EOF
  git add -A && git commit -qm base && git checkout -qb work
}

# expect <0|1> <label> [task]: run the check from the current repository against main.
expect() {
  local out code
  out="$(bash "$check" "${3:-tasks/t1}" main 2>&1)"; code=$?
  [ "$code" -ne 0 ] && code=1
  if [ "$code" = "$1" ]; then pass=$((pass + 1)); echo "ok   $2"; [ -n "${VERBOSE:-}" ] && printf "%s\n" "$out" | sed "s/^/     /"
  else fail=$((fail + 1)); echo "FAIL $2 (exit $code)"; printf '%s\n' "$out" | sed 's/^/     /'; fi
}

new_repo inscope "- Approved: by the user in chat on 2026-12-18" "test -f src/a.txt"
echo change > src/a.txt; git commit -qam change
echo note > tasks/t1/REVIEW.md; echo status > DEVELOPMENT.md
expect 0 "in-scope change, task files, and DEVELOPMENT.md pass"

new_repo outside "- Approved: by the user in chat on 2026-12-18" "true"
echo change > other/b.txt; git commit -qam change
expect 1 "a committed change outside Allowed files fails"

new_repo untracked "- Approved: by the user in chat on 2026-12-18" "true"
echo new > other/new.txt
expect 1 "an untracked file outside Allowed files fails"

new_repo donefails "- Approved: by the user in chat on 2026-12-18" "false"
expect 1 "a failing done command fails"

new_repo unapproved "- Approved: Not yet" "true"
expect 1 "a task without an Approved by line fails"

new_repo missing "- Approved: by the user in chat on 2026-12-18" "true"
expect 1 "a missing task contract fails" tasks/nope

new_repo noscope "- Approved: by the user in chat on 2026-12-18" "true"
sed -i.bak '/Allowed files/,/src/d' tasks/t1/TASK.md && rm tasks/t1/TASK.md.bak && git commit -qam "drop scope"
expect 1 "a contract without Allowed files fails"

new_repo single "" "true"
printf -- '- Approved: by the user in chat on 2026-12-18\n- Allowed files:\n  - `src/*.txt`\n- Done command: `true`\n' > tasks/T9-x.md
git add -A && git commit -qm single && echo change > src/a.txt && echo r > tasks/T9-review.md
expect 0 "a single-file task with a glob and its review file passes" tasks/T9-x.md

echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
