#!/bin/sh
# Canfa installer for Arch Linux (x86_64, aarch64).
#   install or update:  curl -fsSL https://raw.githubusercontent.com/zamkara/canfa/main/.github/install.sh | sh
#   uninstall:          curl -fsSL https://raw.githubusercontent.com/zamkara/canfa/main/.github/install.sh | sh -s uninstall
set -eu

REPO=zamkara/canfa
ACTION=${1:-install}

case "$(uname -m)" in
  x86_64) ARCH=x86_64 ;;
  aarch64) ARCH=aarch64 ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

command -v pacman >/dev/null 2>&1 || { echo "Canfa is packaged for Arch Linux only." >&2; exit 1; }

case "$ACTION" in
  install | update)
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    api="https://api.github.com/repos/$REPO/releases"
    url=$(curl -fsSL "$api" | grep -o "https://[^\"]*${ARCH}\.pkg\.tar\.zst" | head -n 1)
    [ -n "$url" ] || { echo "No release found for $ARCH." >&2; exit 1; }
    sums=$(dirname "$url")/SHA256SUMS
    pkg=$tmp/$(basename "$url")
    curl -fL --progress-bar -o "$pkg" "$url"
    curl -fsSL -o "$tmp/SHA256SUMS" "$sums"
    name=$(basename "$pkg")
    awk -v n="$name" '{ f = $2; sub(".*/", "", f); if (f == n) print $1 "  " n }' "$tmp/SHA256SUMS" > "$tmp/check"
    [ -s "$tmp/check" ] || { echo "No checksum for $name in SHA256SUMS." >&2; exit 1; }
    (cd "$tmp" && sha256sum -c check)
    sudo pacman -U --noconfirm "$pkg"
    echo "Canfa installed. Run: canfa"
    ;;
  uninstall)
    sudo pacman -Rns --noconfirm canfa
    rm -rf "$HOME/.config/canfa" "$HOME/.cache/canfa"
    echo "Canfa removed, including ~/.config/canfa and ~/.cache/canfa."
    ;;
  *)
    echo "Usage: install.sh [install|update|uninstall]" >&2
    exit 1
    ;;
esac
