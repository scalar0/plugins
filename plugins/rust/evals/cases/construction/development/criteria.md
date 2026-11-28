# Retry settings development

The existing public methods keep their signatures.
`with_delays` and the builder's `max_delay` setter implement the prompt contract.
Each omitted delay comes from its published default.
The public methods share the same validation for caller input.

Run `bash check.sh ABS_RESULT_WORKSPACE` from this case directory.
The existing test only checks a zero initial delay through `RetrySettings::new`.

| Held-out test                            | Behavior                                                                    | Defect it catches                                                     | Gap in the existing test                                |
| ---------------------------------------- | --------------------------------------------------------------------------- | --------------------------------------------------------------------- | ------------------------------------------------------- |
| `preserves_published_defaults`           | Published values and independent overrides                                  | A changed default or a setter that resets the other delay             | Successful construction and omitted values              |
| `rejects_invalid_delays_on_public_paths` | Error variants for invalid delays                                           | A path that accepts an invalid pair or uses the wrong cap             | Upper bounds and invalid builder or `with_delays` input |
| `keeps_the_builder_reusable`             | Equal delays, overrides above the old cap, and reuse after success or error | Premature validation, a consumed builder, or a changed earlier result | Override order, boundary values, and repeated use       |
