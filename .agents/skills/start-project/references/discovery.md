# Discovery Controls

Read once discovery in `start-project` starts.

## Demo Decision

Mention a Demo only when a visual or interactive prototype could materially reduce uncertainty or expensive rework: unclear interaction, competing product directions, costly backend work, or a flow the user must experience before committing. Then recommend whether to build one and let the user decide, recording the question it answers; whether it is visual, interactive, or a technical spike; fake, sample, or real data; throwaway or an approved production seed; and what it deliberately leaves out.

Never build a Demo without approval, present it as a finished product, or let throwaway code silently become production code.

## Tool And Observability Readiness

Before initialization, record what the first version needs, as the Tool And Observability Readiness section of `.agents/skills/start-task/references/contract.md` describes: commands, the interface through which behaviour is observed, fixtures and accounts, and whether the agent can execute and observe the result. Recommend a Skill only by capability and relevance; never install one without approval.

## Classification

Use the Evidence Classification of `start-task` `references/contract.md` (`Confirmed`, `Assumptions`, `Working hypotheses`, `Open questions`), plus `Deferred` for decisions knowingly left for later. Phrases such as "likely cause" or "probably caused by" never appear under `Confirmed`.
