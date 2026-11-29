---
title: Langfuse batch scoring
---

# Run and read results

Use saved `CODE` settings verified by [Set Eval](../../set-eval/SKILL.md#inspect).
Submit batches only when the invocation requests batch scoring.
For outcomes, choose one observation per session with complete evidence.
For tool checks, use the observation with the required inputs and result.
Apply the review's [score provenance checks](../SKILL.md#read-existing-evidence).
Leave cases with missing evidence unscored.
For report-only requests, use stored evidence.

Identify each observation by its trace ID and observation ID.
The same observation ID can occur in different traces.

1. Match each evaluator to its eligible observations in the inventory.
2. Exclude pairs with reusable scores or an unresolved prior batch.
3. Group only evaluators with identical observation targets.
4. Preview each batch in `listObservations` with its time bounds and the `id` filter with `any of`.
5. If the filter matches observations in other traces, split the batch by `traceId` and preview again.
6. Submit only when the preview matches the expected trace and observation pairs.
7. Call `runBatchEvaluation` with those evaluator IDs, filters, and time bounds.
8. Record the batch action ID and expected evaluator and observation pairs.
9. Query `listScores` by observation and trace IDs because scores may arrive after the review period.
10. Match `batch_action_id` metadata and reconcile against the expected pairs.

Split at the run limit with unique evaluator and observation pairs.
Use `sampling: 1` and set `rowLimit` to the preview count when needed.

Keep missing scores pending until an execution record confirms their status.
Check `langfuse-code-eval` traces when MCP exposes them.
Retry only pairs with a confirmed terminal failure and no successful result.
If status or submission is uncertain, report the unresolved batch and its ID when available.
At the end of the review, report pending, failed, and ineligible evaluator and observation pairs.
If a batch target cannot be resolved, report the blocked batch and continue the review.
[Langfuse MCP reference](https://mcp.reference.langfuse.com/) and [code evaluator execution traces](https://langfuse.com/docs/evaluation/evaluation-methods/code-evaluators#debug-code-evaluator-executions)
