---
title: Write deterministic review probes
---

# Define one signal per evaluator

1. Locate the signal in a representative observation of the failure.
2. Verify which fields Langfuse passes to the code evaluator.
3. Write one `CODE` evaluator per signal with one named score.
4. Replay the exact source on captured failing and clean observations.
5. Test missing evidence separately.

Preserve field types, text delimiters, and line breaks when sanitizing captured cases.
Use synthetic fixtures for additional cases.
If captured evidence cannot validate the probe, report it as a draft.

Use a deterministic check over captured values.
Use a managed `CODE` template when it matches the signal.
Keep the probe independent of the review date and the example IDs.
Define what each result means.
Distinguish missing evidence from a clear result.
Use a categorical score when one score must express all three results.
Keep comments short and omit credentials and raw payloads.

If a signal depends on data outside the evaluator context, record the required instrumentation.
If a probe fails its local checks, report why and continue with other probes.
For example, a retry-count threshold and a repeated error code are separate probes.
They can share a rule when the same tool observations supply both signals.
[Langfuse code evaluator context and score types](https://langfuse.com/docs/evaluation/evaluation-methods/code-evaluators#function-contract)

# Group evaluators in observation rules

For a report-only or read-only review, return the tested source and proposed rule assignments.
For a standard review, save tested probes and their rules in the connected project as part of the run.

1. Group evaluators that share the same observation filters and sampling.
2. Preview each group's filters on representative observations with `listObservations`.
3. Check that each evaluator can run on each matching observation type.
4. Inspect existing `CODE` evaluators and observation rules for a reusable match.
5. Save each new evaluator with `createEvaluator` and `type: "CODE"`.
6. Read back the evaluator definition and version after each write.
7. Save each group in a new or matching observation rule.
8. Read back the rule filters, sampling, status, and assignments after each write.

Use one `evaluatorAssignments` entry per evaluator ID.
Omit variable mappings for `CODE` evaluators.
Use separate rules for different observation targets.
Use stable names based on the signal or observation target.
Confirm a match by definition and ID because names can repeat.
Reuse identical settings when they already exist.
Use only rules whose assignments all use `CODE`.
For a new rule, call `createEvaluationRule` with `enabled: false` and the full assignment list.
Use the requested sampling rate or full sampling for a new rule.
When a uniquely matched disabled rule needs new probes, read its assignments before calling `updateEvaluationRule`.
Preserve its existing assignments in the replacement list.
Keep current active settings unless the invocation requests a change to them.
Reuse assignments already covered by an equivalent active rule.
Use a disabled rule for new assignments that would change an active rule.
If a write result is uncertain, check the saved settings before retrying.

Apply the [activation rule](../SKILL.md#activate) before enabling a rule.
Report each signal, evidence link, evaluator ID and version, and rule ID and status.
[Langfuse evaluators and rules](https://langfuse.com/docs/evaluation/core-concepts#evaluators-and-rules)
