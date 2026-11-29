---
name: set-eval
description: Inspect, test, and configure deterministic Langfuse code evaluators and their observation rules through MCP.
---

# Set Eval

Use only Langfuse MCP for `CODE` evaluator settings.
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

1. Define a check over captured observation data and explicit expected values.
2. If a template helps, call `listManagedEvaluatorTemplates` with `type: "CODE"`.
3. Verify required fields on representative observations.
4. Test pass, fail, and missing evidence with local fixtures.
5. For authorized remote calibration only, call `testEvaluator` with a verified `CODE` definition.
6. Apply explicitly requested changes by evaluator or rule ID.
7. Read back the settings after each write.

Adapt exact match, schema checks, exit status, or retry counts to captured values.
Route interpretation to human annotation.
Remote calibration creates an internal trace.
[Langfuse code evaluators](https://langfuse.com/docs/evaluation/evaluation-methods/code-evaluators)

Create evaluators with `createEvaluator` and `type: "CODE"`.
Before an update, verify that observation rules account for every evaluator reference.
Change rules only when every affected assignment is deterministic code.
Keep candidates independent of active rules until verification passes.
Enable an observation rule only when the user explicitly requests activation.
Verify its `CODE` evaluator versions, filters, and sampling before activation.
