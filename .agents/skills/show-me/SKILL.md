---
name: show-me
description: Use when a user asks to make an explanation easier to understand visually, or when a diagram, tree, diff-shaped sketch, or compact structure would reduce cognitive load during planning, specification, implementation, QA planning, or review.
---

# show-me

## Goal

Show the smallest visual structure that explains the current point: when the user asks to see, map, compare, or simplify something, or when a decision, code structure, file responsibility, test strategy, or review finding is clearer as a shape than as prose. Skip it when short text is already clearer.

## Formats

Pick the smallest that works, in Markdown that stays readable as plain text: pseudocode for rules, algorithms, and state changes; call trees for control flow; component trees for UI structure; shallow file trees for module responsibility; Mermaid for data flow, sequence, state, or dependencies; diff-shaped sketches for before and after. Place it next to the point it explains, with brief prose.

Typical uses: decision trees while shaping requirements, scope boundaries in `to-spec`, scenario matrices in `qa-planning-checkpoint`, slice plans and call flow in `start-task`, and before/after or risk maps in `review-task`.

## HTML

Creating, writing, or opening an HTML explanation needs the user's approval first (`AGENTS.md`); product UI, source HTML, test fixtures, and ordinary web pages are not affected. Ask plainly: "This may be clearer as a small HTML visual. May I create and open one?" Keep approved temporary HTML outside the repository unless the user asks to keep it as documentation or evidence.

## Quality Bar

Show only the calls, files, states, options, and boundaries the decision needs; nothing decorative. A visual never adds scope or unconfirmed facts, and marks assumptions and working hypotheses as such.
