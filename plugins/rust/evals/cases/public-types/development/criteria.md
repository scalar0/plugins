# Validated project ID

Run `check.sh` against the result workspace.
The existing unit test covers the team path only.

| Check                | Required caller behavior                                                                                | Defect caught                                                     |
| -------------------- | ------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| Parse and read       | A caller parses a substring and reads the same text after the source string leaves scope.               | The API requires owned input or exposes the owned representation. |
| Validate             | The parser accepts the length limits and rejects invalid length and characters with `InvalidProjectId`. | The parser accepts malformed input or rejects valid boundaries.   |
| Build paths          | The caller gets the project and team paths in their current formats.                                    | The change breaks a public path function.                         |
| Construct and mutate | A caller cannot construct an unchecked ID or get mutable access to its text.                            | A public field, conversion, or mutable view bypasses validation.  |
| Distinguish IDs      | `project_path` rejects `TeamId` at compile time.                                                        | The function accepts an ID from the wrong domain.                 |

Inspect all public construction and mutation paths for any way to bypass validation.
