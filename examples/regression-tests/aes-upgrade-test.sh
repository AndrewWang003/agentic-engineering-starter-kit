#!/usr/bin/env bash
# Exercises tools/aes-upgrade.py against throwaway projects shaped like real ones:
# - "catchstamp": onboarded before manifests existed (AESK 1e3a3e0), one skill edited locally, its own
#   .claude/hooks/session-start.sh, flat tasks/T001-*.md, no roles, no ARCHITECTURE.md, no Precedence section;
# - "fillnest": never onboarded, flat tasks/046-*.md.
# Usage, from the source-kit root: bash examples/regression-tests/aes-upgrade-test.sh
# Needs git and python3, and the kit's full history (for 1e3a3e0). Touches nothing outside a temporary directory.
set -u
kit="$(cd "$(dirname "$0")/../.." && pwd)"
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
fail=0
is() { "$@"; echo $?; }   # exit status of a test, e.g. "$(is [ -f x ])"
check() { # check <name> <expected exit> <actual exit>
  if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1 (expected $2, got $3)"; fail=1; fi
}
up() { python3 "$tool" "$@"; }
plan_id() { up plan "$@" | sed -n 's/^Plan id: //p'; }
in_group() { # in_group <plan output> <group heading start> <path>
  printf '%s\n' "$1" | awk -v g="$2" -v p="  $3" '/^[A-Z]/ { on = (index($0, g) == 1) } on && index($0, p) == 1 { f = 1 } END { exit !f }'
}
newrepo() { mkdir -p "$1" && cd "$1" && git init -q && git checkout -q -b main && git config user.email t@example.com && git config user.name t; }

# A copy of the kit, so the test can make "later AESK versions" without touching the real kit.
# It carries the kit's working tree as it is now, including uncommitted changes, on top of its full history.
git clone -q "$kit" "$work/kit"
(cd "$work/kit" && git ls-files) | while IFS= read -r x; do [ -e "$kit/$x" ] || rm -f "$work/kit/$x"; done
(cd "$kit" && git ls-files -co --exclude-standard -z) | python3 -c '
import os, shutil, sys
src, dst = sys.argv[1:3]
for rel in sys.stdin.read().split("\0"):
    if rel and os.path.lexists(os.path.join(src, rel)):
        os.makedirs(os.path.dirname(os.path.join(dst, rel)), exist_ok=True)
        shutil.copy2(os.path.join(src, rel), os.path.join(dst, rel), follow_symlinks=False)' "$kit" "$work/kit"
(cd "$work/kit" && git add -A && git -c user.email=t@example.com -c user.name=t commit -qm "kit under test" --allow-empty)
tool="$work/kit/tools/aes-upgrade.py"

# --- CatchStamp-shaped project ---
p="$work/catchstamp"; newrepo "$p"
(cd "$work/kit" && git archive 1e3a3e0 .agents templates) | tar -x
printf '\nLocal rule added by the project.\n' >>.agents/skills/review-task/SKILL.md
printf '# Agentic Engineering System\n\n- Source-kit version or commit: 1e3a3e0\n' >AGENTIC_ENGINEERING.md
printf '# Agents\n\nProject rules.\n' >AGENTS.md
printf 'Own memory notes.\n' >CLAUDE.md
mkdir -p .claude/hooks src tasks
printf '#!/bin/sh\ngit config user.name cloud-bot\n' >.claude/hooks/session-start.sh
echo '{"hooks": {"SessionStart": [{"hooks": [{"type": "command", "command": "bash .claude/hooks/session-start.sh"}]}]}}' >.claude/settings.json
echo 'app' >src/app.js
printf '# T001 map pins\n\n- Done command is decided later.\n- Allowed files: see notes\n' >tasks/T001-map-pins.md   # prose, not the field lines
printf '# T001 review\n' >tasks/T001-review.md; printf '# Review\n' >tasks/REVIEW.md   # review reports, not tasks
mkdir -p tasks/T002-ok && printf '# T002\n\n- Allowed files:\n  - src/app.js\n- Done command (exit 0 = done): `true`\n' >tasks/T002-ok/TASK.md
mkdir -p tasks/T003-ok && printf '# T003\n\n- Execution: In progress\n- Approved: by u on 2026-12-18 00:00 UTC (aes-task.sh approve)\n- Allowed files:\n  - src/app.js\n- Done command (exit 0 = done): `true`\n' >tasks/T003-ok/TASK.md
printf '# Paused\n\nWhich map provider?\n' >tasks/T001-map-pins.PAUSED.md   # a PAUSED note, not a task
printf '.claude/*\n!.claude/settings.json\n!.claude/hooks/\n' >.gitignore   # as CatchStamp ignores .claude/
git add -A && git commit -qm base
kept_paths="src tasks AGENTS.md CLAUDE.md AGENTIC_ENGINEERING.md .claude/hooks/session-start.sh .agents/skills/review-task/SKILL.md"

out="$(up plan "$p")"; check "plan runs on an old onboarding" 0 $?
printf '%s' "$out" | grep -q "Rerun with --from 1e3a3e0"; check "plan points to the commit AGENTIC_ENGINEERING.md records" 0 $?
in_group "$out" "Needs the user" ".agents/skills/to-spec/SKILL.md"; check "without --from, old AESK files are unknown and need a decision" 0 $?
check "plan writes nothing" 0 "$(is [ -z "$(git status --porcelain)" ])"

out="$(up plan "$p" --from 1e3a3e0 --hooks)"
in_group "$out" "Will add" ".agents/roles/dispatcher.md"; check "--from: missing roles will be added" 0 $?
in_group "$out" "Will add" ".claude/hooks/aes/aes-stop.sh"; check "--hooks: AESK hooks will be added under .claude/hooks/aes/" 0 $?
in_group "$out" "Will update" ".agents/skills/to-spec/SKILL.md"; check "--from: a file identical to 1e3a3e0 will be updated" 0 $?
in_group "$out" "Needs the user" ".agents/skills/review-task/SKILL.md"; check "--from: a locally edited file needs a decision" 0 $?
in_group "$out" "Will add a .claude/skills link" ".claude/skills/start-task"; check "missing .claude/skills links will be added" 0 $?
printf '%s' "$out" | grep -q "Precedence"; check "plan suggests the Precedence section" 0 $?
printf '%s' "$out" | grep -q "ARCHITECTURE.md is missing"; check "plan suggests ARCHITECTURE.md" 0 $?
printf '%s' "$out" | grep -q "^  .claude/hooks/session-start.sh"; check "the project's own hook is not in the plan" 1 $?
printf '%s' "$out" | grep -q ".gitignore hides .* the .claude/skills links"; check "warns that .gitignore hides the skill links" 0 $?
printf '%s' "$out" | grep -q "1 of 3 tasks have no Allowed files or no Done command"; check "warns how many tasks the hooks would block, not counting review files or PAUSED notes" 0 $?
printf '%s' "$out" | grep -q "1 of 3 tasks have Allowed files and a Done command but no approval recorded"; check "warns how many complete tasks set would refuse for lacking approval (an Approved line counts)" 0 $?
printf '%s' "$out" | grep -q "under .github/ are visible.*ISSUE_TEMPLATE"; check "flags new .github files as visible on GitHub" 0 $?

up apply "$p" --plan 000000000000 --from 1e3a3e0 --hooks >/dev/null 2>&1; check "apply with a stale plan id is refused" 1 $?
check "a refused apply writes nothing" 0 "$(is [ -z "$(git status --porcelain)" ])"
cp .agents/skills/to-spec/SKILL.md "$work/orig" && echo 'committed edit' >>.agents/skills/to-spec/SKILL.md
git commit -qam edit && cp "$work/orig" .agents/skills/to-spec/SKILL.md   # back to 1e3a3e0, but not committed
id="$(plan_id "$p" --from 1e3a3e0 --hooks)"
up apply "$p" --plan "$id" --from 1e3a3e0 --hooks >/dev/null 2>&1; check "apply refuses to update a file with uncommitted changes" 1 $?
git commit -qam revert

id="$(plan_id "$p" --from 1e3a3e0 --hooks)"
out="$(up apply "$p" --plan "$id" --from 1e3a3e0 --hooks)"; check "apply with the approved plan id" 0 $?
printf '%s' "$out" | grep -q "Precedence"; check "apply lists what is still to do by hand" 0 $?
check "code, tasks, AGENTS.md, CLAUDE.md, own hook, and the edited skill are untouched" 0 "$(is [ -z "$(git status --porcelain -- $kept_paths)" ])"
cmp -s .agents/roles/dispatcher.md "$work/kit/.agents/roles/dispatcher.md"; check "roles added" 0 $?
cmp -s .agents/skills/to-spec/SKILL.md "$work/kit/.agents/skills/to-spec/SKILL.md"; check "unchanged old file updated" 0 $?
check "hook scripts are executable" 0 "$(is [ -x .claude/hooks/aes/aes-stop.sh ])"
check "skill links resolve" 0 "$(is [ -f .claude/skills/start-task/SKILL.md ])"
python3 - <<'PY'
import json
cmds = [h["command"] for ev in json.load(open(".claude/settings.json"))["hooks"].values() for g in ev for h in g["hooks"]]
assert "bash .claude/hooks/session-start.sh" in cmds, cmds
assert sum("/.claude/hooks/aes/" in c for c in cmds) == 3, cmds
PY
check "settings keep the project's hook and add the three AESK hooks" 0 $?
grep -q "^version	$(cd "$work/kit" && git rev-parse HEAD)$" .agents/aes-manifest.txt; check "manifest records the AESK version" 0 $?
grep -q "review-task/SKILL.md" .agents/aes-manifest.txt; check "an undecided file is not recorded as AES-owned" 1 $?

git add -A && git commit -qm "aes upgrade"
out="$(up plan "$p")"
printf '%s' "$out" | grep -qE "^Will (add|update)|^Will add"; check "second plan has nothing to add or update" 1 $?
printf '%s' "$out" | grep -q "ARCHITECTURE.md is missing"; check "second plan still lists the manual items" 0 $?
printf '%s' "$out" | grep -q "Upgrade Record"; check "second plan still asks for the Upgrade Record entry" 0 $?
printf '%s' "$out" | grep -q ".gitignore hides .* the .claude/skills links"; check "second plan still warns that .gitignore hides the installed links" 0 $?
printf '\n## Upgrade Record\n\n- 2026-12-17: AESK %s\n' "$(cd "$work/kit" && git rev-parse --short=7 HEAD)" >>AGENTIC_ENGINEERING.md
out="$(up plan "$p")"
printf '%s' "$out" | grep -q "Upgrade Record"; check "a recorded upgrade is no longer asked for" 1 $?
git commit -qam record
id="$(plan_id "$p")"; up apply "$p" --plan "$id" >/dev/null
check "a second apply changes nothing (idempotent)" 0 "$(is [ -z "$(git status --porcelain)" ])"

up keep "$p" .agents/skills/review-task/SKILL.md >/dev/null; check "keep the project's version" 0 $?
out="$(up plan "$p")"
in_group "$out" "Needs the user" ".agents/skills/review-task/SKILL.md"; check "a kept file is not asked about again" 1 $?
up keep "$p" src/app.js >/dev/null 2>&1; check "keep refuses a file that is not waiting for a decision" 1 $?
git add -A && git commit -qm keep

# A later AESK version changes some files and drops one.
printf '\nNew AESK rule.\n' >>"$work/kit/.agents/roles/spec.md"
printf '\nNew AESK rule.\n' >>"$work/kit/.agents/roles/merge.md"
printf '\nNew AESK rule.\n' >>"$work/kit/.agents/skills/review-task/SKILL.md"
(cd "$work/kit" && git rm -q .agents/roles/release.md && git add -A && git -c user.email=t@example.com -c user.name=t commit -qm later)
printf '\nProject tweak.\n' >>.agents/roles/merge.md && git commit -qam tweak
out="$(up plan "$p")"
in_group "$out" "Will update" ".agents/roles/spec.md"; check "later AESK: unchanged file will be updated" 0 $?
in_group "$out" "Needs the user" ".agents/roles/merge.md"; check "later AESK: file changed here needs a decision" 0 $?
in_group "$out" "Needs the user" ".agents/skills/review-task/SKILL.md"; check "later AESK: kept file changed by AESK is asked again" 0 $?
in_group "$out" "No longer in AESK" ".agents/roles/release.md"; check "later AESK: dropped file is listed, not deleted" 0 $?
id="$(plan_id "$p")"; up apply "$p" --plan "$id" >/dev/null
check "apply never deletes" 0 "$(is [ -f .agents/roles/release.md ])"
grep -q "Project tweak" .agents/roles/merge.md; check "apply keeps the project's change" 0 $?
up take "$p" .agents/roles/merge.md >/dev/null; check "take the AESK version" 0 $?
cmp -s .agents/roles/merge.md "$work/kit/.agents/roles/merge.md"; check "take writes the AESK version" 0 $?
out="$(up plan "$p")"
in_group "$out" "Needs the user" ".agents/roles/merge.md"; check "a taken file is AES-owned again" 1 $?

# --- FillNest-shaped project: never onboarded ---
f="$work/fillnest"; newrepo "$f"
mkdir -p tasks src && printf '# 046 agent plan preview\n' >tasks/046-agent-plan-preview.md && echo x >src/x.js
git add -A && git commit -qm base
out="$(up plan "$f")"
in_group "$out" "Will add" ".agents/skills/start-task/SKILL.md"; check "fresh project: AESK files will be added" 0 $?
printf '%s' "$out" | grep -q "tasks have no Allowed files"; check "fresh project without --hooks: no task warning" 1 $?
printf '%s' "$out" | grep -q "no approval recorded"; check "fresh project without --hooks: no approval warning" 1 $?
printf '%s' "$out" | grep -q ".gitignore hides"; check "no .gitignore: no hidden-paths warning" 1 $?
printf '%s' "$out" | grep -q "Enforcement hooks are not installed"; check "fresh project: hooks are only suggested" 0 $?
id="$(plan_id "$f")"; up apply "$f" --plan "$id" >/dev/null
check "without --hooks, no hooks are installed" 1 "$(is [ -d .claude/hooks ])"
check "fresh project: code and tasks untouched" 0 "$(is [ "$(git status --porcelain -- src tasks)" = "" ])"

[ "$fail" -eq 0 ] && echo "All upgrade checks passed." || echo "Some checks failed."
exit "$fail"
