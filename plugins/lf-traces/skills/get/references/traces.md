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

# Read metrics

1. Call `getMetricsSchema` before `queryMetrics`.
2. Query the requested metric over the requested time range and filters.
3. Report the metric, units, and scope with the result.
