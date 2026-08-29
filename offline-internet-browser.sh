#!/usr/bin/env bash
set -euo pipefail

URL="${1:-http://box.lan/kiwix/}"

if command -v brave-origin >/dev/null 2>&1; then
  exec brave-origin \
    --new-window \
    --user-data-dir="$HOME/.local/share/offline-internet-browser" \
    "$URL"
fi

if command -v brave-browser >/dev/null 2>&1; then
  exec brave-browser \
    --new-window \
    --user-data-dir="$HOME/.local/share/offline-internet-browser" \
    "$URL"
fi

exec xdg-open "$URL"
