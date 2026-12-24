# Canfa

A browser as empty as a terminal, built from Firefox Nightly (Gecko). The only visible element is the
native Firefox address bar, shaped as a floating pill. Everything else is gone, with the code deleted rather
than hidden.

The name comes from "canvas". Experimental. Not affiliated with Mozilla.

## What it is

- The full Gecko web engine, so websites work as in Firefox.
- One window per page, no tabs. Ctrl+T opens a new window and your window manager places it.
- The address bar is the real Firefox component, floating at the top. It hides while you scroll down and
  returns when you scroll up, press Ctrl+L, or reach the top.
- The button at the right end of the pill is dynamic: a bookmark star normally, a Download button for
  15 seconds after a download finishes.
- Find in page (Ctrl+F, Ctrl+G, Ctrl+Shift+G) runs inside the pill, with a match count and up/down arrows.
  The link under the pointer is shown in the pill instead of in a corner label.
- Right-click menu with contextual items only, plus Passwords and an Extensions submenu.
- Kept: extensions, the built-in password manager, Firefox account and Sync.
- Colors follow the active Omarchy theme (`~/.local/state/omarchy/current/theme/colors.toml`).
- English only. Linux only (x86_64 and ARM64), Wayland, aimed at Hyprland and Omarchy.

## Install (Arch Linux)

One line, for install and update. It downloads the latest release, checks its SHA-256, and installs it with
`pacman -U` (it asks for your sudo password):

```sh
curl -fsSL https://raw.githubusercontent.com/zamkara/canfa/main/.github/install.sh | sh
```

Run it again later to update. Then start it with `canfa`.

Uninstall, including `~/.config/canfa` and `~/.cache/canfa` (it does not touch `~/.mozilla`):

```sh
curl -fsSL https://raw.githubusercontent.com/zamkara/canfa/main/.github/install.sh | sh -s uninstall
```

Packages are on the [releases page](https://github.com/zamkara/canfa/releases) if you prefer to install
by hand: `sudo pacman -U canfa-*.pkg.tar.zst`. Releases are marked pre-release.

## For agents (MCP)

Canfa ships an MCP server, `canfa-mcp`, so an agent can drive it directly. It talks to Canfa over Marionette on
127.0.0.1 only, and starts a separate Canfa instance (own profile in `~/.cache/canfa/agent-profile`) if none is running.

```sh
claude mcp add canfa -- canfa-mcp      # Claude Code; any MCP client can run the `canfa-mcp` command over stdio
```

Tools: `canfa_navigate`, `canfa_snapshot` (numbered interactive elements plus page text), `canfa_click`,
`canfa_type`, `canfa_press_key`, `canfa_screenshot`, `canfa_evaluate`, `canfa_scroll`, `canfa_wait_for_text`,
`canfa_history`, `canfa_windows`. A skill that explains the workflow is installed in
`/usr/share/canfa/skills/canfa/SKILL.md`. Needs `python`, which the package depends on.

## Configuration

`~/.config/canfa/config.json` is created on first run and re-read about every 3 seconds, so changes apply
without a restart. Press Ctrl+, to open it in your default editor.

```json
{
  "downloadFolder": "/home/you/Downloads",
  "searchEngine": "Google",
  "searchSuggestions": true,
  "keybindings": { "openConfig": "Ctrl+," }
}
```

Downloads go straight to `downloadFolder` with no dialog.

## Status

Early. Known gaps:

- The tab strip is hidden with CSS, not yet removed from the code.
- Firefox account and Sync have no visible entry point yet.
- Extension popups were not verified to open from the Extensions submenu.
- The Ctrl+, keybinding was not verified in a real window.
- Still uses the Firefox Nightly name and icon.
- The WebAssembly sandbox is disabled in the CI build (documented security debt).

## Building

Everything lives in `.github/`: the pinned upstream commit, the removal list and patch, the build
configuration, the workflow and the Arch packaging. The workflow fetches the pinned Firefox commit, applies
the removal and the patch, builds on GitHub runners, and publishes Arch packages. Details and the full
change history are in [`.github/docs/`](.github/docs/).

- [Specification](.github/docs/SPEC.md)
- [Changelog](.github/docs/CHANGELOG.md)
