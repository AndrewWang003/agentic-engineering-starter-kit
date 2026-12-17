#!/usr/bin/env bash
# Exercises the AESK enforcement hooks against a throwaway fixture repository.
# Usage, from the source-kit root: bash examples/regression-tests/enforcement-hooks-test.sh
# Needs git and python3. Touches nothing outside a temporary directory.
set -u
kit="$(cd "$(dirname "$0")/../.." && pwd)"
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
fail=0
is() { "$@"; echo $?; }   # exit status of a test, e.g. "$(is [ -f x ])"
check() { # check <name> <expected exit> <actual exit>
  if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1 (expected $2, got $3)"; fail=1; fi
}

repo="$work/project"; mkdir -p "$repo/.claude" "$repo/src" "$repo/tasks/t1"
cd "$repo" || exit 1
git init -q && git checkout -q -b main && git config user.email t@example.com && git config user.name t
echo '{"permissions": {"allow": ["Bash(npm test)"]}, "hooks": {"Stop": [{"hooks": [{"type": "command", "command": "echo existing"}]}], "SessionStart": [{"hooks": [{"type": "command", "command": "bash .claude/hooks/session-start.sh"}]}]}}' >.claude/settings.json
mkdir -p .claude/hooks && printf '#!/bin/sh\n# project-owned hook\n' >.claude/hooks/session-start.sh
echo 'keep me' >CLAUDE.md
echo 'a' >src/a.txt; echo 'b' >src/b.txt; echo 'notes' >NOTES.md
git add -A && git commit -qm base
cp -R "$kit/templates/claude/hooks/aes" .claude/hooks/aes
own_hook="$(cat .claude/hooks/session-start.sh)"

bash .claude/hooks/aes/aes-install.sh >/dev/null
bash .claude/hooks/aes/aes-install.sh | grep -q "Nothing to change"; check "install is idempotent" 0 $?
python3 - <<'PY'
import json
s = json.load(open(".claude/settings.json"))
assert s["permissions"]["allow"] == ["Bash(npm test)"]
cmds = [h["command"] for g in s["hooks"]["Stop"] for h in g["hooks"]]
assert "echo existing" in cmds and any("/.claude/hooks/aes/aes-stop.sh" in c for c in cmds)
starts = [h["command"] for g in s["hooks"]["SessionStart"] for h in g["hooks"]]
assert "bash .claude/hooks/session-start.sh" in starts and len(starts) == 2
assert len(s["hooks"]["PreToolUse"]) == 1
PY
check "install keeps existing settings and hooks" 0 $?
check "the project's own session-start.sh is untouched" 0 "$(is [ "$(cat .claude/hooks/session-start.sh)" = "$own_hook" ])"
git add -A && git commit -qm hooks

export CLAUDE_PROJECT_DIR="$repo"
h=".claude/hooks/aes"
edit() { printf '{"session_id":"%s","tool_name":"Edit","tool_input":{"file_path":"%s"}}' "$1" "$2" | bash $h/aes-pre-tool-use.sh 2>/dev/null; echo $?; }
stop() { printf '{"session_id":"%s","stop_hook_active":%s}' "$1" "$2" | bash $h/aes-stop.sh >/dev/null 2>&1; echo $?; }
# A passing done command blocks one Stop to tell the agent, then lets the next Stop through: "20" means that happened.
finish() { local a; a="$(printf '{"session_id":"%s","stop_hook_active":false}' "$1" | bash $h/aes-stop.sh 2>&1 >/dev/null)"; echo "$?" | tr -d '\n'
  case "$a" in *"done command passed"*) ;; *) printf 'x' ;; esac; stop "$1" true; }

check "no task: edit to src blocked" 2 "$(edit s1 "$repo/src/a.txt")"
check "no task: edit to tasks allowed" 0 "$(edit s1 "$repo/tasks/t1/TASK.md")"
# With no task, project documents written by the spec, interview, merge, and upgrade steps may change.
check "no task: PROJECT.md allowed" 0 "$(edit s1 "$repo/PROJECT.md")"
check "no task: ARCHITECTURE.md allowed" 0 "$(edit s1 "$repo/ARCHITECTURE.md")"
check "no task: an ADR allowed" 0 "$(edit s1 "$repo/docs/adr/ADR-001-store.md")"
check "no task: VER allowed" 0 "$(edit s1 "$repo/VER")"
check "no task: CLAUDE.md still blocked" 2 "$(edit s1 "$repo/CLAUDE.md")"
check "no task: the no-task list itself blocked" 2 "$(edit s1 "$repo/.claude/aes-no-task-files.txt")"
printf '{"session_id":"s1x","tool_input":{"file_path":"%s"}}' "$repo/src/a.txt" | bash $h/aes-pre-tool-use.sh 2>&1 | grep -q "^- PROJECT.md$"; check "no task: the block lists the files that may change" 0 $?
printf '# our own list\nNOTES.md   # meeting notes\n\n' >.claude/aes-no-task-files.txt
check "no task: a project list replaces the built-in one" 0 "$(edit s1 "$repo/NOTES.md")"
check "no task: files only in the built-in list are then blocked" 2 "$(edit s1 "$repo/PROJECT.md")"
printf '{"session_id":"s1y","source":"startup"}' | bash $h/aes-session-start.sh | grep -q "may change: NOTES.md"; check "no task: session start names the files that may change" 0 $?
rm .claude/aes-no-task-files.txt
check "outside project not checked" 0 "$(edit s1 /tmp/elsewhere.txt)"

cat >tasks/t1/TASK.md <<'MD'
## Allowed Scope

- Allowed files (one path or glob per line below; changing any other file is a scope expansion):
  - `src/a.txt`
  - `docs/*`
- Allowed behaviour changes: none

## Required Validation

- Done command (one command whose passing output proves the task is done): `grep -q good src/a.txt`
MD
bash $h/aes-task.sh set tasks/t1 >/dev/null 2>&1; check "set: refused while no approval is recorded" 1 $?
bash $h/aes-task.sh set tasks/t1 2>&1 | grep -q "aes-task.sh approve tasks/t1"; check "set: the refusal says how the user approves" 0 $?
check "set: a refused task stays inactive" 2 "$(edit s1 "$repo/src/a.txt")"
bash $h/aes-task.sh check tasks/t1 | grep -q "^Approval: not recorded"; check "check: reports a missing approval" 0 $?
echo '- Execution: Authorized in chat' >>tasks/t1/TASK.md
bash $h/aes-task.sh set tasks/t1 >/dev/null 2>&1; check "set: an approval line not written by approve is refused" 1 $?
echo '- Execution: Authorized by t on 2026-12-17 00:00 UTC (aes-task.sh approve)' >>tasks/t1/TASK.md
bash $h/aes-task.sh check tasks/t1 | grep -q "^Approval: by t on"; check "check: reports an approval in the older Execution-line format" 0 $?
bash $h/aes-task.sh set tasks/t1 >/dev/null; check "set active task" 0 $?
printf '{"session_id":"s2","source":"startup"}' | bash $h/aes-session-start.sh | grep -q "src/a.txt"; check "session start lists allowed files" 0 $?

check "allowed file" 0 "$(edit s2 "$repo/src/a.txt")"
check "glob match" 0 "$(edit s2 "$repo/docs/x/y.md")"
check "task folder always allowed" 0 "$(edit s2 "$repo/tasks/t1/notes.md")"
check "DEVELOPMENT.md always allowed" 0 "$(edit s2 "$repo/DEVELOPMENT.md")"
check "file outside scope blocked" 2 "$(edit s2 "$repo/src/b.txt")"
check "memory file blocked" 2 "$(edit s2 "$repo/CLAUDE.md")"
check "hook files blocked" 2 "$(edit s2 "$repo/.claude/settings.json")"
check "with a task, project documents follow its Allowed files" 2 "$(edit s2 "$repo/PROJECT.md")"

check "stop with no changes" 0 "$(stop s2 false)"
echo bad >src/a.txt
check "stop blocked: done command fails" 2 "$(stop s2 false)"
echo good >src/a.txt
check "stop passes: done command passes" 20 "$(finish s2)"
echo changed >src/b.txt
check "stop blocked: change outside scope (e.g. via Bash)" 2 "$(stop s2 false)"
check "retry 2" 2 "$(stop s2 true)"
check "retry 3" 2 "$(stop s2 true)"
out="$(printf '{"session_id":"s2","stop_hook_active":true}' | bash $h/aes-stop.sh 2>/dev/null)"; rc=$?
check "gives up after 3 attempts" 0 "$rc"
printf '%s' "$out" | python3 -c 'import json,sys; m=json.load(sys.stdin)["systemMessage"]; assert "NOT done" in m and "outside the Allowed files" in m'; check "tells the user the task is NOT done and why" 0 $?
grep -q "outside the Allowed files" tasks/t1/NOT-DONE.md; check "giving up writes NOT-DONE.md with the failed check" 0 $?
check "agent cannot edit NOT-DONE.md" 2 "$(edit s2 "$repo/tasks/t1/NOT-DONE.md")"
printf '{"session_id":"s2b","source":"startup"}' | bash $h/aes-session-start.sh | grep -q "NOT-DONE.md"; check "next session is warned" 0 $?
git checkout -q src/b.txt
check "stop passes once fixed" 20 "$(finish s2)"
gone=0; [ -f tasks/t1/NOT-DONE.md ] || gone=1; check "passing removes NOT-DONE.md" 1 "$gone"

python3 -c 'import sys; p="tasks/t1/TASK.md"; s=open(p).read(); open(p,"w").write(s.replace("  - `docs/*`\n", "  - `docs/*`\n  - `src/b.txt`\n"))'
check "widened scope blocked in same session" 2 "$(edit s2 "$repo/src/b.txt")"
check "widened scope loads in new session" 0 "$(edit s3 "$repo/src/b.txt")"

check "escape hatch" 0 "$(printf '{"session_id":"s4","tool_input":{"file_path":"%s"}}' "$repo/NOTES.md" | AES_HOOKS=off bash $h/aes-pre-tool-use.sh 2>/dev/null; echo $?)"

nojq="$work/nojq"; mkdir -p "$nojq"
for t in git bash sed awk cat cksum cut tr head id mkdir grep tail dirname rm printf python3; do
  p="$(command -v $t)" && ln -sf "$p" "$nojq/$t"
done
check "works without jq (python3)" 2 "$(printf '{"session_id":"s5","tool_input":{"file_path":"%s"}}' "$repo/NOTES.md" | PATH="$nojq" bash $h/aes-pre-tool-use.sh 2>/dev/null; echo $?)"
rm -f "$nojq/python3"
check "works without jq or python3" 2 "$(printf '{"session_id":"s6","tool_input":{"file_path":"%s"}}' "$repo/NOTES.md" | PATH="$nojq" bash $h/aes-pre-tool-use.sh 2>/dev/null; echo $?)"

start() { printf '{"session_id":"%s","source":"startup"}' "$1" | bash $h/aes-session-start.sh >/dev/null; }
# pause: a worker that asks a question mid-task writes the task's PAUSED note with aes-task.sh pause and may stop.
start q1; echo bad >src/a.txt
bash $h/aes-task.sh pause "asked the dispatcher about the API" >/dev/null; check "pause: recorded" 0 $?
grep -q "asked the dispatcher about the API" tasks/t1/PAUSED.md; check "pause: writes the question to the task's PAUSED note" 0 $?
out="$(printf '{"session_id":"q1","stop_hook_active":false}' | bash $h/aes-stop.sh 2>/dev/null)"; rc=$?
check "pause: the next stop goes through while the done command fails" 0 "$rc"
printf '%s' "$out" | python3 -c 'import json,sys; m=json.load(sys.stdin)["systemMessage"].lower(); assert "paused" in m and "not done" in m and "asked the dispatcher about the api" in m'; check "pause: tells the user it is paused, not done, and why" 0 $?
check "pause: writes no NOT-DONE.md" 1 "$(is [ -f tasks/t1/NOT-DONE.md ])"
check "pause: lasts until the note is removed" 0 "$(stop q1 false)"
rm tasks/t1/PAUSED.md
check "pause: normal checks once the note is removed" 2 "$(stop q1 false)"
echo good >src/a.txt
check "pause: done command passes after it" 20 "$(finish q1)"
echo out >NOTES.md; bash $h/aes-task.sh pause "x" >/dev/null
check "pause: still blocks a change outside the Allowed files" 2 "$(stop q1 false)"
git checkout -q NOTES.md; rm -f tasks/t1/PAUSED.md
bash $h/aes-task.sh pause >/dev/null 2>&1; check "pause: refused without a reason" 1 $?
check "pause: a refused pause writes no note" 1 "$(is [ -f tasks/t1/PAUSED.md ])"

start s8                       # src/a.txt is already changed (in scope) when this session starts
echo bad >src/a.txt
check "resumed task: re-editing an already-changed file to a failing state blocks" 2 "$(stop s8 false)"
echo good >src/a.txt
check "resumed task: passes once the done command passes" 20 "$(finish s8)"
echo dirty >NOTES.md; start s9   # an out-of-scope file already changed and left alone
check "pre-existing untouched out-of-scope change does not block" 20 "$(finish s9)"
echo dirtier >NOTES.md
check "editing that out-of-scope file again blocks" 2 "$(stop s9 false)"
git checkout -q NOTES.md
echo old >tasks/t1/NOT-DONE.md; start s10   # NOT-DONE.md left by an earlier session
check "stop passes when the done command passes" 20 "$(finish s10)"
gone=0; [ -f tasks/t1/NOT-DONE.md ] || gone=1; check "NOT-DONE.md from an earlier session is removed" 1 "$gone"
echo bad >src/a.txt && git add -A && git commit -qm committed && echo old >tasks/t1/NOT-DONE.md && git add -A && git commit -qm nd
start s11                      # clean tree, committed NOT-DONE.md, done command still failing
check "committed NOT-DONE.md with failing done command blocks" 2 "$(stop s11 false)"
echo good >src/a.txt
check "committed NOT-DONE.md: passes once fixed" 20 "$(finish s11)"
gone=0; [ -f tasks/t1/NOT-DONE.md ] || gone=1; check "committed NOT-DONE.md is removed once fixed" 1 "$gone"
git add -A && git commit -qm fixed

echo bad >src/a.txt && git add -A && git commit -qm task && git checkout -q -b feature
echo good >src/a.txt && git commit -qam ok
bash $h/aes-ci-check.sh tasks/t1 main >/dev/null 2>&1; check "ci: in scope and done passes" 0 $?
echo x >NOTES.md && git commit -qam out
bash $h/aes-ci-check.sh tasks/t1 main >/dev/null 2>&1; check "ci: out-of-scope file fails" 1 $?
bash $h/aes-ci-check.sh tasks/t1 no-such-branch >/dev/null 2>&1; check "ci: unknown base fails closed" 1 $?
git checkout -q HEAD~1 -- NOTES.md && git commit -qm back && echo x >tasks/t1/NOT-DONE.md && git add -A && git commit -qm notdone
bash $h/aes-ci-check.sh tasks/t1 main >/dev/null 2>&1; check "ci: NOT-DONE.md fails" 1 $?

bash $h/aes-task.sh clear >/dev/null
check "cleared task blocks src again" 2 "$(edit s7 "$repo/src/a.txt")"
bash $h/aes-task.sh pause "x" >/dev/null 2>&1; check "pause: refused with no active task" 1 $?

# Single-file tasks (tasks/<id>.md), as in projects with a flat task list.
git checkout -q main
printf '# T012 login\n\nNo scope yet.\n' >tasks/T012-login.md
bash $h/aes-task.sh set tasks/T012-login.md >/dev/null 2>&1; check "flat task without Allowed files or done command is refused" 1 $?
bash $h/aes-task.sh set tasks/T012-login.md 2>&1 | grep -q "Allowed files"; check "the refusal says what to add" 0 $?
echo tasks/T012-login.md >"$(git rev-parse --absolute-git-dir)/aes-active-task"   # set by hand, skipping that check
check "incomplete flat task: other edits blocked" 2 "$(edit f1 "$repo/src/a.txt")"
printf '{"session_id":"f1x","tool_input":{"file_path":"%s"}}' "$repo/src/a.txt" | bash $h/aes-pre-tool-use.sh 2>&1 | grep -q "cannot be enforced"; check "incomplete flat task: the block says why" 0 $?
check "incomplete flat task: its own file may be edited" 0 "$(edit f1 "$repo/tasks/T012-login.md")"
start f2; echo y >src/b.txt
check "incomplete flat task: finishing with changes is blocked" 2 "$(stop f2 false)"
git checkout -q src/b.txt
cat >tasks/T012-login.md <<'MD'
# T012 login

- Allowed files (one path or glob per line below; changing any other file is a scope expansion):
  - `src/b.txt`
- Done command (one command whose passing output proves the task is done): `grep -q ok src/b.txt`
- Execution: Authorized by t on 2026-12-17 00:00 UTC (aes-task.sh approve)
MD
bash $h/aes-task.sh set tasks/T012-login.md >/dev/null; check "complete flat task can be set" 0 $?
check "flat task: allowed file" 0 "$(edit f3 "$repo/src/b.txt")"
check "flat task: other file blocked" 2 "$(edit f3 "$repo/src/a.txt")"
check "flat task: another task's file blocked" 2 "$(edit f3 "$repo/tasks/t1/TASK.md")"
check "flat task: NOT-DONE file blocked" 2 "$(edit f3 "$repo/tasks/T012-login.NOT-DONE.md")"
start f4; echo bad >src/b.txt
for a in false true true true; do stop f4 $a >/dev/null; done
check "flat task: giving up writes tasks/T012-login.NOT-DONE.md" 0 "$(is [ -f tasks/T012-login.NOT-DONE.md ])"
echo ok >src/b.txt
check "flat task: passes once fixed" 20 "$(finish f4)"
gone=0; [ -f tasks/T012-login.NOT-DONE.md ] || gone=1; check "flat task: NOT-DONE file removed once fixed" 1 "$gone"
bash $h/aes-ci-check.sh tasks/T012-login.md HEAD >/dev/null 2>&1; check "ci: flat task passes" 0 $?
echo tasks/nope.md >"$(git rev-parse --absolute-git-dir)/aes-active-task"
printf '{"session_id":"f6","tool_input":{"file_path":"%s"}}' "$repo/src/a.txt" | bash $h/aes-pre-tool-use.sh 2>&1 | grep -q "does not exist"; check "missing task file: edits blocked and the block says why" 0 $?
bash $h/aes-task.sh set tasks/T012-login.md >/dev/null
printf '# T013\n' >tasks/T013-old.md
bash $h/aes-ci-check.sh tasks/T013-old.md HEAD >/dev/null 2>&1; check "ci: incomplete flat task fails closed" 1 $?

# Task usability: review files, the done-command pass message, strict field lines, check, approve.
check "flat task: its review file may be written" 0 "$(edit f3 "$repo/tasks/T012-login-review.md")"
check "flat task: its review file by task id may be written" 0 "$(edit f3 "$repo/tasks/T012-review.md")"
check "flat task: another task id's review file is blocked" 2 "$(edit f3 "$repo/tasks/T013-review.md")"
printf '# review\n' >tasks/T012-review.md
bash $h/aes-task.sh check tasks/T012-review.md 2>&1 | grep -q "is a review report, NOT-DONE record, or PAUSED note, not a task contract"; check "a review file is not a task" 0 $?
bash $h/aes-task.sh set tasks/T012-review.md >/dev/null 2>&1; check "a review file cannot be set as the task" 1 $?
rm -f tasks/T012-review.md
check "folder task: REVIEW.md may be written" 0 "$(echo tasks/t1 >"$(git rev-parse --absolute-git-dir)/aes-active-task"; edit u0 "$repo/tasks/t1/REVIEW.md")"
bash $h/aes-task.sh set tasks/T012-login.md >/dev/null
start u1; echo ok2 >src/b.txt
err="$(printf '{"session_id":"u1","stop_hook_active":false}' | bash $h/aes-stop.sh 2>&1 >/dev/null)"; rc=$?
check "stop pass: blocks once so the agent hears it before its final report" 2 "$rc"
printf '%s' "$err" | grep -q "done command passed (grep -q ok src/b.txt). Now give your final report"; check "stop pass: tells the agent the done command passed" 0 $?
check "stop pass: the next Stop goes through" 0 "$(stop u1 true)"
echo ok3 >src/b.txt; check "stop pass: told again after a new passing change" 2 "$(stop u1 false)"
check "stop pass: then goes through" 0 "$(stop u1 true)"
echo ok4 >src/b.txt
out="$(printf '{"session_id":"u1","stop_hook_active":false}' | bash $h/aes-stop.sh 2>/dev/null)"; rc=$?
check "stop pass: at most two blocks per session, so it cannot loop" 0 "$rc"
printf '%s' "$out" | python3 -c 'import json,sys; m=json.load(sys.stdin)["systemMessage"]; assert "done command passed" in m and "grep -q ok src/b.txt" in m'; check "stop pass: after that it tells the user" 0 $?
bash $h/aes-task.sh show | grep -q "Last done command: passed"; check "show reports the last done command result" 0 $?
git checkout -q src/b.txt
cat >tasks/T014-prose.md <<'MD'
# T014 prose

- Done command is decided after the spike.
- Allowed files: see the notes below.
- Done command: npm test
MD
bash $h/aes-task.sh check tasks/T014-prose.md >/dev/null 2>&1; check "check: prose and unformatted lines are not read as the fields" 1 $?
msg="$(bash $h/aes-task.sh check tasks/T014-prose.md 2>&1)"
printf '%s' "$msg" | grep -q "No correctly formatted line was found"; check "check: says no correctly formatted line was found" 0 $?
printf '%s' "$msg" | grep -q "line 3: - Done command is decided"; check "check: lists near misses with line numbers" 0 $?
printf '%s' "$msg" | grep -q "line 5: - Done command: npm test"; check "check: an unquoted done command is a near miss" 0 $?
cat >>tasks/T014-prose.md <<'MD'
- Allowed files (one path or glob per line below):
  - `src/b.txt`
- Done command (one command whose passing output proves the task is done): `grep -q ok src/b.txt`
MD
bash $h/aes-task.sh check tasks/T014-prose.md >/dev/null 2>&1; check "check: the formatted lines are found after prose lines" 0 $?
bash $h/aes-task.sh check tasks/T014-prose.md | grep -q "^Done command: grep -q ok src/b.txt$"; check "check: shows the done command it will run" 0 $?
check "check sets nothing" 0 "$(is [ "$(bash $h/aes-task.sh show | head -n 1)" = "tasks/T012-login.md" ])"
cat >tasks/T015-approve.md <<'MD'
# T015 approve

- Contract: Draft
- Execution: Not authorized
- Acceptance: Not submitted
- Acceptance authority: User | Agent
- Checkpoint commits: Not authorized
- Next gate before implementation or continuation: User approval of contract
- Allowed files (one path or glob per line below):
  - `src/b.txt`
- Done command (one command whose passing output proves the task is done): `grep -q ok src/b.txt`

## Status

Contract: Draft; Execution: Not authorized; Acceptance: Not submitted
MD
approve_tty() { # approve_tty <answer> <task>...: runs approve in a pseudo-terminal, as a user would
  python3 - "$h/aes-task.sh" "$@" <<'PY' >/dev/null 2>&1
import os, pty, sys
pid, fd = pty.fork()
if pid == 0:
    os.execvp("bash", ["bash", sys.argv[1], "approve"] + sys.argv[3:])
os.write(fd, (sys.argv[2] + "\n").encode())
while True:
    try:
        if not os.read(fd, 1024): break
    except OSError: break
sys.exit(os.waitpid(pid, 0)[1] >> 8)
PY
  echo $?
}
check "approve: refused while a choice is undecided" 1 "$(approve_tty yes tasks/T015-approve.md)"
sed 's/^- Acceptance authority: User | Agent$/- Acceptance authority: User/' tasks/T015-approve.md >"$work/t15" && cat "$work/t15" >tasks/T015-approve.md
bash $h/aes-task.sh approve tasks/T015-approve.md </dev/null >/dev/null 2>&1; check "approve: refused without a terminal (agents)" 1 $?
bash $h/aes-task.sh approve tasks/T015-approve.md </dev/null 2>&1 | grep -q "Agents must not run it"; check "approve: the refusal says it is the user's step" 0 $?
check "approve: answering no approves nothing" 1 "$(approve_tty no tasks/T015-approve.md)"
check "approve: typing yes in a terminal approves" 0 "$(approve_tty yes tasks/T015-approve.md)"
grep -q "^- Contract: Accepted$" tasks/T015-approve.md && grep -q "^- Execution: Authorized$" tasks/T015-approve.md \
  && grep -q "^- Approved: by t on .* UTC, scope [0-9a-f]\{12\} (aes-task.sh approve)$" tasks/T015-approve.md \
  && grep -q "^Contract: Accepted; Execution: Authorized; Acceptance: Not submitted$" tasks/T015-approve.md \
  && grep -q "^- Next gate before implementation or continuation: None; execution approved$" tasks/T015-approve.md \
  && grep -q "^- Checkpoint commits: Not authorized$" tasks/T015-approve.md
check "approve: updates every approval field and records who and when" 0 $?
check "approve: sets the active task" 0 "$(is [ "$(bash $h/aes-task.sh show | head -n 1)" = "tasks/T015-approve.md" ])"
bash $h/aes-task.sh clear >/dev/null
bash $h/aes-task.sh set tasks/T015-approve.md >/dev/null; check "set: accepts a task that approve approved" 0 $?
# The agent records progress in Execution; the approval stays on its own line.
sed 's/^- Execution: Authorized$/- Execution: In progress/' tasks/T015-approve.md >"$work/t15" && cat "$work/t15" >tasks/T015-approve.md
bash $h/aes-task.sh clear >/dev/null
bash $h/aes-task.sh set tasks/T015-approve.md >/dev/null; check "set: still accepts the task after Execution moves to In progress" 0 $?
sed 's/^- Execution: In progress$/- Execution: Paused/' tasks/T015-approve.md >"$work/t15" && cat "$work/t15" >tasks/T015-approve.md
bash $h/aes-task.sh check tasks/T015-approve.md | grep -q "^Approval: by t on"; check "check: still reports the approval after Execution moves to Paused" 0 $?
check "approve: approving again works" 0 "$(approve_tty yes tasks/T015-approve.md)"
check "approve: approving again keeps one Approved line" 1 "$(grep -c "^- Approved:" tasks/T015-approve.md)"
# The approval is bound to the scope it approved: changing Allowed files or the done command needs a new approval.
cp tasks/T015-approve.md "$work/t15ok"
sed 's/^  - `src\/b.txt`$/  - `src\/b.txt`\
  - `src\/a.txt`/' "$work/t15ok" >tasks/T015-approve.md
bash $h/aes-task.sh clear >/dev/null
bash $h/aes-task.sh set tasks/T015-approve.md >/dev/null 2>&1; check "scope: set refuses a task whose Allowed files changed after approval" 1 $?
bash $h/aes-task.sh check tasks/T015-approve.md | grep -q "^Approval: no longer valid. The Allowed files or done command"; check "scope: check reports the approval is no longer valid" 0 $?
echo tasks/T015-approve.md >"$(git rev-parse --absolute-git-dir)/aes-active-task"   # active from an earlier session
check "scope: an active task with a changed scope blocks its Allowed files" 2 "$(edit sc1 "$repo/src/a.txt")"
check "scope: its own task file may still be edited back" 0 "$(edit sc1 "$repo/tasks/T015-approve.md")"
printf '{"session_id":"sc2","source":"startup"}' | bash $h/aes-session-start.sh | grep -q "changed after the user approved"; check "scope: session start says the scope changed after approval" 0 $?
sed 's/grep -q ok src\/b.txt/true/' "$work/t15ok" >tasks/T015-approve.md
bash $h/aes-task.sh set tasks/T015-approve.md >/dev/null 2>&1; check "scope: set refuses a task whose done command changed after approval" 1 $?
start sc3; echo changed >src/b.txt
printf '{"session_id":"sc3","stop_hook_active":false}' | bash $h/aes-stop.sh 2>&1 >/dev/null | grep -q "changed after the user approved"; check "scope: finishing is blocked while the scope differs from the approval" 0 $?
git checkout -q src/b.txt
check "scope: approving the new scope works" 0 "$(approve_tty yes tasks/T015-approve.md)"
bash $h/aes-task.sh set tasks/T015-approve.md >/dev/null; check "scope: set accepts it after the user approves again" 0 $?
cat "$work/t15ok" >tasks/T015-approve.md
for n in 16 17 18; do
  printf '# T0%s\n\n- Allowed files (one path or glob per line below):\n  - `src/b.txt`\n- Done command (one command whose passing output proves the task is done): `true`\n' "$n" >tasks/T0$n-old.md
done
check "approve: an old task without approval fields gets an Approval section" 0 "$(approve_tty yes tasks/T016-old.md)"
grep -q "^## Approval$" tasks/T016-old.md && grep -q "^- Execution: Authorized$" tasks/T016-old.md && grep -q "^- Approved: by t on" tasks/T016-old.md; check "approve: the Approval section records who and when" 0 $?
bash $h/aes-task.sh clear >/dev/null
check "approve: batch refused when one task is incomplete" 1 "$(approve_tty yes tasks/T017-old.md tasks/nope.md)"
check "approve: a refused batch approves none of its tasks" 1 "$(is grep -q "aes-task.sh approve" tasks/T017-old.md)"
check "approve: several tasks with one yes" 0 "$(approve_tty yes tasks/T017-old.md tasks/T018-old.md)"
grep -q "(aes-task.sh approve)$" tasks/T017-old.md && grep -q "(aes-task.sh approve)$" tasks/T018-old.md; check "approve: a batch records approval in every task" 0 $?
check "approve: a batch sets no active task" 0 "$(is [ "$(bash $h/aes-task.sh show | head -n 1)" = "No active task." ])"
bash $h/aes-task.sh set tasks/T018-old.md >/dev/null; check "set: accepts a task approved in a batch" 0 $?
git checkout -q -- tasks 2>/dev/null; rm -f tasks/T014-prose.md tasks/T015-approve.md tasks/T016-old.md tasks/T017-old.md tasks/T018-old.md
bash $h/aes-task.sh set tasks/T012-login.md >/dev/null

# Pausing to ask the user: the Stop hook lets the agent stop without the done command or a NOT-DONE record.
start p1; echo bad >src/b.txt
check "pause: without a PAUSED note, a failing done command blocks" 2 "$(stop p1 false)"
check "pause: the task's PAUSED note may be written" 0 "$(edit p1 "$repo/tasks/T012-login.PAUSED.md")"
printf '# Question\n\nShould login also cover "SSO"?\n' >tasks/T012-login.PAUSED.md
out="$(printf '{"session_id":"p1","stop_hook_active":true}' | bash $h/aes-stop.sh 2>/dev/null)"; rc=$?
check "pause: the agent may stop" 0 "$rc"
printf '%s' "$out" | python3 -c 'import json,sys; m=json.load(sys.stdin)["systemMessage"]; assert "paused" in m and "Should login also cover \"SSO\"?" in m'; check "pause: tells the user why" 0 $?
check "pause: no NOT-DONE record" 1 "$(is [ -f tasks/T012-login.NOT-DONE.md ])"
echo x >NOTES.md
check "pause: a change outside the Allowed files still blocks" 2 "$(stop p1 false)"
git checkout -q NOTES.md
printf '{"session_id":"p2","source":"startup"}' | bash $h/aes-session-start.sh | grep -q "PAUSED: .*Should login also cover"; check "pause: the next session is told" 0 $?
bash $h/aes-task.sh check tasks/T012-login.PAUSED.md >/dev/null 2>&1; check "pause: a PAUSED note is not a task" 1 $?
printf '# T019\n\n- Allowed files (x):\n  - `src/b.txt`\n- Done command (x): `true`\n' >tasks/T019-unapproved.md
bash $h/aes-task.sh set tasks/T019-unapproved.md >/dev/null 2>&1   # refused; T012 stays active
git add -A && git commit -qm unapproved
out="$(bash $h/aes-ci-check.sh tasks/T019-unapproved.md HEAD~1 2>&1)"; rc=$?
check "ci: a task without recorded approval fails" 1 "$rc"
printf '%s' "$out" | grep -q "no approval recorded"; check "ci: says the approval is missing" 0 $?
git rm -q tasks/T019-unapproved.md
git add -A && git commit -qm paused
bash $h/aes-ci-check.sh tasks/T012-login.md HEAD~1 >/dev/null 2>&1; check "ci: a paused task fails" 1 $?
start p3; cp tasks/T012-login.md "$work/t12"
sed 's/grep -q ok src\/b.txt/true/' "$work/t12" >tasks/T012-login.md
check "pause: a scope change made while paused does not block stopping" 0 "$(stop p3 false)"
rm tasks/T012-login.PAUSED.md
check "scope change without a PAUSED note blocks stopping" 2 "$(stop p3 false)"
cat "$work/t12" >tasks/T012-login.md
check "pause: once removed, the failing done command blocks again" 2 "$(stop p1 false)"
echo ok >src/b.txt

# Worktrees: each one has its own active task.
git add -A && git commit -qm flat && git worktree add -q "$work/wt" -b wt-branch
wt_task="$(cd "$work/wt" && CLAUDE_PROJECT_DIR="$work/wt" bash .claude/hooks/aes/aes-task.sh show)"
check "a new worktree starts with no active task" 0 "$(is [ "$wt_task" = "No active task." ])"
check "the main checkout keeps its task" 0 "$(edit f5 "$repo/src/b.txt")"
check "the worktree blocks code edits until its own task is set" 2 "$(printf '{"session_id":"w1","tool_input":{"file_path":"%s"}}' "$work/wt/src/b.txt" | CLAUDE_PROJECT_DIR="$work/wt" bash "$work/wt/.claude/hooks/aes/aes-pre-tool-use.sh" 2>/dev/null; echo $?)"
(cd "$work/wt" && CLAUDE_PROJECT_DIR="$work/wt" bash .claude/hooks/aes/aes-task.sh set tasks/T012-login.md >/dev/null); check "a worker sets the approved task committed on its branch" 0 $?
check "the worker may then edit that task's Allowed files" 0 "$(printf '{"session_id":"w2","tool_input":{"file_path":"%s"}}' "$work/wt/src/b.txt" | CLAUDE_PROJECT_DIR="$work/wt" bash "$work/wt/.claude/hooks/aes/aes-pre-tool-use.sh" 2>/dev/null; echo $?)"

# A project in a subfolder of a repository: paths are project-relative, and each project keeps its own task.
mono="$work/mono"; mkdir -p "$mono/app/src" "$mono/app/tasks" "$mono/app/.claude/hooks" "$mono/other" "$mono/app2/.claude/hooks"
(
  cd "$mono" && git init -q && git checkout -q -b main && git config user.email t@example.com && git config user.name t
  cp -R "$kit/templates/claude/hooks/aes" app/.claude/hooks/aes && cp -R "$kit/templates/claude/hooks/aes" app2/.claude/hooks/aes
  echo a >app/src/a.txt; echo o >other/o.txt
  printf '# T1\n\n- Allowed files (x):\n  - `src/a.txt`\n- Done command (x): `grep -q good src/a.txt`\n- Execution: Authorized by t on 2026-12-18 00:00 UTC (aes-task.sh approve)\n' >app/tasks/T1-a.md
  git add -A && git commit -qm base
)
cd "$mono/app" || exit 1
export CLAUDE_PROJECT_DIR="$mono/app"
bash $h/aes-task.sh set tasks/T1-a.md >/dev/null; check "subfolder: set a task" 0 $?
printf '{"session_id":"m1","source":"startup"}' | bash $h/aes-session-start.sh >/dev/null
echo good >src/a.txt; echo changed >../other/o.txt
check "subfolder: an Allowed file is in scope and changes outside the project are ignored" 20 "$(finish m1)"
echo x >src/b.txt
check "subfolder: a project file outside the Allowed files still blocks" 2 "$(stop m1 false)"
rm src/b.txt
check "subfolder: a second project in the repository has its own (no) active task" 0 "$(is [ "$(CLAUDE_PROJECT_DIR="$mono/app2" bash "$mono/app2/.claude/hooks/aes/aes-task.sh" show | head -n 1)" = "No active task." ])"
git -C "$mono" checkout -q other/o.txt && git checkout -q -b feature && git commit -qam work
echo y >../other/o.txt && git commit -qam other
bash $h/aes-ci-check.sh tasks/T1-a.md main >/dev/null 2>&1; check "subfolder: ci compares project-relative paths and ignores the rest of the repository" 0 $?
cd "$repo" || exit 1
export CLAUDE_PROJECT_DIR="$repo"

# Uninstall removes only the AESK entries.
bash $h/aes-install.sh --uninstall >/dev/null
python3 - <<'PY2'
import json
s = json.load(open(".claude/settings.json"))
cmds = [h["command"] for ev in s["hooks"].values() for g in ev for h in g["hooks"]]
assert not any("/.claude/hooks/aes/" in c for c in cmds), cmds
assert "echo existing" in cmds and "bash .claude/hooks/session-start.sh" in cmds
assert s["permissions"]["allow"] == ["Bash(npm test)"] and "PreToolUse" not in s["hooks"]
PY2
check "uninstall removes only the AESK entries" 0 $?
bash $h/aes-install.sh --uninstall | grep -q "Nothing to change"; check "uninstalling twice changes nothing" 0 $?
check "the project's own hook survives uninstall" 0 "$(is [ "$(cat .claude/hooks/session-start.sh)" = "$own_hook" ])"

[ "$fail" -eq 0 ] && echo "All enforcement hook checks passed." || echo "Some checks failed."
exit "$fail"
