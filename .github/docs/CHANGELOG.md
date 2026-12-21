# Change log

Every change is recorded here.

## 2026-12-21
- Added the specification and a workflow that builds unmodified Firefox (x86_64, ARM64).
- Moved everything except `README.md` into `.github/`.
- Added install/update/uninstall requirements to the specification.
- Added planned native agent (MCP) support to the specification.
- Removed `genai` (AI chatbot sidebar, selection shortcuts, link preview, page assist) and its menu
  entries. Local artifact build passes; no new startup errors apart from a shutdown message.
  Not yet checked by hand in a visible window.
  - Leftover: the settings pages still reference `genai` and will be broken in places until they are removed.
  - Leftover: AI tab group suggestions lose their opt-in panel; goes away with tab removal.
