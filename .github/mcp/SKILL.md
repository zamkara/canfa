---
name: canfa
description: Drive the Canfa browser (one window per page, no tabs) through the canfa MCP server. Use when a task needs to open sites, read pages, fill forms, click, take screenshots or run page scripts.
---

# Canfa

Canfa is controlled through the `canfa` MCP server (`canfa-mcp`). It starts its own Canfa instance with a separate
profile if none is running, and listens on 127.0.0.1 only.

Workflow:
1. `canfa_navigate` to a URL.
2. `canfa_snapshot` returns numbered interactive elements and the page text. The numbers are only valid until the
   next snapshot, so take a new one after the page changes.
3. `canfa_click` and `canfa_type` take those numbers. `canfa_press_key` sends keys such as Enter or Tab.
4. `canfa_screenshot` for a visual check, `canfa_wait_for_text` after actions that load content, `canfa_evaluate` for
   anything else (the script is a function body, use `return`).

There are no tabs. Each page is its own window: use `canfa_windows` to list, open (`new`), `switch` or `close`.
