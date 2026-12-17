#!/usr/bin/env bash
# Add or remove the AESK hook entries in .claude/settings.json. Run from the project root, with this folder
# copied to .claude/hooks/aes/.
#   bash .claude/hooks/aes/aes-install.sh              add the entries; keeps every other key and hook
#   bash .claude/hooks/aes/aes-install.sh --uninstall  remove only the AESK entries
# AESK entries are the hook commands that run a script in .claude/hooks/aes/. Running either twice changes nothing.
set -e
root="$(pwd)"
settings="$root/.claude/settings.json"
fragment="$(cd "$(dirname "$0")" && pwd)/aes-settings.json"
mode="${1:-install}"
case "$mode" in install | --uninstall) ;; *) echo "Usage: aes-install.sh [--uninstall]" >&2; exit 1 ;; esac
[ -f "$fragment" ] || { echo "Cannot find aes-settings.json." >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "python3 is required to edit settings safely; edit .claude/settings.json by hand." >&2; exit 1; }
if [ "$mode" = "--uninstall" ] && [ ! -f "$settings" ]; then echo "No .claude/settings.json; nothing to remove."; exit 0; fi
mkdir -p "$root/.claude"
python3 - "$settings" "$fragment" "$mode" <<'PY'
import json, os, sys
path, frag, mode = sys.argv[1:4]
MARK = "/.claude/hooks/aes/"
cur = {}
if os.path.exists(path):
    with open(path) as f:
        cur = json.load(f)
if not isinstance(cur, dict) or not isinstance(cur.get("hooks", {}), dict):
    sys.exit("Unexpected shape in .claude/settings.json; nothing changed. Edit it by hand.")
hooks = cur.get("hooks", {})
changed = []
if mode == "--uninstall":
    for event in list(hooks):
        kept = []
        for g in hooks[event]:
            hs = [h for h in g.get("hooks", []) if MARK not in str(h.get("command", ""))]
            if len(hs) != len(g.get("hooks", [])):
                changed.append(event)
                if not hs:
                    continue
                g = dict(g, hooks=hs)
            kept.append(g)
        if kept:
            hooks[event] = kept
        elif event in changed:
            del hooks[event]
    if "hooks" in cur and not hooks:
        del cur["hooks"]
else:
    with open(frag) as f:
        add = json.load(f)["hooks"]
    cur["hooks"] = hooks
    for event, groups in add.items():
        have = hooks.setdefault(event, [])
        existing = {h.get("command") for g in have for h in g.get("hooks", [])}
        for g in groups:
            if all(h.get("command") in existing for h in g["hooks"]):
                continue
            have.append(g)
            changed.append(event)
if changed:
    with open(path, "w") as f:
        json.dump(cur, f, indent=2)
        f.write("\n")
verb = "Removed" if mode == "--uninstall" else "Added"
print(verb + " AESK hooks for: " + ", ".join(sorted(set(changed))) if changed else "Nothing to change.")
PY
[ "$mode" = "--uninstall" ] || chmod +x "$(dirname "$0")"/*.sh
