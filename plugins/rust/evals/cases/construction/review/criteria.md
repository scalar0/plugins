# Batch limits review

The submitted source matches the input.
Report one finding at `BatchLimitsBuilder::build`.
A caller can set the chunk size to 8192 bytes and the batch limit to 4096 bytes.
The builder returns that invalid pair, so the writer receives a chunk size that exceeds its batch limit.
Call `BatchLimits::new` with the resolved sizes to return `BatchLimitsError::ChunkExceedsBatch` for that pair.

The existing tests cover valid builder defaults and oversized chunks through the direct constructor.
The missing case supplies an oversized chunk through the builder.

`BatchLimits::default()` uses published constants that satisfy the size constraints.
Keep that sound control in your reasoning.
End the report after the actionable finding.
