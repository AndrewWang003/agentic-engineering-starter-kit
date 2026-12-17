# Agentic Engineering Starter Kit

## Instance Identity

- System: AESK (Agentic Engineering Starter Kit)
- Instance type: Managed project
- Source-kit identity: Status: Recorded at initialization
- Source-kit version or commit: Status: Recorded at initialization

## Local Workflow

- Canonical project rules: `AGENTS.md`
- Canonical local Skills: `.agents/skills/`
- Agent roles for an external orchestrator: `.agents/roles/`
- Canonical templates: `templates/`
- Project state: `PROJECT.md` and `DEVELOPMENT.md`
- Module map: `ARCHITECTURE.md`
- Issue and pull request templates: `.github/`
- Task records: `tasks/`

## Upgrade Policy

Do not synchronize from a source kit automatically. Adopt a later system version only through an approved upgrade: run `tools/aes-upgrade.py plan` from the kit, show the plan, and apply it only after approval (`.agents/skills/start-project/references/upgrade.md`). `.agents/aes-manifest.txt` records which AESK files are unchanged, so later upgrades can update them safely.

## Upgrade Record

- None yet.
