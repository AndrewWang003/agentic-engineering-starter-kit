# Unknowns-First Quick Start

The default five steps for ambiguous, cross-file, unfamiliar, data-sensitive, or higher-risk tasks. Each step's output is short.

1. **Current understanding.** Summarize the task, the current system, constraints, and acceptance criteria. List assumptions explicitly.
2. **Blind spot scan.** After inspecting the project, name at most five key unknowns that could change the implementation plan. Resolve the high-impact ones before planning.
3. **Plan.** State the implementation steps, the files in scope, risks, how it will be validated, and how to roll it back. Get the plan approved before implementing.
4. **Execution and deviation record.** Record low-risk deviations and continue. Pause and report high-risk deviations.
5. **Verification and explanation.** Run the validation, report what actually changed and the remaining risks, and ask the user a few questions to confirm they understand the result.

Do not start writing code before steps 1 to 3 are done.

The full workflow, with reverse interviews, prototype probes, deviation risk levels, and report templates, is in `unknowns-first-workflow.md` (currently written in Chinese). Read it only when this Quick Start is not enough and the user approves the extra process.
