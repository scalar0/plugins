---
title: Langfuse review records
---

# Write review records

Use existing sessions and observations as the inventory.
Write records only for actionable cases and only for the action the user requests.
The lead agent writes each record.
Match the connected project and the record target to the request before writing.
Use sanitized evidence and read back each result.
If a write result is uncertain, read back the target.
Retry a create only after confirming failure.
Identify observations by trace and observation ID.
Use the trace for queue items or comments when an observation ID alone is ambiguous.

## Queue a decision

Resolve the existing annotation queue by the exact name or ID in the request.
If the destination is missing or ambiguous, get the intended destination before writing.
Queue cases only when human judgment could change a finding or fix.
Use the session for task outcome or the observation for a tool decision.
Page through `listAnnotationQueueItems` across statuses for the same object type and ID in that queue.
If no item matches, call `createAnnotationQueueItem` with `status: "PENDING"`.
Preserve existing items and their status.

## Save a finding

Use `createComment` for one comment per confirmed finding, anchored to its most useful trace or observation.
Include the confirmed failure mechanism, its impact, and the proposed fix.
Use a stable finding key based on the affected component and failure mechanism.
Include the key in the comment body.
Page through project comments with `listComments` to check the key across current and prior anchors.
Reuse an existing comment with that key and put new evidence links in the report.
Create the comment only when the search confirms the key is absent.
Return the comment link when available, or its ID and the anchor link.

## Save a regression case

Resolve the existing dataset by the exact name or ID in the request.
If the destination is missing or ambiguous, get the intended destination before writing.
Use `upsertDatasetItem` for a reproducible case with sanitized input, an expected result, and a source trace ID.
Include the source observation ID when applicable.
Use a stable item ID scoped to the dataset and case.
Verify the item with `getDatasetItem`.
Use the case as a local regression fixture.

## Write a direct score

Require a deterministic check with recorded inputs and an explicit result.
Use the requested score name or config and its matching data type.
For an observation score, pass both the trace and observation IDs.
Use a stable score ID for the target, score definition, and check version.
Call `getScore` for that ID.
Use `createScore` only when the ID is absent.
Reuse a matching score.
If the existing value differs, report the conflict and stop the write.
Record the check and evidence source with the score.
Retry reads if the new score is still becoming visible.
Route subjective labels to human annotation.
