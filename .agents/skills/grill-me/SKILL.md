---
name: grill-me
description: Interview the user in focused rounds to clarify a fuzzy requirement before specification or implementation. Use when the user explicitly asks to grill, grill me, clarify, stress-test, or sharpen an idea, plan, feature, project, or task, especially when no project documentation should be changed. Do not use when the task is already bounded, low-risk, reversible, and independently verifiable.
---

# Grill Me

## Goal

Reach shared understanding of a requirement without writing files, editing code, or starting implementation. This is the default, lightweight interview.

## Procedure

1. Follow `references/interview-rounds.md` for the whole interview, including its alignment summary and boundaries.
2. Summarize the current goal, known facts, constraints, assumptions, working hypotheses, and open decisions.
3. Inspect available files and tools for facts before asking.
4. Ask the decision frontier in rounds until the stop condition holds, then give the alignment summary.

Modify no file in this mode.

## Escalate To Grill Mode

Recommend `grill-mode` when the user asks for it, project terminology or hard-to-reverse decisions should be documented, the requirement spans several systems or repositories, risk or architecture dominates, or this interview cannot produce a reliable next specification.
