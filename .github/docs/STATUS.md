# Status (handoff)

Last updated 2026-12-22, morning.

## Where things are
- Source removed so far: about 304,000 of 497,000 upstream files. Local artifact build passes and a
  headless window starts. Nothing has been opened in a visible window yet.
- CI `build` has failed five times on toolchain setup and is on its sixth run (see Actions). Fixed so far:
  clang 20 and system dev packages are installed in the workflow, bootstrap runs before the removals,
  WASM sandboxed libraries are disabled (security debt), the `gluesmith` crate was restored.
  No full compile of the stripped tree has finished yet, so C++ side effects of the removals are unproven.
- No release exists. Arch packages were built once, from an older tree, and never installed or run.

## Open work, in order
1. Get one green CI build; read the first C++ or link errors (removed registrations in prebuilt-only paths).
2. Merge Antigravity's third wave (branch `debloat-agy` in `~/Projects/canfa-wt-agy`): Glean callers,
   Nimbus `browserSettings`, ModelHub and StartupRecorder registrations, DevTools startup registration.
3. Codex is out of quota until 12:31; its worktree is `~/Projects/canfa-wt-codex` (branch `debloat-codex`).
4. Remove tabs, toolbar, preferences, telemetry upload, remaining prefs; then build the UI: floating
   address bar pill, context menu (Passwords, Extensions), config file, Omarchy theming, downloads.
5. Rename to Canfa, install/update/uninstall script, agent (MCP) support.

## Working method
- Edit in `~/Projects/canfa/upstream` (branch `debloat`, local only); build with `./mach build` (artifact).
- Export: `remove.txt` (directories and files) and `canfa.patch` against `upstream-base`, verified in a
  clean worktree, then commit and push.
- Local smoke test: start the built binary headless on a fresh profile and read the log.
- Agents work in separate worktrees and are merged by hand; they cannot build, so every merge needs a
  local build. Lessons: agents over-delete (restore from git when a file loses its main definition);
  empty `if` blocks and stale entries in `moz.build`, `jar.mn` and Glean index are the usual breakage.
