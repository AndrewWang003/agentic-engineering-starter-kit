# Project instructions and context

For status-only edits use just the snapshot guidance. Check instruction size when creating, adopting or upgrading a project or changing instructions or their routes.

## Where information belongs

- Keep identity, collaboration preferences, authority, safety, stop conditions, branch and deployment restrictions, acceptance gates, exceptions and short reading triggers in the active instructions. A link alone cannot enforce a restriction.
- Map scope to `PROJECT.md` and ownership and code conventions to `ARCHITECTURE.md`. Put install, launch, build, tests, observation interface, fixtures, access requirements, relevant Skills and known gaps in `README.md`. Reuse existing equivalents. Point to specific test, device, deployment or roadmap sections when needed. Do not create empty manuals.
- Keep `DEVELOPMENT.md` a snapshot. Measure with `wc -c`. Aim for 2–4 KiB, warn at 8 KiB and propose consolidation above 12 KiB. Preserve current decisions, evidence, risks and next steps. Link earlier work to tasks, releases to the changelog and major decisions to ADRs. Size alone never blocks work on a status file.
- Keep procedures in local Skills and roles. Keep version, tracking and preferences in `AGENTIC_ENGINEERING.md`. Use project-relative paths and name the action that requires each document. Update affected links when moving details.

## Check instruction size

1. Read complete files from disk, including their ends. Before writing, measure the current and proposed UTF-8 bytes with `wc -c` or equivalent. Include filled text, separators, exceptions and any appended sections. After writing, repeat on the result. Report counts and affected directories.
2. New roots must fit **8 KiB** (8,192 bytes). For maintenance aim for 4–8 KiB, warn at 16 KiB and keep each instruction file at or below **24 KiB** (24,576 bytes). Smaller is fine. Hold a proposed result above either applicable cap.
3. Check each affected working directory from the project discovery root, including parent instructions for a subfolder project. Count only the active file per directory. For Codex prefer a nonempty `AGENTS.override.md`, then `AGENTS.md`, then configured fallbacks. Add two bytes between files as a conservative allowance. Check descendant chains separately, never sum siblings. Use **32 KiB** (32,768 bytes) as the combined portability ceiling even with a larger local setting. Respect smaller known limits and check other clients' actual imports. Report unknown loader behaviour.
4. Verify the effective rules still include every hard limit and approved exception, even under overrides. Resolve each required path and section locally. A small file that hides the rules still fails.

## If a check fails

Before an unsafe append or update, hold the affected change and show the size, missing rules and a proposed section-to-file map. Keep existing material intact. Preserve restrictions inline and move only detail through separately authorized project edits. Never silently trim, raise a machine limit or bypass an override. If the written result fails, report it and hold the affected handoff until corrected and rechecked. For a warning alone, report growth and suggest where to put future detail.
