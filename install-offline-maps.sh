#!/usr/bin/env bash
set -euo pipefail

IIAB_DIR="/opt/iiab/iiab"
LOCAL_VARS="/etc/iiab/local_vars.yml"
BACKUP="/etc/iiab/local_vars.yml.$(date +%Y%m%d-%H%M%S).bak"

echo "Cyber Frame Offline Maps Installer"
echo
echo "This installs the IIAB OpenStreetMap vector map viewer."
echo "After this, use: http://box.lan/maps"
echo "Map pack installer: http://box.lan/osm-vector-maps/installer/"
echo

if [ ! -x "$IIAB_DIR/runrole" ]; then
  echo "ERROR: IIAB runrole not found at $IIAB_DIR/runrole"
  exit 1
fi

sudo -v

echo "Backing up $LOCAL_VARS to $BACKUP"
sudo cp "$LOCAL_VARS" "$BACKUP"

python3 - <<'PY' | sudo tee /tmp/cyber-frame-local-vars.yml >/dev/null
from pathlib import Path

path = Path("/etc/iiab/local_vars.yml")
lines = path.read_text().splitlines()
wanted = {
    "osm_vector_maps_install": "True",
    "osm_vector_maps_enabled": "True",
    "maps_install": "False",
    "maps_enabled": "False",
}
seen = set()
out = []
for line in lines:
    stripped = line.strip()
    if ":" in stripped and not stripped.startswith("#"):
        key = stripped.split(":", 1)[0].strip()
        if key in wanted:
            out.append(f"{key}: {wanted[key]}")
            seen.add(key)
            continue
    out.append(line)
for key, value in wanted.items():
    if key not in seen:
        out.append(f"{key}: {value}")
print("\n".join(out) + "\n")
PY

sudo cp /tmp/cyber-frame-local-vars.yml "$LOCAL_VARS"
sudo rm -f /tmp/cyber-frame-local-vars.yml

echo
echo "Installing IIAB map viewer and base world map..."
cd "$IIAB_DIR"
sudo ./runrole osm-vector-maps

if command -v iiab-update-menus >/dev/null 2>&1; then
  sudo iiab-update-menus || true
fi

echo
echo "Base maps are installed."
echo
echo "Open:"
echo "  http://box.lan/maps"
echo
echo "To install a detailed region pack, open:"
echo "  http://box.lan/osm-vector-maps/installer/"
echo
echo "Region sizes from the local catalog include:"
echo "  San Jose test:        30 MB"
echo "  Central America:      3.6 GB"
echo "  Oceania:              6.3 GB"
echo "  Middle East:          9.0 GB"
echo "  South America:        11.5 GB"
echo "  South Asia:           12.9 GB"
echo "  Africa:               15.9 GB"
echo "  North America:        24.1 GB"
echo "  Europe:               30.5 GB"
echo "  Entire World detail:  86.9 GB"
echo
echo "Done."
