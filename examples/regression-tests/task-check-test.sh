#!/usr/bin/env bash
# Regression test for templates/github/scripts/aesk-task-check.sh. Builds throwaway Git repositories in a temp folder.
# Usage: bash examples/regression-tests/task-check-test.sh   (VERBOSE=1 also prints passing output)
set -u
kit="$(cd "$(dirname "$0")/../.." && pwd)"
check="$kit/templates/github/scripts/aesk-task-check.sh"
tmp="$(mktemp -d)" || exit 1; trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0

# new_repo <name> <approved line> <done command> [allowed path]
new_repo() {
  local r="$tmp/$1"
  mkdir -p "$r/tasks/t1" "$r/src" "$r/other" && cd "$r" || exit 1
  git init -q -b main && git config user.email t@example.com && git config user.name t || exit 1
  git config core.hooksPath /dev/null && git config commit.gpgsign false || exit 1
  echo base > src/a.txt; echo base > other/b.txt
  cat > tasks/t1/TASK.md <<EOF
# Task
- Contract: Accepted
- Execution: Authorized
- Acceptance: Not submitted

$2

- Allowed files (one path or glob per line below):
  - \`${4-src/}\`
- Done command (one command): \`$3\`
EOF
  git add -A && git commit -qm base && git checkout -qb work || exit 1
}

# expect <0|1> <label> [task]: run the check from the current repository against main.
expect() {
  local out code
  out="$(bash "$check" "${3:-tasks/t1}" main 2>&1)"; code=$?
  [ "$code" -ne 0 ] && code=1
  if [ -f ran ]; then code=2; out="Blocked command ran: $out"; fi
  if [ "$code" = "$1" ]; then pass=$((pass + 1)); echo "ok   $2"; [ -n "${VERBOSE:-}" ] && printf "%s\n" "$out" | sed "s/^/     /"
  else fail=$((fail + 1)); echo "FAIL $2 (exit $code)"; printf '%s\n' "$out" | sed 's/^/     /'; fi
}

new_repo inscope "- Approved: by the user in chat on 2026-12-18" "test -f src/a.txt"
echo change > src/a.txt; git commit -qam change
echo note > tasks/t1/REVIEW.md
expect 0 "in-scope change and task files pass"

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
printf -- '- Contract: Accepted\n- Execution: Authorized\n- Acceptance: Not submitted\n- Approved: by the user in chat on 2026-12-18\n- Allowed files:\n  - `src/*.txt`\n- Done command: `true`\n' > tasks/T9-x.md
git add -A && git commit -qm single && git branch -f main HEAD && echo change > src/a.txt && echo r > tasks/T9-x-review.md
expect 0 "a single-file task with a glob and its review file passes" tasks/T9-x.md

echo nested > src/other.txt
mkdir src/deep && echo nested > src/deep/b.txt
expect 1 "a star stays within a segment" tasks/T9-x.md

approved="- Approved: by tester on 2026-12-18"
new_repo dated "$approved" 'true'
cp tasks/t1/TASK.md tasks/2026-12-18-login.md
cp tasks/t1/TASK.md tasks/2026-12-18-search.md
git add tasks && git commit -qm dated && git branch -f main HEAD
echo r > tasks/2026-12-18-login-review.md
expect 0 "full dated review name passes" tasks/2026-12-18-login.md
expect 1 "another task cannot write that review" tasks/2026-12-18-search.md
mv tasks/2026-12-18-login-review.md tasks/2026-review.md
expect 1 "a shared year grants no review rights" tasks/2026-12-18-login.md

new_repo legacy "$approved" 'true' 'tasks/T9-review.md'
cp tasks/t1/TASK.md tasks/T9-x.md
git add tasks && git commit -qm legacy && git branch -f main HEAD
echo r > tasks/T9-review.md
expect 0 "explicitly scoped legacy review passes" tasks/T9-x.md

new_repo route "$approved" 'true' 'app/[id]/page.tsx'
mkdir -p 'app/[id]' && echo route > 'app/[id]/page.tsx'
expect 0 "brackets in a route are literal"
new_repo wrongroute "$approved" 'touch ran' 'app/[id]/page.tsx'
mkdir -p app/i && echo wrong > app/i/page.tsx
git add app && git commit -qm wrong
expect 1 "a character class cannot widen the route"

new_repo mixed "$approved" 'true' 'src/*[id]*?.txt'
echo ok > 'src/a[id]b?.txt'
expect 0 "stars surround literal brackets and question mark"
echo wrong > src/aibX.txt
expect 1 "mixed wildcards cannot grant extra paths"
new_repo literalquestion "$approved" 'touch ran' 'src/a?.txt'
echo wrong > src/ab.txt
expect 1 "question mark cannot match an arbitrary character"
new_repo punctuation "$approved" 'true' 'src/a`b.txt'
echo ok > 'src/a`b.txt'
expect 0 "Markdown delimiters leave internal backticks intact"
echo wrong > src/ab.txt
expect 1 "removing punctuation cannot grant a different path"

new_repo dirty "$approved" 'grep -qx base src/a.txt'
expect 0 "clean candidate passes"
echo wrong > src/a.txt
expect 1 "same revisions with a local change require fresh validation"

new_repo repair "$approved" 'true'
mkdir tasks/repair && cp tasks/t1/TASK.md tasks/repair/TASK.md
echo 'Repairs tasks/t1' >> tasks/repair/TASK.md
sed 's/Not submitted/Pending QA/' tasks/t1/TASK.md > replacement && mv replacement tasks/t1/TASK.md
echo 'Approved addendum' >> tasks/t1/TASK.md
git add tasks && git commit -qm repair && git branch -f main HEAD
echo change > src/a.txt
expect 1 "an addendum cannot reactivate a closed contract"
expect 0 "a linked active repair has its own scope" tasks/repair

new_repo widen "$approved" 'touch ran'
sed 's|src/|other/|' tasks/t1/TASK.md > replacement && mv replacement tasks/t1/TASK.md
echo changed > other/b.txt
git commit -qam widen
expect 1 "a worker cannot approve wider scope"

new_repo rewrite "$approved" 'true'
sed 's/true/touch ran/' tasks/t1/TASK.md > replacement && mv replacement tasks/t1/TASK.md
expect 1 "a replacement command never runs"

new_repo forbidden "$approved" 'touch ran'
echo x > other/b.txt
expect 1 "block the command on scope failure"

new_repo progress "$approved" 'true'
sed 's/Authorized/In progress/' tasks/t1/TASK.md > replacement && mv replacement tasks/t1/TASK.md
expect 0 "execution can progress"
sed 's/In progress/Paused/' tasks/t1/TASK.md > replacement && mv replacement tasks/t1/TASK.md
expect 1 "a paused worker cannot deliver"
git commit -qam paused && git branch -f main HEAD
sed 's/Paused/Authorized/' tasks/t1/TASK.md > replacement && mv replacement tasks/t1/TASK.md
expect 1 "a paused base cannot be resumed locally"

new_repo rename "$approved" 'true'
git mv other/b.txt src/b.txt && git commit -qm move
expect 1 "a rename checks its source"
new_repo shared "$approved" 'true'
echo x > DEVELOPMENT.md
expect 1 "no implicit shared status edit"
new_repo draft "$approved" 'true'
sed 's/Accepted/Draft/' tasks/t1/TASK.md > replacement && mv replacement tasks/t1/TASK.md
git commit -qam draft && git branch -f main HEAD
expect 1 "approval text alone cannot authorize a draft"
new_repo fresh "$approved" 'true'
mkdir tasks/new && cp tasks/t1/TASK.md tasks/new/TASK.md
expect 1 "a task absent from the base cannot authorize itself" tasks/new
new_repo subfolder "$approved" 'true'
mkdir app && git mv src tasks app/ && git commit -qm sub && git branch -f main HEAD
cd app || exit 1
echo x > "src/带 空格.txt"
expect 0 "subfolder task and non-ASCII filename"
echo x > local.txt
expect 1 "subfolder untracked change"
new_repo duplicate "$approved" 'true'
echo '- Execution: Authorized' >> tasks/t1/TASK.md
git commit -qam duplicate && git branch -f main HEAD
expect 1 "ambiguous state fails"
new_repo criteria "$approved" 'true'
echo 'New goal' >> tasks/t1/TASK.md
expect 1 "protected specification cannot change"

new_repo staged "$approved" 'touch ran'
echo changed > other/b.txt && git add other/b.txt && echo base > other/b.txt
expect 1 "staged change hidden by working copy still fails"
new_repo evidence "$approved" 'true'
echo evidence > tasks/t1/PROGRESS.md
expect 0 "progress is allowed outside frozen contract"
echo '- Acceptance: Accepted' >> tasks/t1/TASK.md
expect 1 "worker cannot self-accept"
new_repo explicit "$approved" 'true'
sed 's|src/|DEVELOPMENT.md|' tasks/t1/TASK.md > replacement && mv replacement tasks/t1/TASK.md
git commit -qam coordinator && git branch -f main HEAD
echo status > DEVELOPMENT.md
expect 0 "explicit coordinator scope permits status updates"
echo version > VER
expect 1 "version still belongs to coordinator"
new_repo unauthorized "$approved" 'touch ran'
sed 's/Authorized/Not authorized/' tasks/t1/TASK.md > replacement && mv replacement tasks/t1/TASK.md
git commit -qam unauthorized && git branch -f main HEAD
expect 1 "unauthorized base cannot deliver"
new_repo missingcmd "$approved" 'true'
sed '/^- Done command/d' tasks/t1/TASK.md > replacement && mv replacement tasks/t1/TASK.md
git commit -qam missingcmd && git branch -f main HEAD
expect 1 "missing base command fails"

for state in Accepted 'Pending QA' unknown missing duplicate; do
  new_repo "state-$state" "$approved" 'touch ran'
  case "$state" in
    missing) sed '/^- Acceptance:/d' tasks/t1/TASK.md > replacement ;;
    duplicate) cat tasks/t1/TASK.md > replacement; echo '- Acceptance: Not submitted' >> replacement ;;
    *) sed "s/Not submitted/$state/" tasks/t1/TASK.md > replacement ;;
  esac
  mv replacement tasks/t1/TASK.md
  git commit -qam state && git branch -f main HEAD
  expect 1 "reject $state acceptance on base before running command"
done

new_repo generate "$approved" 'echo output > generated.txt'
expect 1 "generated files are checked after success"
new_repo generate_staged "$approved" 'echo output > other/b.txt && git add other/b.txt'
expect 1 "staged side effects are checked after success"
new_repo generate_ok "$approved" 'echo output > src/allowed.txt'
expect 0 "approved output can be written"
new_repo changed_contract "$approved" 'echo extra >> tasks/t1/TASK.md'
expect 1 "command cannot change protected terms"
new_repo changed_link "$approved" 'mv tasks/t1/TASK.md tasks/t1/original && ln -s original tasks/t1/TASK.md'
expect 1 "linked contract after command fails"
new_repo issue "$approved" 'touch ran'
echo '- Issue: #1' >> tasks/t1/TASK.md
expect 1 "issue pointers stay out of frozen contracts"

new_repo masked "$approved" 'touch ran'
echo extra >> tasks/t1/TASK.md && git add tasks/t1/TASK.md
git show main:tasks/t1/TASK.md > tasks/t1/TASK.md
expect 1 "staged contract edits hidden by working copy fail"
git commit -qm changed
expect 1 "committed contract edits hidden by working copy fail"

# Render the actual templates so a formatting change cannot silently break delivery.
for template in TASK TASK-SMALL; do
  new_repo "$template" "$approved" 'true'
  sed -e 's/Contract: Draft/Contract: Accepted/' -e 's/Execution: Not authorized/Execution: Authorized/' \
      -e "s/^- Approved:.*/$approved/" -e 's|^  - Status: Not yet defined|  - `src/`|' \
      -e 's|^\(- Done command: \).*|\1`test -f src/a.txt`|' \
      "$kit/templates/$template.template.md" > tasks/t1/TASK.md || exit 1
  git commit -qam contract && git branch -f main HEAD || exit 1
  echo change > src/a.txt
  expect 0 "$template supports checked delivery"
done

echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
