#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$ROOT/artifacts"
STAMP="$(date -u +%Y%m%d-%H%M%S)"
NAME="cybertek-v0.1.0-$STAMP"
STAGE="$(mktemp -d)"

cleanup() {
  rm -rf "$STAGE"
}
trap cleanup EXIT

mkdir -p "$OUT_DIR" "$STAGE/$NAME"

copy_path() {
  local path="$1"
  if [ -e "$ROOT/$path" ]; then
    mkdir -p "$STAGE/$NAME/$(dirname "$path")"
    cp -a "$ROOT/$path" "$STAGE/$NAME/$path"
  fi
}

copy_path README.md
copy_path LICENSE
copy_path CONTRIBUTING.md
copy_path SECURITY.md
copy_path CHANGELOG.md
copy_path .gitignore
copy_path docs
copy_path hardware
copy_path scripts
copy_path install.sh
copy_path cyberdeck-toolbox
copy_path local-ai-agent
copy_path install-field-it-tools.sh
copy_path install-offline-maps.sh
copy_path install-touch-keyboard.sh
copy_path download-offline-internet.sh
copy_path offline-internet-browser.sh
copy_path "Desktop/Cyber Frame.desktop"

find "$STAGE/$NAME" -type d -name __pycache__ -prune -exec rm -rf {} +
find "$STAGE/$NAME" -type f \( -name '*.pyc' -o -name '*.log' \) -delete

chmod +x "$STAGE/$NAME"/scripts/*.sh 2>/dev/null || true
chmod +x "$STAGE/$NAME"/*.sh 2>/dev/null || true
chmod +x "$STAGE/$NAME"/cyberdeck-toolbox/*.sh 2>/dev/null || true
chmod +x "$STAGE/$NAME"/cyberdeck-toolbox/*.py 2>/dev/null || true
chmod +x "$STAGE/$NAME"/local-ai-agent/*.sh 2>/dev/null || true

tar -C "$STAGE" -czf "$OUT_DIR/$NAME.tar.gz" "$NAME"

printf 'Created artifact:\n%s\n' "$OUT_DIR/$NAME.tar.gz"
