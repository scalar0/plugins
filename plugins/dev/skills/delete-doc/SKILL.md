---
name: delete-doc
description: Review and remove low-value documentation. Use for repository documentation audits and ratchet passes on new or changed sections.
---

# Delete low-value documentation

1. Set the review base and document paths.
2. Inventory sections, tables, diagrams, and examples.
3. Trace each candidate to its requirement, code, test, or recorded revision.
4. Record its path, section, category, and action.

| Category        | Test                                                                        | Action                                                                                         |
| --------------- | --------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| Tautology       | Another source owns the claim.                                              | Keep one explanation at its owner. Link where context helps.                                   |
| Stale           | A claim or reference no longer applies to its stated scope.                 | Correct it from its authority or delete it.                                                    |
| Excuse          | The text defends an avoidable implementation defect.                        | Verify the defect and link its issue. Keep descriptions of current behavior that readers need. |
| Decision Record | Defines a requirement or explains a decision, invariant, or evidence limit. | Keep it with its owner and evidence.                                                           |

Use the repository's documentation ownership rules.
Keep target requirements distinct from current support.
Preserve external entry points, runnable examples, license text, and historical results.
Pin historical links to the reviewed revision when available.
Check generated documents through their inputs and generator.
Use [delete-comment](../delete-comment/SKILL.md) for native source documentation.

For a verified defect, search the tracker before you file an issue.
Use one issue per defect with the source location, consequence, and required behavior.
Write to the tracker only with user authorization.
If the tracker is unavailable, record the defect with the issue marked pending.

## Ratchet

Use the branch base as the debt limit.
Classify each added or changed section.
Check changed claims, links, diagrams, and examples.
Run the repository's documentation checks.
If a documentation audit record exists, record findings and remaining work there.
