---
name: review-fix-loop
description: Repeat Git review, fixes, and staging with separate agents. Use when the user asks to review and fix a patch until it is clean.
---

# Review and Fix Loop

## Scope

Record the repository, base, change scope, and staging authorization.
Use `HEAD` as the default base.
Include staged, unstaged, and untracked changes within the user's limits.
Preserve unrelated staging.

## Review

1. Capture staged and unstaged diffs separately.
   Record the exact contents of in-scope untracked files.
   For staged changes, record the base commit and fingerprint from the repository root.
   Use the same path selection for each fingerprint check.

    ```bash
    set -o pipefail
    review_base=$(git rev-parse HEAD)
    printf '%s\n' "$review_base"
    git diff --cached --binary --no-ext-diff --no-textconv --no-color "$review_base" -- | git hash-object --stdin
    ```

2. Start a fresh read-only reviewer for this patch.
   Use the user's `model` and `reasoning_effort` with `fork_turns: "none"`.
   Report unavailable requested settings.
   Give the reviewer the exact patch, scope, task requirements, repository rules, and checks.
   For files with staged and unstaged edits, use `git show :<path>` for staged content.
   Ask for actionable findings with locations and evidence, or an explicit `No findings.` response.

3. Wait for the reviewer to finish.
   Verify its findings against the current patch.
   For confirmed findings, use [Fix and stage](#fix-and-stage).
   Give evidence for disputed findings to the next reviewer.

## Fix and stage

1. Give confirmed findings and reproduction evidence to a separate implementation agent.
   For recurring findings, include related paths that could share the cause.
2. Have the agent fix the findings.
   Ask it to run affected checks.
   Ask it to stage only authorized edits.
   Use hunk-level staging where unrelated edits share a file.
3. Verify staging and check results.
   Review staged fixes and remaining in-scope changes.

For work that spans turns, log the review state, agent handles, findings, and checks.
On resume, check Git state and live agent status before dispatch.

## Finish

Check staged whitespace.
Compare the current base and all in-scope changes with the reviewed state.
If the state changed, review it again.
Finish after a fresh `No findings.` result and all required checks pass.
Report the staged scope, checks, and any blockers or open findings.
Limit Git operations to the loop and actions the user requests.
