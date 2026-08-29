#!/usr/bin/env bash
set -euo pipefail

BASE="$HOME/cyberdeck-toolbox"
TUI="$BASE/cyber-frame-tui.sh"
GTK_APP="$BASE/cyber-frame-gtk.py"

if [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ] && [ -x "$GTK_APP" ]; then
  exec python3 "$GTK_APP"
fi

if [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ] && command -v gnome-terminal >/dev/null 2>&1; then
  exec gnome-terminal --geometry=112x38 --title="Cyber Frame" -- "$TUI"
fi

if [ -t 0 ] && [ -t 1 ]; then
  exec "$TUI"
fi

exec "$TUI"
