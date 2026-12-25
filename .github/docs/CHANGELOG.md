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
- Removed IP Protection (built-in VPN) from desktop and shared toolkit (edit done by Codex, built and
  smoke-tested afterwards). Local artifact build passes; no new startup errors in the second run.
  - Leftover: Android (Fenix, GeckoView) still refers to the removed modules; to be deleted with `mobile/`.
  - Leftover: promotions for the separate Mozilla VPN product remain.
- Added `build.yml`: pinned upstream plus patches, sccache kept in the Actions cache, optional
  pre-release. Not run yet.
- Added a PKGBUILD and an Arch packaging job. Tested locally (x86_64, artifact build): the package builds; it has not been installed or run.
- Baseline x86_64 build succeeded on the free runner: 63 minutes, 105 MB package.
- Baseline arm64 build succeeded: 71 minutes.
- Removed the in-product messaging system (`asrouter`) and first-run onboarding (`aboutwelcome`), about
  209,000 lines (edit by Codex, built and smoke-tested afterwards). Restored the targeting values that
  Nimbus recipes read, and guarded one telemetry call that failed during shutdown.
  - Observed once: a headless run ignored SIGTERM during shutdown; cause not found.
- Patches are now one cumulative `canfa.patch` plus `remove.txt`, both relative to `upstream-base`.
- First `build` run succeeded (with `genai` and `ipprotection` removed): x86_64 103 minutes, arm64
  40 minutes, Arch packages for both built. Compiler cache filled (about 860 MiB per architecture);
  its speed-up is not yet measured. The packages have not been installed or run.
- Removed Screenshots and Report Broken Site (browser and toolkit parts, 106+ files; first pass by
  Antigravity, finished and merged by hand). Local artifact build and headless smoke run showed no new
  errors. Leftover: Android code still refers to Report Broken Site.
- Large removal pass (about 303,000 files, 21.9 million lines in total against the upstream base):
  Android and iOS code (`mobile/`) and Gradle files; CI task definitions (`taskcluster/`, except one file
  that `toolkit/moz.configure` reads); web-platform tests; JS engine tests and jit-tests; WebKit perf
  tests; Talos, Raptor and perfdocs; DevTools client, server and docs; Tab Unloader, UITour, Quick Suggest
  and Merino ads; every non-English locale and the language picker (the last three by Antigravity).
  `remove.txt` now lists whole directories instead of single files.
  - Local artifact build passes; headless run starts. New load errors still to fix: `DevToolsStartup`,
    devtools JSON viewer sniffer, `QuickSuggest` and `MerinoClient` (callers remain).
- First large-removal CI run failed: `mach` still listed command modules from deleted directories
  (`taskcluster`, `mobile/android`, Talos, Raptor), so bootstrap crashed and no toolchain was fetched.
  Removed those entries. Also removed newtab, about:home registration and Pocket (Antigravity), and
  pruned build manifests and the Glean index of deleted files.
- Second CI run failed again: bootstrap fetches toolchains (clang 20 and others) from definitions in the
  upstream `taskcluster/` directory, which was removed, so only clang 18 was found. The workflow now runs
  bootstrap on the untouched tree first, then applies the removals, and builds with bootstrap disabled.
- Merged Codex's AI Window, Mini Window, Sidebar and Firefox View removal. **Known broken:** the browser
  window no longer initializes tabs (`selectedTab is null`, `CustomizableUI is not defined`); to be fixed.
- Third CI run: clang 20 now found (installed from apt.llvm.org); system development packages and
  `cbindgen` added, since the bootstrap download path is gone with `taskcluster/`.
- Merged Codex's Translations, Backup and Tab Notes removal and Antigravity's fixes for the window
  initialisation after the sidebar removal (restored an over-deleted `CustomizableUI.sys.mjs`, removed the
  vertical-tabs area). Local artifact build passes and the headless window starts with no new errors
  besides DevTools registrations that come from the prebuilt C++ part.
- Fourth CI run: configure needs a WASI sysroot to sandbox some small libraries (RLBox). Disabled with
  `--without-wasm-sandboxed-libraries` for now. **Security debt:** those libraries run without the extra
  sandbox until a WASI toolchain is added to CI.
- Fifth CI run: root Cargo workspace still listed `gluesmith` (restored that small crate).
- Merged Antigravity's second wave: ML and AI leftovers (`toolkit/components/ml`), shopping, attribution,
  content analysis, picture-in-picture, migration, default-browser prefs, and preferences sections. Test
  manifest registrations are now removed from every `moz.build` (tests are not built or shipped).
  Local artifact build passes. Known startup noise to clean: `Glean.gleanDistribution.ext`,
  `Glean.pinnedTabs`, Nimbus `browserSettings` targeting, `ModelHub`, `StartupRecorder` registrations.
- Sixth CI run failed in the IPDL step: `PContent` still includes `PHeapSnapshotTempFileHelper` from
  DevTools, and `PUtilityProcess` includes `PHWInference` from the ML component. Restored the native
  (C++, IDL, IPDL) parts of `devtools/platform`, `devtools/shared/heapsnapshot` and `toolkit/components/ml`;
  their JavaScript stays deleted. Full local configure and the export phase now pass (a full local
  configure with a placeholder `nasm` is used only to catch such errors early). Removing the native
  parts for real needs the C++ callers in `dom/ipc`, `ipc/glue` and `dom/onnx` cleaned first.
- Local full-build check found two more C++ breakages, fixed: the heap snapshot Glean metrics were missing
  from the index, and `WindowGlobalParent.cpp` recorded a GeckoView metric (the YAML went away with
  `mobile/`).
- First visible UI step (artifact build, checked in a real Wayland window): the window shows only the
  address bar and the extensions button. Removed the back, forward, stop/reload and main-menu widgets and
  the code that attached the back/forward click-and-hold menus; default placements are now the address
  bar alone. **Temporary:** the tab strip is hidden with one CSS rule in `browser/themes/linux/browser.css`
  until tabs are removed in code. Still to do: pill shape and shrink-on-scroll, extensions into the
  context menu, remove the tab strip and the first-run page.
- Seventh CI run compiled for about 70 minutes before failing: the generated Glean-to-legacy telemetry map
  referenced event IDs that the language and messaging removals had deleted from `Events.yaml`. Restored
  `Events.yaml` from upstream. Local full builds now use a real `nasm`, so they can run to the end.
- Context menu: removed the non-contextual items (back, forward, reload, stop, bookmark page, save page,
  send to device, containers, split view, desktop background, visual search, frame submenu); the Passwords
  item is always shown, and there is a new Extensions cascade filled from the active extensions
  (`gCanfaExtensions`; clicking one triggers its toolbar action). Merged Antigravity's third wave
  (telemetry callers, Nimbus `browserSettings`, ModelHub, StartupRecorder registrations).
- Pill: the navigator toolbox is now absolutely positioned over the page with a transparent background;
  the native address bar is centred at 640 px (max 70% of the window). The downloads, account and
  extensions toolbar buttons are removed from the markup (the account and downloads entry points come
  back through the context menu and config file). Still using one temporary CSS rule to hide the tab
  strip. Not done yet: shrink on scroll, remove the tab strip in code.
- Dynamic action slot (`gCanfaAction`): the bookmark star at the right end of the pill turns into a
  Download button when a download finishes (tested in a real window with an HTTP download saved straight
  to the configured folder), and goes back after 15 seconds or on click. More states planned (see SPEC).
- Eighth CI run: the **full C++ build succeeded** (64 minutes, x86_64) for the first time. It failed only
  at the packaging step because the language removal had deleted `gen_multilocale.py`, still used for
  `multilocale.txt`. Fixed three packaging breakages, found by running `mach package` locally: restored
  that script, removed the DevTools lines from `package-manifest.in`, removed the `langpack` call from
  `browser/installer/Makefile.in`. A local full build now takes about 26 minutes on the dev machine and
  packages to a 97 MB tarball (x86_64).
- Pill shrinks while the page is scrolled: new `CanfaScroll` window actor (child reports scroll position,
  parent sets `canfa-scrolled` on the window), CSS transition on `#urlbar-container`. Pitfalls found: window
  actors for web content need `safeForUntrustedWebProcess: true`, and the parent finds its window through
  `browsingContext.topChromeWindow`.
- Decision: find in page (Ctrl+F) and similar keybinds are handled inside the pill, not in separate bars. Recorded in SPEC, not built yet.
- Pill behavior changed from shrinking to hiding: it slides away while scrolling down and returns on scroll up, focus (Ctrl+L) or at the top of the page.
- Find in page now runs in the pill (`gCanfaFind`): Ctrl+F, Ctrl+G, Ctrl+Shift+G; live search, match count,
  up/down chevrons replace the star while finding. Link hover (`OverLink` event) is shown inside the pill
  (`gCanfaHover`) and the corner `#statuspanel` is hidden. Tested in a real window with a scripted trigger.
- Colors from the system: new `gCanfaTheme` reads the Omarchy `colors.toml` (re-checked every 3 seconds) and
  sets the window, empty-page, pill and panel colors. Rule recorded: no hardcoded colors. Stage 2 (removing
  Firefox's own themes and CSS colors) is planned.
- Page inset: every http, https and file page gets 58 px of top padding through a user stylesheet limited with
  `@-moz-document` (without the limit it also padded the browser window itself). The empty band shows the
  page's own background, so content starts below the pill. Sticky or fixed site headers still sit at the very
  top of the viewport, so they can pass under the pill while it is visible.
- Replaced the page padding (broke on sites with fixed headers, e.g. GitHub) with a strip above the page whose
  color is sampled from the page (`CanfaScroll` child: element under the strip, then `canvasBackgroundColor`,
  then body/html; `theme-color` meta is last because sites such as GitHub declare a color that differs from
  what they show). Removed the content-area top border. Link hover is now debounced and faded.
- Link hover in the pill uses the secondary tone and is truncated to about 60% of the pill with an ellipsis.
- Hover label uses the default urlbar font size and Firefox's own deemphasized text token; removed my custom size and color mix. Rule for this project: reuse existing Firefox tokens and sizes, do not invent new ones.
- Hover link now writes the URL into the real address bar input (restored with handleRevert), so font, position and truncation are native; only the secondary text color and a 60% width limit are added. The custom overlay was removed.
- Strip color is re-read once per second (sent only when it changes) instead of at fixed delays, so pages that restyle late are followed.
- Strip color now comes from the pixel the page actually paints at its top edge (drawWindow of 1x1 at top center, once per second, sent only on change), with the canvas color as fallback. The earlier element-walk missed sites like Google dark, which paint their background on a sibling element.
- Added `.github/install.sh`: one command to install or update (latest release, SHA256 checked, `pacman -U`)
  and to uninstall (`pacman -Rns`, then removes `~/.config/canfa` and `~/.cache/canfa`). Untested until the
  first release exists. It does not touch `~/.mozilla`, which Firefox may share.
- Config (`gCanfaConfig`): `~/.config/canfa/config.json` is created with defaults on first run (download folder,
  search engine, search suggestions, `keybindings.openConfig` = Ctrl+,). It is applied at startup and
  re-read every 3 seconds when changed. Verified in a real run: file created, download folder, folder mode,
  search engine and keybinding all applied. Not yet verified: the keybinding itself and opening the editor
  (no way to send keys to the window here). Note: `Services.search` does not exist in this build; the
  config code imports `SearchService` directly.
- Fixed install.sh: the checksum lookup did not match because SHA256SUMS lists files as packages/NAME. Verified against the real nightly-13 download: checksum OK. The pacman step still needs a real run.
- Notices: `termsofuse.bypassNotification` and `datareporting.policy.dataSubmissionPolicyBypassNotification` are
  now true in every build. The first installed release (nightly-13, an official-style build) showed a gray
  bar under the pill; the likely cause is the terms-of-use or data-reporting notice, which local
  non-official builds hide by default. Not verified: only a full official-style build reproduces it.
- Startup errors cleared in a real window (remaining ones come only from the artifact build's prebuilt C++):
  extensions-button and app-menu-button code now tolerate the missing buttons, removed the DevTools socket
  check from the remote-control cue, the install attribution lookup in Nimbus targeting, and the migration
  module lookups in profile code. Telemetry still tries to read attribution inside a try/catch, which only
  logs "Missing chrome or resource URL".
- The strip behind the pill now collapses together with the pill while scrolling down (margin-top -58 px,
  200 ms), so the page uses the full height; it returns on scroll up, focus or at the top. This replaces the
  earlier "strip stays" choice after feedback. Page layout shifts by 58 px each time it appears or hides.
- Restored a hidden `#unified-extensions-button` as the anchor for extension popups. Whether the popup opens
  is not yet verified (needs a focused window).
- Scope decisions from the user: (1) full MCP support for agents is a core requirement; (2) a macOS package is
  wanted, which reverses "Linux only" and stops removal of macOS code. Both recorded in SPEC, neither built.
- Wave 4 (test directories) in progress: configure passes for the full build; the build itself is being verified.
- Pill auto-hide: after 3 seconds idle, except in an empty window, while focused, finding or hovered; the top 8 px
  of the window brings it back (`gCanfaIdle`). Not yet verified in a real window.
- macOS target decided: Apple Silicon (arm64) only, no Intel build.
- Wave 4 done and verified with a full local build (links): about 75,000 test files in 449 directories removed.
  Real code found inside test dirs was restored (fake speech synth, two xpcshell certificates, Glean test
  metrics yaml, `httpd.sys.mjs` which `remote/` needs). Cargo workspace members and `stylo_tests` removed and
  `Cargo.lock` regenerated offline (only unused packages dropped, no version changes).
- Bookmarks toolbar no longer appears on the new tab page (`browser.toolbars.bookmarks.visibility = never`).
- Pill hover fix: the whole 58 px strip counts as the pill's area (peek on enter, release on leave); the 12 px top zone only catches the pointer while the pill is hidden, so it no longer sits over the strip and causes flicker. Hover itself not testable here (no pointer synthesis); needs a real try.
- MCP server for agents (`.github/mcp/canfa-mcp`, installed as `/usr/bin/canfa-mcp`): stdio MCP over Marionette,
  11 tools (navigate, snapshot, click, type, press_key, screenshot, evaluate, scroll, wait_for_text, history,
  windows), standard library only. Tested end to end against a real Canfa window: navigate, snapshot, type, click,
  link navigation, screenshot, new window. Ships with a skill file. The package now depends on `python`.
- Pill no longer pops up when moving between pages: a top-level navigation hides it (unless the address bar has focus or the page is empty) and ignores the new page's "at the top" report for 2.5 s. Verified through Marionette in chrome context (needs MOZ_REMOTE_ALLOW_SYSTEM_ACCESS=1, which agents do not get by default).
- Colors stage 2 (part 1): built-in themes alpenglow, dark and light deleted and `BuiltInThemeConfig` emptied, so the app ships no theme of its own. Still to do: sweep the remaining hardcoded colors in chrome CSS (157 literals under browser/themes) and in toolkit/themes.
- One workflow only: `build.yml` builds and releases. `baseline.yml` and `build-macos.yml` deleted. Releases are normal releases (marked latest, title "Canfa N", tag nightly-N), not pre-releases. The macOS (Apple Silicon) build is a job in the same file, off by default (input `macos`) because it is experimental and slow; the release waits for it only when it is switched on.
- Build options: `--enable-strip` (libxul.so 297 MB -> about 219 MB installed), `--disable-crashreporter`, `--disable-updater`. Verified to configure; full build being verified.
- Export: themes removal, testing/ trim, geckodriver removal, strip/no crashreporter/no updater; full local build passes (exit 0).
- Removed search-detection and crash reporter code (breakpad client, crash helper, client app, Rust crates); full build passes.
- Removed docs/, tools/lint, third_party/node, zucchini, update-verify, 7zstub (source files under docs/ dirs kept).
- Address bar is now an overlay above the page (no layout shift when it hides).
- Scroll state ignores subframes and small movements; the pill returns only after a 60 px scroll up or at the top.
- Context menu: fixed initialization error that left every item visible.
- Restored vendored crate docs files that cargo checksums require.
- Removed updater sources, update service, Windows installer, aurora/official branding.
- Pill reveals on scroll (up, top of page), Ctrl+L or focus only; the hover zone is gone.
- Extension buttons are never placed in the toolbar: they sit in the (hidden) extensions area and are reached through the context menu's Extensions cascade. The unified-extensions button is hidden.
- Removed about:protections page and the theme picker actor.
- Notification doorhangers and panel popups open in the bottom right corner of the page.
- Removed selectable profiles (UI, service, actors, about:profilemanager); the profile lock metric moved to toolkit/profile.
- Extension menu items (contextMenus API) now appear inside the "Extensions" cascade, not at the top level of the context menu.
- Extension widgets are kept out of toolbars even when a saved layout places them there.
- Hovering a link no longer brings back a hidden pill.
- Links that ask for a new tab or window (target=_blank) open in the current page, so back/forward keep working (there are no visible tabs).
- Removed NSS tests, gtests, fuzzers, docs and CI scripts (about 160 MB of sources); the patch file no longer carries a stray 35 MB archive.
