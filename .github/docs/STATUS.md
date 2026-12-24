# Status (2026-12-24)

## Done
- Debloat waves 1-4 verified by a full local build; nightly-14 released, next release run 51491657848.
- Pill: dynamic slot, find in pill, hover link, scroll and 3 s idle auto-hide with top hover zone (idle
  behavior written but not yet seen in a real window: the screen was locked during testing).

## Next (in this order)
1. Verify idle auto-hide, extension popup, Ctrl+, in a real window.
2. Native MCP server and skills for agents on top of `remote/` (WebDriver BiDi). Required by the user.
3. macOS Apple Silicon package: restore removed macOS pieces, add a macos-14 CI job, make colors work without Omarchy.
4. Colors stage 2, Sync entry point, re-enable WASM sandbox, more debloat (tab strip code, devtools C++, ML, other platforms except macOS).

## Notes
- Helper scripts live in `~/Projects/.tools` (not in the repo): fb.sh, export.sh, cfgloop.py, fixmb.py.
- Tests must use their own profile and never the user's Firefox window.
