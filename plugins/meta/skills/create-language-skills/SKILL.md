---
name: create-language-skills
description: Create or extend agent skills for implementing or reviewing code in a programming language from books, language documentation, or coding guidelines.
---

# Create Language Skills

## Scope the work

1. Identify the language, supported versions, intended tasks, and target skill collection.
2. Read the requested sources, existing skills, and applicable repository instructions.
   If the user supplies no source, start with the official language and tool guides.
3. Resolve open decisions from the available evidence.
   If an unresolved choice would materially change the deliverable, ask one question and give your recommendation.

If the user asks for a plan, give the proposed skill boundaries, source coverage, and acceptance checks.

## Assign each decision an owner

Check version-dependent advice against the official documentation for the target toolchain.
Cite the source for each adapted rule.
For broad coverage, record the source revision and give each in-scope entry one owner or mark it as background.
Give a reason for each background entry and each partial transfer.

| Guidance                                                 | Owner                                                                                                                   |
| -------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| A rule a tool can check reliably                         | Prefer an existing compiler, formatter, or lint check. Keep its scope and severity in repository configuration.         |
| A standard that several repositories adopt               | Keep one versioned guide with stable rule IDs. Record each repository's adopted revision and any local decisions by ID. |
| A project requirement or exception                       | Keep it in the repository's policy, API contract, or build configuration, with a pointer in its agent instructions.     |
| A decision that needs caller, type, or behavior evidence | Put the decision steps and verification in a skill.                                                                     |

Use configured diagnostics as evidence for automated rules.
When a rule requires context, specify what to inspect before deciding if it applies.

## Write the skills

1. Group decisions that need the same evidence.
2. Extend an existing skill when it already serves the task.
3. Keep implementation and review together when they use the same decisions.
4. Split off a skill only when a realistic request can select it on its own.
5. Write the trigger in the description and put conditional details in linked references.
6. State what to preserve, how to choose an approach, and how to verify the result.

Keep routine decisions usable from the installed skill and its references.
Link to resources that ship with the skill or its collection.
Tell the agent to find local policy, lint levels, and exceptions through the current repository's instructions and configuration.
Use shared guidelines as defaults where project policy leaves a choice.
If a check and the caller contract conflict, identify both and look for a compliant change.
Use the repository's process for any exception or policy change.
Use the repository's validation commands.

For implementation, verify the changed behavior through the normal caller or tool entry point.
For review, give the location, consequence, and correction for each supported finding.
Report each applicable diagnostic once at its configured severity.
Include optional design advice only when the review request calls for it.

## Validate and expand

Validate the skill metadata and check local links in the packaged layout.
Check code examples on the supported toolchain.
Check the coverage map against the source contents when the task includes one.
For a suite, pilot one focused skill before expanding.
If the user requests parallel work, give each agent distinct skills and fixtures.
Use the requested model and reasoning effort for delegated work.

Read the evaluation procedure when a skill changes design decisions, review findings, or automatic selection. [Skill evaluations](references/evaluation.md)
