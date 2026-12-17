#!/usr/bin/env bash
# CI backstop for agents without Claude Code hooks (Codex, Gemini, people).
# Usage: bash .claude/hooks/ci-check.sh tasks/<task-folder> <base-ref>
# Fails if a changed file is outside the task's Allowed files, the task has NOT-DONE.md, or the done command fails.
. "$(dirname "$0")/aes-lib.sh"
task="${1%/}"; base="$2"
[ -n "$task" ] && [ -n "$base" ] || { echo "Usage: ci-check.sh tasks/<task-folder> <base-ref>" >&2; exit 1; }
[ -f "$AES_ROOT/$task/TASK.md" ] || { echo "No TASK.md in $task." >&2; exit 1; }
allowed="$(aes_allowed "$task")"
done_cmd="$(aes_done_cmd "$task")"
[ -n "$allowed" ] || { echo "$task/TASK.md lists no Allowed files." >&2; exit 1; }
[ -n "$done_cmd" ] || { echo "$task/TASK.md has no done command." >&2; exit 1; }

status=0
[ ! -f "$AES_ROOT/$task/NOT-DONE.md" ] || { echo "$task/NOT-DONE.md exists: an agent stopped without finishing this task."; status=1; }
changed="$(git -C "$AES_ROOT" diff --name-only "$base"...HEAD)" || { echo "Cannot diff against $base." >&2; exit 1; }
outside="$(printf '%s\n' "$changed" | while IFS= read -r f; do
  [ -z "$f" ] || aes_path_allowed "$f" "$task" "$allowed" || echo "$f"
done)"
[ -z "$outside" ] || { printf 'Outside Allowed files:\n%s\n' "$outside"; status=1; }
[ "$status" -eq 0 ] && echo "Scope: every changed file is in the Allowed files of $task."

echo "Running done command: $done_cmd"
(cd "$AES_ROOT" && bash -c "$done_cmd") || { echo "Done command failed."; status=1; }
exit "$status"
