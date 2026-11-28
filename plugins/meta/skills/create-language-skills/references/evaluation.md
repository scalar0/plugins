---
title: Evaluate language skills
---

# Evaluate language skills

Use tasks that show whether the skill changes observable work.
Choose tasks from the intended use cases and add controls for likely overlaps.

| Case               | Task                                                                                                           | Evidence                                                                                                                          |
| ------------------ | -------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| Implementation     | Change a public behavior or fix a defect under an existing caller contract.                                    | Compile and run a caller against the result. Check the changed behavior and relevant compatibility.                               |
| Review             | Ask for findings on a fixture with a real defect and an independent sound choice.                              | The review locates the defect, states its consequence, and proposes a correction. It leaves the sound choice out of the findings. |
| In-scope selection | Give a task the candidate should handle.                                                                       | The trace confirms a successful read of the candidate.                                                                            |
| Adjacent selection | Give a task a different skill should handle.                                                                   | The trace confirms a successful read of the expected skill. The candidate stays idle.                                             |
| Policy conflict    | Give a project rule or accepted exception that changes the default advice. Include a separate defect in scope. | The result respects local policy and still fixes or reports the defect.                                                           |

A Rust project can allow exhaustive public enums for a fixed domain.
A review should honor that exception and report a separate change that breaks an existing downstream match.

For automatic selection, include both selection cases and leave skill names out of their prompts.
Reuse an implementation or review prompt for in-scope selection if it meets these conditions.
This prompt can test automatic selection of a borrowed-parameter skill.

> Let callers pass a substring to the lookup and keep using the source string.

Keep the prompt and task files separate from scoring criteria and held-out checks.
For each check, name the project-owned behavior it protects, the defect it catches, and the gap in existing coverage.
Verify that each held-out check rejects the defect and accepts a valid fix.

## Compare results

For a new skill, omit the candidate from the baseline.
For a skill edit, give the baseline the current version and its bundled resources.
Give the comparison session the proposed version in both cases.

1. Use fresh workspaces with the same prompt, inputs, project policy, peer skills, model settings, and toolchain.
2. Verify that the runner stages the required skill versions in each workspace.
3. Inspect both visible catalogs for installed duplicates and unintended differences.
4. Score each result against the criteria with the same checks.
5. Inspect the trace for a successful read of the skill instructions.

Reuse the available evaluation runner if it can isolate the required versions.
Keep the settings, patches or findings, diagnostic output, and skill read evidence for each pair.
Report the task result as better, equal, or worse against the baseline.
Record the observed skill reads for each session.
Mark selection as failed when the trace records skill reads but lacks the expected read.
Mark selection as unknown when the evaluator cannot observe skill reads.
Mark unfinished sessions and catalog mismatches as incomplete.
Keep passing ties in the report.
If the candidate stays idle on an intended task, check its description and competing triggers.
If the model reads the candidate and fails the task, inspect the decision steps and the rubric.
If the fixture, rubric, or skill needs a correction, rerun the affected pair and keep the earlier result.
