#!/usr/bin/env python3
"""Bring a managed project's AES-owned files up to this kit's current commit, safely.

Run it from anywhere; it reads the kit it lives in and only the project folder you name.

  python3 tools/aes-upgrade.py plan  <project> [--from <commit>] [--hooks]
  python3 tools/aes-upgrade.py apply <project> --plan <id> [--from <commit>] [--hooks]
  python3 tools/aes-upgrade.py keep  <project> <path>... [--from <commit>] [--hooks]
  python3 tools/aes-upgrade.py take  <project> <path>... [--from <commit>] [--hooks]

plan   Read only. Lists what apply would add or update, and every file that needs the user's decision.
apply  Writes only what the approved plan listed: missing AESK files, AESK files unchanged since AESK
       installed them, missing .claude/skills links, and (with --hooks) the AESK hook entries. Then records
       .agents/aes-manifest.txt. Refuses if anything changed since the plan. Running it again changes nothing.
keep   For listed decisions: the project keeps its own version; the next plan asks again only if AESK changes it.
take   For listed decisions: replace the project's version with the current AESK version.

--from <commit>  For a project onboarded before manifests existed: treat files identical to that AESK commit
                 (usually the one AGENTIC_ENGINEERING.md records) as unchanged AESK files.
--hooks          Include the Claude Code enforcement hooks even if the project does not have them yet.

The tool never deletes a file and never writes project-owned files (AGENTS.md, CLAUDE.md, PROJECT.md,
DEVELOPMENT.md, ARCHITECTURE.md, AGENTIC_ENGINEERING.md, code, tasks, memory); it lists suggestions for them.
Files are compared by Git blob hash, so only identical content counts as unchanged.
"""
import hashlib
import os
import re
import subprocess
import sys

KIT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = ".agents/aes-manifest.txt"
HOOKS_DIR = ".claude/hooks/aes/"
WORKFLOW = ".github/workflows/aes-task-check.yml"


def git(*args, cwd=KIT, check=True):
    r = subprocess.run(["git"] + list(args), cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if check and r.returncode != 0:
        sys.exit("git %s failed: %s" % (" ".join(args), r.stderr.decode().strip()))
    return r.stdout if r.returncode == 0 else None


def blob_hash(data):
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()


def file_hash(path):
    if os.path.islink(path) or not os.path.isfile(path):
        return None if not os.path.lexists(path) else "not-a-file"
    with open(path, "rb") as f:
        return blob_hash(f.read())


def kit_tree(commit):
    """{kit path: (blob hash, executable)} for regular files at a commit."""
    out = {}
    for entry in git("ls-tree", "-r", "-z", commit).split(b"\0"):
        if not entry:
            continue
        meta, path = entry.split(b"\t", 1)
        mode, kind, sha = meta.split()
        if kind == b"blob" and mode in (b"100644", b"100755"):
            out[path.decode()] = (sha.decode(), mode == b"100755")
    return out


def dest_paths(kit_path):
    """Where a kit file lives in a managed project. A kit file can map to more than one place."""
    p = kit_path
    if p.startswith(".agents/skills/") or p.startswith(".agents/roles/"):
        return [p]
    if not p.startswith("templates/"):
        return []
    out = [p]
    if p.startswith("templates/claude/hooks/"):
        out.append(".claude/hooks/" + p[len("templates/claude/hooks/"):])
    elif p.startswith("templates/github/ISSUE_TEMPLATE/") or p == "templates/github/pull_request_template.md":
        out.append(".github/" + p[len("templates/github/"):])
    elif p == "templates/github/workflows/aes-task-check.yml":
        out.append(WORKFLOW)
    return out


def mapping(tree):
    """{project path: (kit hash, executable)}."""
    out = {}
    for kp, val in tree.items():
        for d in dest_paths(kp):
            out[d] = val
    return out


def read_manifest(dest):
    entries, version = {}, None
    path = os.path.join(dest, MANIFEST)
    if not os.path.exists(path):
        return entries, version
    with open(path) as f:
        for line in f:
            parts = line.rstrip("\n").split("\t")
            if parts[0] == "version" and len(parts) == 2:
                version = parts[1]
            elif parts[0] in ("aes", "keep") and len(parts) == 3:
                entries[parts[2]] = (parts[0], parts[1])
    return entries, version


def write_manifest(dest, entries, version):
    url = (git("config", "--get", "remote.origin.url", check=False) or b"").decode().strip()
    url = re.sub(r"//[^/@]*@", "//", url) or "local"
    lines = [
        "# AESK manifest: the AES-owned files of this project and the AESK version each was checked against.",
        "# Written by tools/aes-upgrade.py in the AESK kit; do not edit by hand.",
        "# aes  = identical to AESK at that blob hash.  keep = the project keeps its own version;",
        "#        AESK was at that blob hash when the user decided.",
        "kit\t" + url,
        "version\t" + version,
    ]
    for p in sorted(entries):
        kind, h = entries[p]
        lines.append("%s\t%s\t%s" % (kind, h, p))
    path = os.path.join(dest, MANIFEST)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write("\n".join(lines) + "\n")


def recorded_commit(dest):
    path = os.path.join(dest, "AGENTIC_ENGINEERING.md")
    if not os.path.exists(path):
        return None
    with open(path, errors="replace") as f:
        for line in f:
            if "version or commit" in line.lower():
                m = re.search(r"\b([0-9a-f]{7,40})\b", line)
                return m.group(1) if m else None
    return None


def settings_has_aes(dest):
    path = os.path.join(dest, ".claude/settings.json")
    if not os.path.exists(path):
        return False
    with open(path) as f:
        return "/.claude/hooks/aes/aes-" in f.read()


def build(dest, opts):
    head = git("rev-parse", "HEAD").decode().strip()
    cur = mapping(kit_tree(head))
    old = {}
    if opts["from"]:
        old_commit = git("rev-parse", "--verify", opts["from"] + "^{commit}").decode().strip()
        old = mapping(kit_tree(old_commit))
    man, man_version = read_manifest(dest)

    hooks_on = opts["hooks"] or os.path.isdir(os.path.join(dest, HOOKS_DIR)) or any(
        p.startswith(HOOKS_DIR) for p in man)
    items = []  # (status, path, kit hash, project hash, note)

    for p in sorted(cur):
        if p.startswith(".claude/hooks/") and not p.startswith(HOOKS_DIR):
            continue
        if p.startswith(HOOKS_DIR) and not hooks_on:
            continue
        if p == WORKFLOW and not os.path.lexists(os.path.join(dest, p)) and p not in man:
            continue
        k = cur[p][0]
        d = file_hash(os.path.join(dest, p))
        m = man.get(p)
        o = old.get(p, (None,))[0]
        if d == "not-a-file":
            items.append(("ask", p, k, d, "exists but is not a regular file"))
        elif d is None:
            if m and m[0] == "keep" and m[1] == k:
                items.append(("kept", p, k, d, "removed by the project; AESK has not changed it since"))
            elif m:
                items.append(("ask", p, k, d, "AESK installed it, but it is missing here"))
            else:
                items.append(("add", p, k, d, ""))
        elif d == k:
            items.append(("same", p, k, d, ""))
        elif m and m[0] == "aes":
            if d == m[1]:
                items.append(("update", p, k, d, "unchanged here since AESK installed it"))
            else:
                items.append(("ask", p, k, d, "changed here since AESK installed it"))
        elif m and m[0] == "keep":
            if m[1] == k:
                items.append(("kept", p, k, d, "the project keeps its own version"))
            else:
                items.append(("ask", p, k, d, "the project kept its own version, and AESK has changed it since"))
        elif o and d == o:
            items.append(("update", p, k, d, "identical to AESK " + opts["from"]))
        elif o:
            items.append(("ask", p, k, d, "differs from AESK %s and from current AESK" % opts["from"]))
        else:
            items.append(("ask", p, k, d, "no record of where it came from"))

    for p in sorted(set(man) | set(old)):
        if p in cur:
            continue
        d = file_hash(os.path.join(dest, p))
        if d is None:
            continue
        m = man.get(p)
        if (m and m[0] == "aes" and d == m[1]) or (p in old and d == old[p][0]):
            items.append(("removed", p, "", d, "AESK no longer ships it; unchanged here, so it can be deleted"))
        elif m:
            items.append(("removed", p, "", d, "AESK no longer ships it, and it was changed here"))

    skills = sorted({p.split("/")[2] for p in cur if p.startswith(".agents/skills/") and p.count("/") >= 3})
    links_root = os.path.join(dest, ".claude/skills")
    if not os.path.islink(links_root):
        for name in skills:
            lp = os.path.join(links_root, name)
            want = os.path.realpath(os.path.join(dest, ".agents/skills", name))
            if not os.path.lexists(lp):
                items.append(("link", ".claude/skills/" + name, "", None, ""))
            elif os.path.realpath(lp) != want:
                items.append(("ask", ".claude/skills/" + name, "", "", "is not a link to .agents/skills/" + name))

    if hooks_on and not settings_has_aes(dest):
        items.append(("settings", ".claude/settings.json", "", None, "add the AESK hook entries"))

    key = "kit %s\nfrom %s\nhooks %s\n" % (head, opts["from"], hooks_on)
    key += "".join("%s\t%s\t%s\t%s\n" % (s, p, k, d) for s, p, k, d, _ in items)
    plan_id = hashlib.sha1(key.encode()).hexdigest()[:12]
    return {"head": head, "cur": cur, "man": man, "man_version": man_version, "items": items,
            "id": plan_id, "hooks_on": hooks_on}


ALLOWED_RE = re.compile(r"^- Allowed files( \([^)]*\))?:\s*$")
# The approval line only aes-task.sh approve writes; older tasks carry it on their Execution line.
APPROVED_RE = re.compile(r"^- (Approved: by|Execution: Authorized by) .* \(aes-task\.sh approve\)$", re.M)
ACCEPTED_RE = re.compile(r"^- Acceptance: Accepted", re.M)
DONE_RE = re.compile(r"^- Done command( \([^)]*\))?: `[^`]+`\s*$")


def task_fields(text):
    """Return (has Allowed files, has Done command), read the same way the hooks read them."""
    allowed, done, inlist, listed = False, False, False, False
    for line in text.splitlines():
        if not listed and ALLOWED_RE.match(line):
            inlist = listed = True
            continue
        if inlist:
            m = re.match(r"^\s+- (.*)$", line)
            if m:
                v = m.group(1).replace("`", "").strip()
                if v and not v.startswith("Status:"):
                    allowed = True
                continue
            inlist = False
        if not done and DONE_RE.match(line):
            v = line[line.index(": `") + 3:].rstrip().rstrip("`")
            done = not v.startswith("Status:")
    return allowed, done


def task_contracts(dest):
    """Task contracts the hooks could make active: tasks/*.md and tasks/*/TASK.md."""
    root = os.path.join(dest, "tasks")
    out = []
    if not os.path.isdir(root):
        return out
    for name in sorted(os.listdir(root)):
        full = os.path.join(root, name)
        if os.path.isdir(full) and os.path.isfile(os.path.join(full, "TASK.md")):
            out.append(os.path.join("tasks", name, "TASK.md"))
        elif (os.path.isfile(full) and name.endswith(".md") and not name.endswith("NOT-DONE.md")
              and not name.endswith("PAUSED.md") and not name.endswith("-review.md")
              and name.upper() not in ("README.MD", "REVIEW.MD")):
            out.append(os.path.join("tasks", name))
    return out


def ignored_paths(dest, paths):
    if not paths or git("rev-parse", "--is-inside-work-tree", cwd=dest, check=False) is None:
        return []
    out = git("check-ignore", "--", *paths, cwd=dest, check=False) or b""
    return out.decode().splitlines()


def warnings(dest, state):
    out = []
    # AESK paths this checkout has or apply would write: if .gitignore hides them, only this checkout has them.
    paths = [p for s, p, _, _, _ in state["items"] if s in ("add", "update", "same", "link")]
    for name in sorted({p.split("/")[2] for p in state["cur"] if p.startswith(".agents/skills/") and p.count("/") >= 3}):
        if os.path.islink(os.path.join(dest, ".claude/skills", name)):
            paths.append(".claude/skills/" + name)
    if state["hooks_on"]:
        paths.append(".claude/settings.json")
    paths.append(MANIFEST)
    hidden = ignored_paths(dest, sorted(set(paths)))
    if hidden:
        links = [p for p in hidden if p.startswith(".claude/skills/")]
        rest = [p for p in hidden if not p.startswith(".claude/skills/")]
        shown = rest + (["the .claude/skills links (%d)" % len(links)] if links else [])
        out.append("The project's .gitignore hides %d AESK paths (new or already installed), so they exist only in "
                   "this checkout; other worktrees, clones and cloud sessions will not have them: %s."
                   % (len(hidden), ", ".join(shown)))
    if state["hooks_on"]:
        tasks = task_contracts(dest)
        texts = {t: open(os.path.join(dest, t), errors="replace").read() for t in tasks}
        missing = [t for t in tasks if not all(task_fields(texts[t]))]
        if missing:
            out.append("%d of %d tasks have no Allowed files or no Done command. Once the AESK hooks are committed, "
                       "every session, worktree and cloud session blocks source edits until the active task has both. "
                       "First: %s." % (len(missing), len(tasks), ", ".join(missing[:3])))
        unapproved = [t for t in tasks if t not in missing
                      and not APPROVED_RE.search(texts[t]) and not ACCEPTED_RE.search(texts[t])]
        if unapproved:
            out.append("%d of %d tasks have Allowed files and a Done command but no approval recorded by "
                       "aes-task.sh approve. With these hooks, aes-task.sh set refuses them until the user runs "
                       "approve in their own terminal (one command can list several tasks); a task that is already "
                       "active keeps working. First: %s." % (len(unapproved), len(tasks), ", ".join(unapproved[:3])))
    github = [p for s, p, _, _, _ in state["items"] if s == "add" and p.startswith(".github/")]
    if github:
        out.append("%d new files under .github/ are visible to anyone who can see the repository on GitHub "
                   "(issue and pull request forms): %s." % (len(github), ", ".join(github)))
    return out


def suggestions(dest, state):
    out = []

    def has(path, text=None):
        full = os.path.join(dest, path)
        if not os.path.exists(full):
            return False
        if text is None:
            return True
        with open(full, errors="replace") as f:
            return text in f.read()

    if not has("AGENTS.md"):
        out.append("AGENTS.md is missing: create it from templates/AGENTS.template.md.")
    elif not has("AGENTS.md", "## Precedence"):
        out.append("AGENTS.md has no '## Precedence' section: append it from templates/AGENTS.template.md.")
    if not has("CLAUDE.md"):
        out.append("CLAUDE.md is missing: create it with only '@AGENTS.md'.")
    elif not has("CLAUDE.md", "@AGENTS.md"):
        out.append("CLAUDE.md does not import AGENTS.md: add '@AGENTS.md' as its first line.")
    for doc in ("PROJECT.md", "ARCHITECTURE.md", "DEVELOPMENT.md"):
        if not has(doc):
            out.append("%s is missing: create it from templates/%s, or point to an existing equivalent from AGENTS.md."
                       % (doc, doc.replace(".md", ".template.md")))
    if not state["hooks_on"]:
        out.append("Enforcement hooks are not installed. Rerun with --hooks to include them. Once installed, "
                   "edits outside an active task's Allowed files are blocked, so tasks need Allowed files and a done command.")
    if not has("AGENTIC_ENGINEERING.md", state["head"][:7]):
        out.append("Add an entry to the Upgrade Record in AGENTIC_ENGINEERING.md: date, AESK commit "
                   + state["head"][:7] + ", and what was added, updated, kept, or taken.")
    return out


def print_suggestions(dest, state):
    todo = suggestions(dest, state)
    print("\nProject files, never written by this tool (still to do by hand):")
    for t in todo:
        print("  - " + t)
    if not todo:
        print("  - None.")


def dirty_paths(dest, paths):
    if git("rev-parse", "--is-inside-work-tree", cwd=dest, check=False) is None:
        return []
    out = git("status", "--porcelain", "--untracked-files=all", "--", *paths, cwd=dest, check=False) or b""
    return [line[3:] for line in out.decode().splitlines()]


def show(state, dest, opts):
    labels = [
        ("add", "Will add (missing here)"),
        ("update", "Will update (unchanged here, so the new AESK version replaces it)"),
        ("link", "Will add a .claude/skills link"),
        ("settings", "Will add the AESK hook entries to .claude/settings.json (other entries stay)"),
        ("ask", "Needs the user's decision: keep the project's version or take AESK's (never changed by apply)"),
        ("removed", "No longer in AESK (never deleted by this tool; the user decides)"),
    ]
    items = state["items"]
    print("AESK upgrade plan for %s" % dest)
    installed = state["man_version"][:7] if state["man_version"] else "unknown (no manifest)"
    print("Current AESK: %s   Installed AESK: %s" % (state["head"][:7], installed))
    if not state["man"] and not opts["from"]:
        rec = recorded_commit(dest)
        if rec:
            print("AGENTIC_ENGINEERING.md records AESK %s. Rerun with --from %s so files unchanged since then count "
                  "as unchanged instead of unknown." % (rec, rec))
    for status, label in labels:
        group = [i for i in items if i[0] == status]
        if not group:
            continue
        print("\n%s (%d):" % (label, len(group)))
        for _, p, _, _, note in group:
            print("  %s%s" % (p, "  (" + note + ")" if note and status in ("ask", "removed") else ""))
    same = sum(1 for i in items if i[0] == "same")
    kept = sum(1 for i in items if i[0] == "kept")
    print("\nAlready current: %d files. Kept as the project's own: %d files." % (same, kept))
    warn = warnings(dest, state)
    if warn:
        print("\nWarnings (read before approving):")
        for w in warn:
            print("  - " + w)
    print_suggestions(dest, state)
    updates = [p for s, p, _, _, _ in items if s == "update"]
    blocked = dirty_paths(dest, updates) if updates else []
    if blocked:
        print("\nApply will refuse until these uncommitted changes are committed or reverted: " + ", ".join(blocked))
    flags = (" --from " + opts["from"] if opts["from"] else "") + (" --hooks" if opts["hooks"] else "")
    print("\nPlan id: %s" % state["id"])
    print("After the user approves this plan: python3 %s apply %s --plan %s%s"
          % (os.path.join(KIT, "tools/aes-upgrade.py"), dest, state["id"], flags))


def write_kit_file(dest, p, kit_hash, executable):
    full = os.path.join(dest, p)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    data = git("cat-file", "blob", kit_hash)
    with open(full, "wb") as f:
        f.write(data)
    if executable:
        os.chmod(full, os.stat(full).st_mode | 0o111)


def new_manifest(state, decisions=None):
    decisions = decisions or {}
    man, cur, out = state["man"], state["cur"], {}
    for s, p, k, d, _ in state["items"]:
        if p in decisions:
            if decisions[p]:
                out[p] = decisions[p]
        elif s in ("add", "update", "same"):
            out[p] = ("aes", k)
        elif p in man and s in ("kept", "ask", "removed"):
            out[p] = man[p]
    return out


def apply(dest, state, opts):
    if opts["plan"] != state["id"]:
        sys.exit("Refused: the plan changed since it was approved (plan id is now %s). Run plan again and show "
                 "the user the new plan." % state["id"])
    updates = [p for s, p, _, _, _ in state["items"] if s == "update"]
    blocked = dirty_paths(dest, updates) if updates else []
    if blocked:
        sys.exit("Refused: uncommitted changes in " + ", ".join(blocked) + ". Commit or revert them first.")
    done = {"add": 0, "update": 0, "link": 0}
    for s, p, k, _, _ in state["items"]:
        if s in ("add", "update"):
            write_kit_file(dest, p, k, state["cur"][p][1])
            done[s] += 1
    for s, p, _, _, _ in state["items"]:
        if s == "link":
            full = os.path.join(dest, p)
            if not os.path.lexists(full):
                os.makedirs(os.path.dirname(full), exist_ok=True)
                os.symlink(os.path.join("../../.agents/skills", os.path.basename(p)), full)
                done["link"] += 1
    if any(s == "settings" for s, _, _, _, _ in state["items"]):
        r = subprocess.run(["bash", HOOKS_DIR + "aes-install.sh"], cwd=dest)
        if r.returncode != 0:
            sys.exit("The AESK hook entries could not be added; files were written, manifest not recorded.")
    write_manifest(dest, new_manifest(state), state["head"])
    asks = [p for s, p, _, _, _ in state["items"] if s in ("ask", "removed")]
    print("Added %d files, updated %d, added %d links. Recorded %s at AESK %s."
          % (done["add"], done["update"], done["link"], MANIFEST, state["head"][:7]))
    if asks:
        print("Still waiting for the user's decision (%d): %s" % (len(asks), ", ".join(asks)))
    print_suggestions(dest, state)


def decide(dest, state, paths, how):
    if not state["man_version"]:
        sys.exit("Refused: no manifest yet. Run plan and apply first.")
    status = {p: s for s, p, _, _, _ in state["items"]}
    bad = [p for p in paths if status.get(p) not in ("ask", "removed")]
    if bad:
        sys.exit("Refused: not waiting for a decision: " + ", ".join(bad))
    decisions = {}
    for p in paths:
        if status[p] == "removed":
            if how == "take":
                sys.exit("Refused: %s is no longer in AESK; delete it by hand if the user wants it gone." % p)
            decisions[p] = None  # the project owns it from now on
            continue
        if p.startswith(".claude/skills/"):
            sys.exit("Refused: %s is a link; fix it by hand." % p)
        k, executable = state["cur"][p]
        if how == "take":
            write_kit_file(dest, p, k, executable)
            decisions[p] = ("aes", k)
        else:
            decisions[p] = ("keep", k)
    write_manifest(dest, new_manifest(state, decisions), state["man_version"])
    print("%s: %s" % ("Took the AESK version of" if how == "take" else "The project keeps its own", ", ".join(paths)))


def main(argv):
    if len(argv) < 2 or argv[0] not in ("plan", "apply", "keep", "take"):
        sys.exit(__doc__)
    cmd, dest = argv[0], os.path.abspath(argv[1])
    opts = {"from": None, "hooks": False, "plan": None}
    paths, rest = [], argv[2:]
    while rest:
        a = rest.pop(0)
        if a in ("--from", "--plan"):
            if not rest:
                sys.exit("%s needs a value." % a)
            opts[a[2:]] = rest.pop(0)
        elif a == "--hooks":
            opts["hooks"] = True
        elif a.startswith("--"):
            sys.exit("Unknown option " + a)
        else:
            paths.append(a.rstrip("/"))
    if not os.path.isdir(dest):
        sys.exit("No such project folder: " + dest)
    if os.path.realpath(dest) == os.path.realpath(KIT):
        sys.exit("Refused: the project is the AESK kit itself.")
    state = build(dest, opts)
    if cmd == "plan":
        show(state, dest, opts)
    elif cmd == "apply":
        if not opts["plan"]:
            sys.exit("apply needs --plan <id> from an approved plan.")
        apply(dest, state, opts)
    else:
        if not paths:
            sys.exit(cmd + " needs at least one path from the plan.")
        decide(dest, state, paths, cmd)


if __name__ == "__main__":
    main(sys.argv[1:])
