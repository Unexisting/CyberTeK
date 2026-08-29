#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  exec sudo -E "$0" "$@"
fi

clear || true
printf '\033[1;36mRestore normal Wi-Fi\033[0m\n\n'
nmcli radio wifi on

mapfile -t connections < <(nmcli -t -f NAME,TYPE connection show | awk -F: '$2 ~ /wireless|wifi|802-11-wireless/ {print $1}')
if [ "${#connections[@]}" -eq 0 ]; then
  echo "No saved Wi-Fi connection was found. Use NetworkManager to create one."
  exit 1
fi

printf 'Saved connections:\n'
for i in "${!connections[@]}"; do printf '  %d) %s\n' "$((i + 1))" "${connections[$i]}"; done
read -r -p 'Select a connection number: ' selection
[[ "$selection" =~ ^[0-9]+$ ]] || { echo "Invalid selection." >&2; exit 1; }
index=$((selection - 1))
[ "$index" -ge 0 ] && [ "$index" -lt "${#connections[@]}" ] || { echo "Invalid selection." >&2; exit 1; }

WIFI_NAME="${connections[$index]}"
nmcli connection modify "$WIFI_NAME" connection.autoconnect yes
nmcli connection up "$WIFI_NAME"
nmcli device status
