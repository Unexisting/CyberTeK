#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0

while IFS= read -r -d '' script; do
  if ! bash -n "$script"; then fail=1; fi
done < <(find "$ROOT" -type f -name '*.sh' -print0)

python3 - "$ROOT/cyberdeck-toolbox/cyber-frame-gtk.py" <<'PY'
import ast
import pathlib
import sys
ast.parse(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
PY

if command -v gcc >/dev/null 2>&1; then
  while IFS= read -r -d '' source; do
    gcc -Wall -Wextra -fsyntax-only "$source"
  done < <(find "$ROOT/cyberdeck-toolbox" -type f -name '*.c' -print0)
fi

unzip -t "$ROOT/hardware/CyberTeK-enclosure.3mf" >/dev/null

if rg -n '/home/orangepi|VM[0-9]{4,}|wpa_passphrase=[[:alnum:]]{8}' "$ROOT" \
    --glob '!scripts/validate-release.sh' --glob '!artifacts/**'; then
  echo "Potential private or hard-coded configuration found." >&2
  fail=1
fi

if [ "$fail" -ne 0 ]; then
  echo "Validation failed." >&2
  exit 1
fi

echo "Validation passed: shell, Python, C and 3MF checks completed."
