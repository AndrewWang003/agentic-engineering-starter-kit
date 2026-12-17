#!/usr/bin/env bash
# Add the AES hook entries to .claude/settings.json without removing or changing anything already there.
# Run from the project root after copying this folder to .claude/hooks/. Running it twice changes nothing.
set -e
root="$(pwd)"
settings="$root/.claude/settings.json"
fragment="$(dirname "$0")/settings.hooks.json"
[ -f "$fragment" ] || { echo "Cannot find settings.hooks.json." >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "python3 is required to merge settings safely; merge $fragment by hand." >&2; exit 1; }
mkdir -p "$root/.claude"
python3 - "$settings" "$fragment" <<'PY'
import json, os, sys
path, frag = sys.argv[1], sys.argv[2]
cur = {}
if os.path.exists(path):
    with open(path) as f:
        cur = json.load(f)
with open(frag) as f:
    add = json.load(f)["hooks"]
hooks = cur.setdefault("hooks", {})
changed = []
for event, groups in add.items():
    have = hooks.setdefault(event, [])
    existing = {h.get("command") for g in have for h in g.get("hooks", [])}
    for g in groups:
        if all(h.get("command") in existing for h in g["hooks"]):
            continue
        have.append(g)
        changed.append(event)
with open(path, "w") as f:
    json.dump(cur, f, indent=2)
    f.write("\n")
print("Added AES hooks for: " + ", ".join(changed) if changed else "AES hooks were already installed; nothing changed.")
PY
chmod +x "$(dirname "$0")"/*.sh
