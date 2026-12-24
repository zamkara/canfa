# Canfa: initial specification

A Firefox Nightly based browser (Gecko engine) as empty as a terminal. The name comes from "canvas".

## Target
- Linux, Wayland, Hyprland, with Omarchy as the primary target. Not required to work elsewhere.
- x86_64 and ARM64, built on free GitHub runners (public repository).

## Language
English only, in the repository and in the browser. All other locales are removed.

## Kept
1. The complete web engine: websites must load and work correctly.
2. Essential features without UI, controlled by a config file.
3. Extensions.
4. The built-in password manager.
5. Firefox account and Sync.

Also kept (assumption, to be confirmed): history, bookmarks, search suggestions.

## Removed
Everything else, with **the code deleted**, not hidden: tabs, toolbars, sidebar, settings pages,
downloads panel, DNS over HTTPS, telemetry, non-English locales, and so on. Code for other platforms
(Windows, macOS, Android, X11) as far as the build system allows.

## Behavior
- One window, one page. Ctrl+T opens a new window, managed by Hyprland.
- The only UI element is the **native** Firefox address bar, shaped as a pill above the page
  (like Dynamic Island). Full size at the top of a page, shrinks when scrolling down.
  In an empty window the pill sits at the top.
  Assumption: it expands again at the top of the page, on click, or with Ctrl+L.
- The button at the right end of the pill is one **dynamic slot**: the bookmark star by default, and it
  changes with the situation. Done: it becomes a Download button after a download finishes (click opens
  the file; reverts after 15 seconds). Planned states, each only while relevant: reader mode available,
  media playing (mute), picture-in-picture, blocked popup or permission request, password save prompt.
- The pill and the strip behind it hide while the page is scrolled down and return on scroll up, focus or the top (done, via the
  `CanfaScroll` window actor setting a `canfa-scrolled` attribute on the window).
- **Everything that needs input or status goes through the pill.** Done: Ctrl+F (and Ctrl+G, Ctrl+Shift+G)
  puts the pill in find mode with the match count and up/down chevrons in the star slot (Enter and
  Shift+Enter also step, Escape ends); the link under the pointer is shown inside the pill instead of the
  corner label (which is removed). Planned: other bars and popups that follow the same idea.
- **No color is hardcoded in Canfa.** Every color comes from the system: the active Omarchy theme
  (`~/.local/state/omarchy/current/theme/colors.toml`, re-read live when the theme changes), and system
  colors when that file is missing. Stage 1 (done): `gCanfaTheme` maps the palette onto the window, empty
  page, pill and panel variables. Stage 2 (planned): delete Firefox's built-in themes (dark, light,
  alpenglow, colorways) and sweep the remaining hardcoded colors out of the chrome CSS, verified by a full
  build and screenshots.
- Context menu: contextual items only (Back, Reload, Copy, Paste, open link in new window, save image),
  Passwords, and Extensions > list of extensions (popup opens near the cursor).
- Downloads go straight to the folder set in the config, without a dialog.
- DNS is handled entirely by the system.

## Install, update, uninstall
- One script (`.github/install.sh`), run as a one-liner, to install, update and cleanly uninstall.
- The native updater may also point at this repository's releases. It needs an update manifest and
  signed update packages (our own signing key).

## Agent support (planned)
- Canfa itself can be driven by AI agents: it ships an MCP server and skills, so no separate
  agent-browser install or Chromium is needed.
- Firefox speaks WebDriver BiDi, not CDP, so this is built on the engine's `remote/` component (kept).
- Proposed safety default: off until enabled in the config, local connections only, because an agent
  would otherwise have access to signed-in sessions and saved passwords.

## Packaging
- Native Arch Linux packages (`.pkg.tar.zst`, x86_64 and aarch64). No AppImage.
- pacman manages updates, so the built-in updater is disabled in the package. This replaces the earlier
  idea of pointing the native updater at the releases.

## Agent support (MCP) - first version built (see README); next: WebDriver BiDi for events, downloads and config tools, permission prompts for agents
Canfa is meant to be driven by AI agents, so full MCP support is a core feature, not an extra. Plan: keep
`remote/` (Marionette and WebDriver BiDi), ship an MCP server and skills with the package that control Canfa
through it, and cover what the agent-browser tool does (navigate, click, type, read the page, screenshots,
tabs-as-windows, downloads). Safety default stays: off until enabled in the config, local connections only.

## macOS - decided
A macOS package is wanted in addition to Linux. This reverses "Linux only" and stops further removal of macOS
code (`widget/cocoa`, `toolkit/xre/cocoa`, installer and macbuild pieces). Needs: a macOS job on a free GitHub
runner (Apple Silicon arm64 only, decided; no Intel), the removed macOS support files restored, a signed-less `.dmg` or `.app` zip, and the
pill styling without Omarchy (system colors). Not started.

## Config
`~/.config/canfa/config.json`, opened with a keybinding (e.g. Ctrl+,) in the system default editor.
Contains: download folder, search engine, search suggestions, keybindings.

## Name and icon
Canfa. The Nightly icon is used temporarily until Canfa has its own logo.
Note: the Nightly logo is a Mozilla trademark, so public releases using it may be asked to be taken down.
The Firefox source ships an "unofficial" branding that can replace it freely.

## Repository
Only `README.md` and `.github/` at the root; everything else lives inside `.github/`.

    .github/docs/       specification and change log
    .github/patches/    code changes
    .github/config/     mozconfig and defaults
    .github/workflows/  x86_64 and ARM64 builds

The full upstream source is fetched at build time, then patched.
Locally it sits in `upstream/`, which git ignores.

## Stages
1. Build unmodified Firefox on GitHub Actions; measure time, disk and package size.
2. Rename to Canfa.
3. Remove tabs and toolbars, build the address bar pill.
4. Context menu, extensions, config, Omarchy theme, downloads.
5. Delete backend features step by step, building and testing at each step.
6. Release x86_64 and ARM64.

## Not yet proven
- Measured baseline (unmodified, no cache): x86_64 63 minutes (105 MB package), arm64 71 minutes.
- Size savings (rough estimate: 10-30%).
- Firefox account sign-in on an unofficial build.
- Maintaining the deletion patches as upstream changes is the largest long-term cost.
