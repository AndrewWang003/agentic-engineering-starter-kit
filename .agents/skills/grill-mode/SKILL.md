---
name: grill-mode
description: Use when the user explicitly requests an escalated grill process, or when grill-me cannot safely resolve unclear, high-impact, cross-system, architectural, risky, or documentation-worthy work. Do not use when the task is already bounded, low-risk, reversible, and independently verifiable.
---

# Grill Mode

## Goal

The escalated form of `grill-me`: reach shared understanding before specification, file creation, or implementation, and, only when explicitly authorized, preserve confirmed terminology and consequential decisions in files. Prefer `grill-me` for normal requirement shaping.

## Before The Interview

1. Decide between file-free mode and documentation mode, and state the mode and its boundaries.
2. In a target project, read the relevant `PROJECT.md`, `AGENTS.md`, `CONTEXT.md`, ADRs, task contracts, and nearby code before asking the user to restate anything.
3. Summarize confirmed facts apart from assumptions, working hypotheses, and open decisions.

## Interview

Follow `.agents/skills/grill-me/references/interview-rounds.md`, including its authorization questions, alignment summary, and boundaries. Test vague or conflicting answers against project evidence as well as concrete scenarios. Requests to write documentation, create an ADR, or change mode are authorization questions, never part of a round.

## Documentation Mode

Documentation mode is not permission to write. Before the first write, name the exact files (for example `CONTEXT.md` or `docs/adr/ADR-xxx-title.md`) and wait for explicit approval; change no other file.

- Update `CONTEXT.md` only with canonical terms the user confirmed.
- Offer an ADR only for a decision that is hard to reverse, surprising without its context, and the result of a real tradeoff; write it only after the user confirms both the decision and the write. Include Status, Context, Decision, Consequences, and Alternatives Considered. Keep ADRs rare: never for preferences, temporary plans, or reversible choices.
