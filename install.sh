#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$HOME/.local/share/applications"

install -d "$HOME/cyberdeck-toolbox" "$HOME/local-ai-agent" "$APP_DIR"
cp -a "$ROOT/cyberdeck-toolbox/." "$HOME/cyberdeck-toolbox/"
cp -a "$ROOT/local-ai-agent/." "$HOME/local-ai-agent/"

for file in download-offline-internet.sh install-field-it-tools.sh install-offline-maps.sh install-touch-keyboard.sh offline-internet-browser.sh; do
  install -m 0755 "$ROOT/$file" "$HOME/$file"
done

find "$HOME/cyberdeck-toolbox" "$HOME/local-ai-agent" -type f -name '*.sh' -exec chmod 0755 {} +
chmod 0755 "$HOME/cyberdeck-toolbox/cyber-frame-gtk.py"

sed "s|@HOME@|$HOME|g" "$ROOT/Desktop/Cyber Frame.desktop" > "$APP_DIR/cyber-frame.desktop"
chmod 0644 "$APP_DIR/cyber-frame.desktop"

printf 'CyberTeK installed for %s.\n' "$USER"
printf 'Launch Cyber Frame from the application menu or run:\n  %s\n' "$HOME/cyberdeck-toolbox/cyber-frame.sh"
