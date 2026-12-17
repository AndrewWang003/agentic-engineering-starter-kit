# Discovery Controls

Phases 1 and 2 of `start-project`. Read this once discovery starts.

## Demo Decision

Mention a Demo only when a visual or interactive prototype could materially reduce uncertainty or expensive rework. Typical signals are unclear interaction, competing product directions, costly backend implementation, or a need for the user to experience the flow before committing to it.

When those signals exist, recommend whether to make a Demo and ask the user to decide. Record:

- the question the Demo should answer;
- whether it is visual, interactive, or a technical spike;
- whether it uses fake, sample, or real data;
- whether it is throwaway or an approved production seed;
- what is deliberately not implemented.

Do not create a Demo without approval, present one as a finished product, or let throwaway code silently become production code. Skip the question when a Demo would not change a consequential decision.

## Tool And Observability Readiness

Before initialization, identify the minimum capabilities needed to build and verify the first version:

- install, development, test, build, and launch commands when known;
- the stable interface through which behaviour will be observed, such as browser, desktop app, API, CLI, generated artifact, or data output;
- required fixtures, sample files, test accounts, credentials, devices, or external services;
- whether Codex can execute the project and observe the real result rather than only edit files;
- relevant Skills already available and any missing capability worth recommending.

Recommend Skills by capability and only when relevant to the selected project and test interface. If a useful Skill is unavailable, mention the gap and suggest discovery or installation; do not install a Skill or plugin without user approval. Record behaviour that cannot be exercised or observed as unverified.

## Classification

Separate information into:

- `Confirmed`
- `Assumed`
- `Working hypotheses`
- `Open`
- `Deferred`

Evidence rules:

- Repository behaviour directly observed in code, data, or commands may be `Confirmed`.
- A possible root cause must be a `Working hypothesis`.
- Words such as "likely cause", "suspected failure source", or "probably caused by" must not appear under `Confirmed`.
- Do not recommend implementation changes before working hypotheses are investigated.
