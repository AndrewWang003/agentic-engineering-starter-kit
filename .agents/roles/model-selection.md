# Model selection for Orca Main

Use the project's `AGENTIC_ENGINEERING.md` preferences. In the source kit use `templates/AGENTIC_ENGINEERING.template.md` for defaults. Only the user may add agents through Main. Missing preferences require clarification before dispatch. A planning request never starts work or changes Main's own model.

1. Check the installed guide and execution host with `orca agent installed` and `orca agent models --agent <id> --json`. Filter by allowlist, actual access, confidentiality, capability, risk and review independence. Prefer another qualified family for independent review.
2. Apply project preferences among qualified choices. Confirm the free or subscription path. Catalogs do not establish billing or quota. Report unknown allowance. Never switch accounts, paid APIs or fast tiers automatically.
3. Choose supported effort. Use **low** for mechanical edits, **medium** for routine work, **high** for cross-component reasoning or consequential review, **xhigh** for exceptional complexity. Explain escalation. Special modes require explicit selection.
4. Summarize counts and exceptions. Attach one row per task and reviewer with reason, agent, exact model ID, effort and permitted fallback. Respect Orca's user-named model requirement. Include explicit selection of IDs, efforts and fallbacks in Main's single decision where needed. Follow stricter installed rules.
5. Recheck before launching with `--agent`, `--model` and `--effort`. Use only approved, eligible fallbacks. Recheck reviewer independence after substitution. Otherwise pause for the replacement decision. Follow Orca recovery after failed starts. Never duplicate live work.
6. Report requested versus observed settings, fallback reasons and rework. Mark unconfirmed values unknown. Never infer effort from a numeric runtime value.

Apply temporary overrides only to the named task, batch or period. Revert to project preferences when it ends. Persist ongoing changes only with edit rights in project preferences. Disclose session-only limits. Reassess queued work without silently replacing approved assignments or interrupting running workers.
