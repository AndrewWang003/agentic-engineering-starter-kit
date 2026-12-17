#!/usr/bin/env bash
# Exercises the AES enforcement hooks against a throwaway fixture repository.
# Usage, from the source-kit root: bash examples/regression-tests/enforcement-hooks-test.sh
# Needs git and python3. Touches nothing outside a temporary directory.
set -u
kit="$(cd "$(dirname "$0")/../.." && pwd)"
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
fail=0
check() { # check <name> <expected exit> <actual exit>
  if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1 (expected $2, got $3)"; fail=1; fi
}

repo="$work/project"; mkdir -p "$repo/.claude" "$repo/src" "$repo/tasks/t1"
cd "$repo" || exit 1
git init -q && git checkout -q -b main && git config user.email t@example.com && git config user.name t
echo '{"permissions": {"allow": ["Bash(npm test)"]}, "hooks": {"Stop": [{"hooks": [{"type": "command", "command": "echo existing"}]}]}}' >.claude/settings.json
echo 'keep me' >CLAUDE.md
echo 'a' >src/a.txt; echo 'b' >src/b.txt; echo 'notes' >NOTES.md
git add -A && git commit -qm base
cp -R "$kit/templates/claude/hooks" .claude/hooks

bash .claude/hooks/install-hooks.sh >/dev/null
bash .claude/hooks/install-hooks.sh | grep -q "nothing changed"; check "install is idempotent" 0 $?
python3 - <<'PY'
import json
s = json.load(open(".claude/settings.json"))
assert s["permissions"]["allow"] == ["Bash(npm test)"]
cmds = [h["command"] for g in s["hooks"]["Stop"] for h in g["hooks"]]
assert "echo existing" in cmds and any("stop.sh" in c for c in cmds)
assert len(s["hooks"]["PreToolUse"]) == 1
PY
check "install keeps existing settings and hooks" 0 $?
git add -A && git commit -qm hooks

export CLAUDE_PROJECT_DIR="$repo"
h=".claude/hooks"
edit() { printf '{"session_id":"%s","tool_name":"Edit","tool_input":{"file_path":"%s"}}' "$1" "$2" | bash $h/pre-tool-use.sh 2>/dev/null; echo $?; }
stop() { printf '{"session_id":"%s","stop_hook_active":%s}' "$1" "$2" | bash $h/stop.sh >/dev/null 2>&1; echo $?; }

check "no task: edit to src blocked" 2 "$(edit s1 "$repo/src/a.txt")"
check "no task: edit to tasks allowed" 0 "$(edit s1 "$repo/tasks/t1/TASK.md")"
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
bash $h/aes-task.sh set tasks/t1 >/dev/null; check "set active task" 0 $?
printf '{"session_id":"s2","source":"startup"}' | bash $h/session-start.sh | grep -q "src/a.txt"; check "session start lists allowed files" 0 $?

check "allowed file" 0 "$(edit s2 "$repo/src/a.txt")"
check "glob match" 0 "$(edit s2 "$repo/docs/x/y.md")"
check "task folder always allowed" 0 "$(edit s2 "$repo/tasks/t1/notes.md")"
check "DEVELOPMENT.md always allowed" 0 "$(edit s2 "$repo/DEVELOPMENT.md")"
check "file outside scope blocked" 2 "$(edit s2 "$repo/src/b.txt")"
check "memory file blocked" 2 "$(edit s2 "$repo/CLAUDE.md")"
check "hook files blocked" 2 "$(edit s2 "$repo/.claude/settings.json")"

check "stop with no changes" 0 "$(stop s2 false)"
echo bad >src/a.txt
check "stop blocked: done command fails" 2 "$(stop s2 false)"
echo good >src/a.txt
check "stop passes: done command passes" 0 "$(stop s2 false)"
echo changed >src/b.txt
check "stop blocked: change outside scope (e.g. via Bash)" 2 "$(stop s2 false)"
check "retry 2" 2 "$(stop s2 true)"
check "retry 3" 2 "$(stop s2 true)"
out="$(printf '{"session_id":"s2","stop_hook_active":true}' | bash $h/stop.sh 2>/dev/null)"; rc=$?
check "gives up after 3 attempts" 0 "$rc"
printf '%s' "$out" | python3 -c 'import json,sys; m=json.load(sys.stdin)["systemMessage"]; assert "NOT done" in m and "outside the Allowed files" in m'; check "tells the user the task is NOT done and why" 0 $?
grep -q "outside the Allowed files" tasks/t1/NOT-DONE.md; check "giving up writes NOT-DONE.md with the failed check" 0 $?
check "agent cannot edit NOT-DONE.md" 2 "$(edit s2 "$repo/tasks/t1/NOT-DONE.md")"
printf '{"session_id":"s2b","source":"startup"}' | bash $h/session-start.sh | grep -q "NOT-DONE.md"; check "next session is warned" 0 $?
git checkout -q src/b.txt
check "stop passes once fixed" 0 "$(stop s2 false)"
gone=0; [ -f tasks/t1/NOT-DONE.md ] || gone=1; check "passing removes NOT-DONE.md" 1 "$gone"

python3 -c 'import sys; p="tasks/t1/TASK.md"; s=open(p).read(); open(p,"w").write(s.replace("  - `docs/*`\n", "  - `docs/*`\n  - `src/b.txt`\n"))'
check "widened scope blocked in same session" 2 "$(edit s2 "$repo/src/b.txt")"
check "widened scope loads in new session" 0 "$(edit s3 "$repo/src/b.txt")"

check "escape hatch" 0 "$(printf '{"session_id":"s4","tool_input":{"file_path":"%s"}}' "$repo/NOTES.md" | AES_HOOKS=off bash $h/pre-tool-use.sh 2>/dev/null; echo $?)"

nojq="$work/nojq"; mkdir -p "$nojq"
for t in git bash sed awk cat cksum cut tr head id mkdir grep tail dirname rm printf python3; do
  p="$(command -v $t)" && ln -sf "$p" "$nojq/$t"
done
check "works without jq (python3)" 2 "$(printf '{"session_id":"s5","tool_input":{"file_path":"%s"}}' "$repo/NOTES.md" | PATH="$nojq" bash $h/pre-tool-use.sh 2>/dev/null; echo $?)"
rm -f "$nojq/python3"
check "works without jq or python3" 2 "$(printf '{"session_id":"s6","tool_input":{"file_path":"%s"}}' "$repo/NOTES.md" | PATH="$nojq" bash $h/pre-tool-use.sh 2>/dev/null; echo $?)"

start() { printf '{"session_id":"%s","source":"startup"}' "$1" | bash $h/session-start.sh >/dev/null; }
start s8                       # src/a.txt is already changed (in scope) when this session starts
echo bad >src/a.txt
check "resumed task: re-editing an already-changed file to a failing state blocks" 2 "$(stop s8 false)"
echo good >src/a.txt
check "resumed task: passes once the done command passes" 0 "$(stop s8 false)"
echo dirty >NOTES.md; start s9   # an out-of-scope file already changed and left alone
check "pre-existing untouched out-of-scope change does not block" 0 "$(stop s9 false)"
echo dirtier >NOTES.md
check "editing that out-of-scope file again blocks" 2 "$(stop s9 false)"
git checkout -q NOTES.md
echo old >tasks/t1/NOT-DONE.md; start s10   # NOT-DONE.md left by an earlier session
check "stop passes when the done command passes" 0 "$(stop s10 false)"
gone=0; [ -f tasks/t1/NOT-DONE.md ] || gone=1; check "NOT-DONE.md from an earlier session is removed" 1 "$gone"
echo bad >src/a.txt && git add -A && git commit -qm committed && echo old >tasks/t1/NOT-DONE.md && git add -A && git commit -qm nd
start s11                      # clean tree, committed NOT-DONE.md, done command still failing
check "committed NOT-DONE.md with failing done command blocks" 2 "$(stop s11 false)"
echo good >src/a.txt
check "committed NOT-DONE.md: passes once fixed" 0 "$(stop s11 false)"
gone=0; [ -f tasks/t1/NOT-DONE.md ] || gone=1; check "committed NOT-DONE.md is removed once fixed" 1 "$gone"
git add -A && git commit -qm fixed

echo bad >src/a.txt && git add -A && git commit -qm task && git checkout -q -b feature
echo good >src/a.txt && git commit -qam ok
bash $h/ci-check.sh tasks/t1 main >/dev/null 2>&1; check "ci: in scope and done passes" 0 $?
echo x >NOTES.md && git commit -qam out
bash $h/ci-check.sh tasks/t1 main >/dev/null 2>&1; check "ci: out-of-scope file fails" 1 $?
bash $h/ci-check.sh tasks/t1 no-such-branch >/dev/null 2>&1; check "ci: unknown base fails closed" 1 $?
git checkout -q HEAD~1 -- NOTES.md && git commit -qm back && echo x >tasks/t1/NOT-DONE.md && git add -A && git commit -qm notdone
bash $h/ci-check.sh tasks/t1 main >/dev/null 2>&1; check "ci: NOT-DONE.md fails" 1 $?

bash $h/aes-task.sh clear >/dev/null
check "cleared task blocks src again" 2 "$(edit s7 "$repo/src/a.txt")"

[ "$fail" -eq 0 ] && echo "All enforcement hook checks passed." || echo "Some checks failed."
exit "$fail"
