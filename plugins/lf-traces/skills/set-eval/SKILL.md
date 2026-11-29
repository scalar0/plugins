---
name: set-eval
description: Inspect and configure deterministic Langfuse code evaluators and observation rules through MCP. Write atomic probes for findings from session reviews.
---

# Set Eval

Use only Langfuse MCP for `CODE` evaluator settings.
Run without user prompts.
If a target or required input cannot be resolved, report the blocked operation and continue with other targets.
Leave model and decision evaluators, provider connections, and inference features to the user.
For session reviews and batches, use [Analyze Traces](../analyse/SKILL.md).
Use read-only tools for settings lookup.

## Inspect

1. Find `CODE` evaluators with `listEvaluators`.
2. Read selected definitions with `getEvaluator`.
3. List observation rules with `listEvaluationRules` and `targetObjects: ["event"]`.
4. Check selected rules with `getEvaluationRule`.

Report ID, type, version, required context fields, score meaning, rule filters, sampling, status, and missing requirements.

## Configure

Use these steps for a direct configuration request.
For post-review writes, use [Write review probes](#write-review-probes).

1. Define a check over captured observation data and explicit expected values.
2. If a template helps, call `listManagedEvaluatorTemplates` with `type: "CODE"`.
3. Verify required fields on representative observations.
4. Test pass, fail, and missing evidence with local fixtures.
5. If the invocation requests a remote test, call `testEvaluator` with a verified `CODE` definition.
6. Apply requested changes by evaluator or rule ID.
7. Read back the settings after each write.

Adapt exact match, schema checks, exit status, or retry counts to captured values.
Report checks that require judgment.
Remote calibration creates an internal trace.
[Langfuse code evaluators](https://langfuse.com/docs/evaluation/evaluation-methods/code-evaluators)

Create evaluators with `createEvaluator` and `type: "CODE"`.
Before an update, verify that observation rules account for every evaluator reference.
Change rules only when every affected assignment is deterministic code.
Keep candidates independent of active rules until verification passes.

## Activate

Enable an observation rule only when the invocation requests activation.
Verify its `CODE` evaluator versions, filters, and sampling before activation.

## Write review probes

Use the [probe procedure](references/probes.md) when a review identifies a repeatable failure with observable evidence.
