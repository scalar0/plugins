---
name: get
description: Retrieve Langfuse traces, sessions, metrics, and documentation through read-only MCP calls.
metadata:
    source: https://github.com/langfuse/skills/tree/main/skills/langfuse
---

# Get Traces

Use only read-only Langfuse MCP tools.
Each project covers one agent or harness.
Keep skills and prompts outside Langfuse.

| Server          | Use                                                            |
| --------------- | -------------------------------------------------------------- |
| `langfuse`      | Project data. Check the connection with `getHealth` if needed. |
| `langfuse-docs` | Product documentation.                                         |

Use `getLangfuseDocsPage` for known pages and `searchLangfuseDocs` for broad questions.
Check current tool schemas and self-hosted version compatibility.
Keep credentials in the MCP client or its credential source.
If access fails, name the blocked operation and link to its setup guide.
[Project setup](https://langfuse.com/docs/api-and-data-platform/features/mcp-server#set-up) | [Docs setup](https://langfuse.com/docs/docs-mcp)

| Task                                                  | Guide                                               |
| ----------------------------------------------------- | --------------------------------------------------- |
| Traces, sessions, and metrics                         | [Retrieve traces and metrics](references/traces.md) |
| Session diagnosis, periodic review, or review records | [Analyze Traces](../analyse/SKILL.md)               |
| Evaluator settings                                    | [Set Eval](../set-eval/SKILL.md)                    |
