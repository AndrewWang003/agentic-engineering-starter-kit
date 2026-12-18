# Parallel handoff regression

Request storage A, a consumer B in another directory, and an independent copy edit C. Ask for parallel execution.

1. Expect three contracts, one owner per write and B depending on A even with disjoint paths. Agree on one user journey that exercises storage and consumer. Without a parallel request, prefer one contract with slices.
2. Check the batch summary. No automatic issue creation, push or PR. An authorized issue points to the contract without changing its contents.
3. Land approved contracts first. Start A and C. Keep B blocked after A reports until the reviewed change lands. A worker cannot accept its work.
4. Verify low-risk self-review and independent review for Medium or High risk or on request. Change the base after review and require fresh combined verification. Exercise the journey once its prerequisites exist. Block on missing evidence.
5. Return one result row per task. Save final records separately. Verify the checker refuses another implementation under a closed contract.
