# Unknowns-First Workflow

The full version of `unknowns-first-quick-start.md`. Use it only when the Quick Start is not enough for the risk and the user agrees to the extra process. It is a reference for `start-task`, not a separate Skill.

The idea: a stronger agent does not remove unknowns, it amplifies them faster. Before large changes, close the gap between the **map** (prompts, docs, task contract, examples, constraints) and the **territory** (the real code, data, legacy behaviour, dependencies, environment, users, and business rules).

## When To Use

New features, cross-module refactors, unfamiliar code, vague requirements, long autonomous runs, data migrations, changes to existing business logic, UI or product work the user cannot describe precisely, and anything costly to redo. Skip it for typos, formatting, an already located fix, deterministic commands, static text, or a complete specification of a small, reversible, easily verified change.

## Four Kinds Of Unknown

| Kind | Example | Handling |
| --- | --- | --- |
| Known knowns | "must not break the public API" | Write into the contract as constraints and acceptance criteria |
| Known unknowns | queue or synchronous? keep data how long? | Investigate, compare options, ask the user; settle high-impact ones before implementing |
| Unknown knowns | "I'll know it when I see it", unwritten team habits | Cheap contrasting prototypes, references, and feedback |
| Unknown unknowns | legacy data formats, hidden compatibility code, undocumented API limits, a field an outside system depends on | Blind spot pass: search code, tests, docs, and history; check dependencies; run minimal experiments; look for counterexamples |

## Stages

1. **Current understanding.** Goal, current state, known constraints, assumptions, missing information, expected deliverables. Never state an assumption as fact or claim to understand the architecture before inspecting the code; keep what the user said apart from what you inferred.
2. **Blind spot pass.** Inspect the structure, modules, tests, data model, configuration, APIs, permissions, migrations, Git history, task records, dependencies, and production constraints that apply. Report only unknowns whose answer would change architecture, scope, data, risk, or acceptance, each tied to concrete code, data, or a dependency: `| Blind spot | Why it matters | Possible impact | Proposed action | Risk |`. Order: data corruption, architecture, security or permissions, core user flow, large rework, cost, acceptance definition.
3. **Reverse interview.** Ask the high-impact decisions, one topic at a time, in the round format of `.agents/skills/grill-me/references/interview-rounds.md`: why it matters, options with consequences, and your recommendation. Never ask what the code, existing style, or a test can answer, or about names and formatting.
4. **Prototype probes**, when the user cannot describe the result ("I'll know it when I see it", "several directions could work"): three or four cheap, clearly different directions (static HTML only with approval, simplified pages, flow sketches, data structure drafts, API or CLI examples, pseudocode), each with its idea, strengths, and risks, then ask which is closest, what is wrong, and whether to combine. Differences must be substantive, not colour or naming.
5. **References.** Prefer dense references (existing code, similar features, screenshots, data samples, tests, API responses, recordings, earlier projects, open-source implementations) over abstract description. Record useful patterns, incompatible elements (branding, copy, incompatible dependencies, legacy debt, unclear licences, conflicting design), and how to adapt.
6. **Implementation plan.** Goal; scope in and out; current system understanding; resolved unknowns; remaining assumptions; decisions for the user, placed first; proposed architecture; files and components; steps; validation; rollback; risks. The user decides architecture, data model, permissions, external interfaces, UX direction, irreversible changes, notable cost, and scope; the agent decides file layout, local structure, formatting, extra tests, naming, and small reversible details.
7. **Plan gate.** Do not start high-risk work while the goal, core data structures, an irreversible migration, permission boundaries, a key dependency, acceptance criteria, or a scope conflict is unresolved. The plan passes when the goal is clear, key unknowns are handled, remaining assumptions are recorded, risk is acceptable, validation is executable, rollback exists, and scope is reasonable.
8. **Implement**: smallest change; no scope creep; keep existing behaviour unless the task changes it; test after each verifiable step; warnings are not success; never bypass a failing test or delete unknown code to pass one; hide no open problem; stay consistent with the contract.
9. **Deviation log.** In the task folder, record each deviation that affects plan, architecture, risk, scope, or validation (not every small step): original plan, new finding, decision, reason, impact, risk level, and whether it needs human review.
   - Low (reversible, local, no change to goal, data, or public interface): record and continue.
   - Medium (several modules, internal interfaces, a new dependency, more maintenance or harder validation): take the smallest reversible option, record it, and highlight it in the report; ask when the options differ materially.
   - High (data migration or deletion, permissions or security, public API, core architecture, notable cost, scope growth, broken compatibility, no rollback, conflict with the user's goal): stop that work and report the finding, impact, and options. Autonomy never justifies crossing this line.
10. **Validate by risk**, not with one generic command: static (format, types, lint, schema, config), unit (core functions, boundaries, errors), integration (modules, database, API, queues, services), behaviour (user flows, UI, CLI, real input and output, regressions), and risk (permissions, security, consistency, concurrency, performance, rollback). Report each as verified, partly verified, not verified, or not verifiable; never report a check that did not run as passed.
11. **Report**: what changed and why, differences from the plan, files, validation, remaining risks and assumptions, rollback, and next steps. The `review-task` report holds this.
12. **Understanding check.** Ask the user a few questions about the core problem, data flow, key choices, the assumption that would break the result, the riskiest part, rollback, and what is unverified. It is not trivia about function names. If they cannot answer, explain again with a diagram, an example, or pointers to the code.

## Common Failures

- A generic blind spot list unrelated to the actual project.
- Interviewing the user about every detail instead of deciding reversible ones.
- A long plan that cannot answer: what changes where, why, how it is verified, and how to recover.
- A deviation log that records every step and buries the important ones.
- Crossing a high-risk line to avoid interrupting the user.
- Treating passing tests as success without checking user behaviour and the contract.

## One-Line Invocation

"Use the unknowns-first workflow for this task: understand it and scan for blind spots, settle high-impact unknowns, show a plan before implementing, log deviations by risk, then validate and check that I understand the change. Do not start by writing code."
