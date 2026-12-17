#!/usr/bin/env bash
# CI backstop for agents without Claude Code hooks (Codex, Gemini, people).
# Usage: bash .claude/hooks/aes/aes-ci-check.sh tasks/<task-folder or task.md> <base-ref>
# Fails if the task contract is incomplete or not approved by aes-task.sh approve (or changed since), a changed file
# is outside its Allowed files, the task is marked NOT done or paused, or the done command fails. Paths are compared
# relative to the project folder, which may be a subfolder of the repository.
. "$(dirname "$0")/aes-lib.sh"
task="${1%/}"; task="${task#./}"; base="$2"
[ -n "$task" ] && [ -n "$base" ] || { echo "Usage: aes-ci-check.sh tasks/<task-folder or task.md> <base-ref>" >&2; exit 1; }
problem="$(aes_task_problem "$task")"
[ -z "$problem" ] || { printf '%s\n' "$problem" >&2; exit 1; }
allowed="$(aes_allowed "$task")"
done_cmd="$(aes_done_cmd "$task")"

status=0
if [ -z "$(aes_approval "$(aes_task_file "$task")")" ]; then
  echo "$(aes_task_file "$task") has no approval recorded by aes-task.sh approve."; status=1
fi
unapproved="$(aes_scope_unapproved "$task")"
[ -z "$unapproved" ] || { echo "$unapproved"; status=1; }
nd="$(aes_not_done_file "$task")"
[ ! -f "$AES_ROOT/$nd" ] || { echo "$nd exists: an agent stopped without finishing this task."; status=1; }
pf="$(aes_pause_file "$task")"
[ ! -f "$AES_ROOT/$pf" ] || { echo "$pf exists: the task is paused, waiting for the user: $(aes_pause_reason "$task")"; status=1; }
changed="$(git -C "$AES_ROOT" diff --name-only --relative "$base"...HEAD)" || { echo "Cannot diff against $base." >&2; exit 1; }
outside="$(printf '%s\n' "$changed" | while IFS= read -r f; do
  [ -z "$f" ] || aes_path_allowed "$f" "$task" "$allowed" || echo "$f"
done)"
[ -z "$outside" ] || { printf 'Outside Allowed files:\n%s\n' "$outside"; status=1; }
[ -n "$outside" ] || echo "Scope: every changed file is in the Allowed files of $task."

echo "Running done command: $done_cmd"
(cd "$AES_ROOT" && bash -c "$done_cmd") || { echo "Done command failed."; status=1; }
exit "$status"
