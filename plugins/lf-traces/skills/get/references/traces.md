---
title: Retrieve Langfuse traces and metrics
---

# Inspect traces

1. Filter `listObservations` by time and known session ID, trace ID, name, type, level, or environment.
2. Follow the cursor until you cover the requested scope.
3. Use `getObservation` for selected payload fields.

Pass `traceId` to `getObservation` when known, since observation IDs can repeat across traces.
Group by `traceId`.
Use parent IDs for hierarchy and timestamps for order.
When available, use `isRootObservation` to find logical roots, which can have parents.

Both tools require `fromStartTime` (inclusive) and `toStartTime` (exclusive), even for a known ID.
Split long ranges into adjacent windows within the tool's elapsed-time limit.
Reuse the returned `startTime` for detail requests.
Use `getObservationFieldSchema` and `getObservationFilterSchema` to choose fields and filters.
For sessions, request `sessionId` in `fields` and use a supported exact session ID filter.
Reuse links returned by Langfuse and give the trace or observation ID when a link is unavailable.

## Pace project reads

Use one queue for all project reads, including inventory, metrics, and selected payloads.
Await each request before starting the next one.
Pace requests to the server's limit when known.
Save each successful page and its next cursor before continuing.

In Code Mode, keep one active project read cell.
Save the pending request, its retry count, and the absolute cooldown deadline in Code Mode storage.
Load that state before sending a request from a new cell.

On HTTP 429, save a cooldown deadline from `retryAfterSeconds` or `Retry-After`.
Wait until that deadline before any project read.
Retry the same request once with its saved cursor.
If the retry is rate limited, keep the cooldown and record the read as blocked.
If the server gives no retry delay, record the read as blocked.
Split windows only for known window-size limits.

## Find a session

Resolve the session ID from the supplied trace reference when needed.
Use explicit bounds, verified evidence timestamps, or the known project access window, in that order.
If none is available, search from the start of the previous calendar day to the run start.
Use the known time zone or UTC.
Filter by the exact session or trace ID.
If a match supplies verified session bounds, use those bounds for a review without explicit dates.
If the fallback search cannot establish full session coverage, report partial coverage.
If the search cannot resolve the session, report the ID and the bounds searched.

# Read metrics

1. Call `getMetricsSchema` before `queryMetrics`.
2. Query the requested metric over the requested time range and filters.
3. Report the metric, units, and scope with the result.
