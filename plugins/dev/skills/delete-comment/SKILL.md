---
name: delete-comment
description: Review and remove low-value source comments. Use for comment audits and ratchet passes on new or changed comments.
---

# Delete comments

Read the repository's comment audit record before the pass when one exists.

1. Set the review base and source paths.
2. Find comment tokens with language-aware tools.
3. Classify each block with its code, callers, and tests as needed.
4. Record each block's path, line, category, and action.

Classify mixed blocks by sentence.

| Category        | Test                                                                  | Action                                |
| --------------- | --------------------------------------------------------------------- | ------------------------------------- |
| Tautology       | Adjacent code gives the same information.                             | Delete the repetition.                |
| Stale           | The described behavior or reference no longer applies.                | Delete the stale text.                |
| Excuse          | The comment defends an avoidable implementation defect.               | See [Defect issues](#defect-issues).  |
| Decision Record | The comment explains a non-obvious choice, requirement, or invariant. | Keep it beside the code that uses it. |

Review generated comments at the source template.
Preserve directives, license notices, test data, and executable documentation examples.
Record the contract for required API documentation.
Keep required text when you trim redundant sentences.

## Defect issues

Verify the defect in the current code.
Search the tracker before you file an issue.
Use one issue per distinct defect with the code location, consequence, and required behavior.
Write to the tracker only with user authorization.
Delete the excuse after you record the issue link.
If the tracker is unavailable, keep the issue text with the action marked pending.

## Ratchet

Use the chosen base as the debt limit.
Classify each added or changed comment in the diff.
Require a Decision Record for each new prose comment.

## Check

Check the diff for changes to code and tool directives.
Run repository checks for the edited source sets.
Record remaining findings and unreviewed paths.
Use the audit record when it exists.
Report audited paths, removals, issue links, and outstanding work.
