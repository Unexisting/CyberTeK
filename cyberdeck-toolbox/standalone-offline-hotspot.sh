#!/usr/bin/env bash
set -euo pipefail

SSID="${CYBERTEK_SSID:-Internet in a Box}"
LAN_IP="${CYBERTEK_LAN_IP:-10.10.10.10}"
AP_IF="${CYBERTEK_AP_IF:-ap0}"
BR_IF="${CYBERTEK_BR_IF:-br0}"
WIFI_IF="${CYBERTEK_WIFI_IF:-}"
OPEN_AP="${CYBERTEK_OPEN_AP:-0}"

if [ "$(id -u)" -ne 0 ]; then
  exec sudo -E "$0" "$@"
fi

command -v nmcli >/dev/null || { echo "NetworkManager/nmcli is required." >&2; exit 1; }
command -v iw >/dev/null || { echo "iw is required." >&2; exit 1; }

if [ -z "$WIFI_IF" ]; then
  WIFI_IF="$(iw dev 2>/dev/null | awk '$1 == "Interface" {print $2; exit}')"
fi

case "$SSID" in *$'\n'*|*$'\r'*) echo "SSID must be one line." >&2; exit 1 ;; esac
escape_sed() {
  local value="$1"
  value="${value//\\/\\\\}"
  value="${value//&/\\&}"
  value="${value//|/\\|}"
  printf '%s' "$value"
}
if [ -z "$WIFI_IF" ]; then
  echo "No Wi-Fi interface detected. Set CYBERTEK_WIFI_IF and retry." >&2
  exit 1
fi

clear || true
printf '\033[1;36mCyberTeK standalone offline library\033[0m\n'
printf 'SSID: %s\nInterface: %s\n\n' "$SSID" "$WIFI_IF"

if [ "$OPEN_AP" = "1" ]; then
  printf 'WARNING: open access requested; anyone in radio range may connect.\n'
  read -r -p 'Type OPEN to confirm: ' confirmation
  [ "$confirmation" = "OPEN" ] || { echo "Cancelled."; exit 0; }
else
  read -r -s -p 'Enter a new WPA2 passphrase (8-63 characters): ' AP_PASSWORD
  printf '\n'
  case "$AP_PASSWORD" in *$'\n'*|*$'\r'*) echo "Passphrase must be one line." >&2; exit 1 ;; esac
  if [ "${#AP_PASSWORD}" -lt 8 ] || [ "${#AP_PASSWORD}" -gt 63 ]; then
    echo "Passphrase must contain 8-63 characters." >&2
    exit 1
  fi
  export CYBERTEK_AP_PASSWORD="$AP_PASSWORD"
fi

read -r -p 'Disconnect upstream Wi-Fi and start the offline hotspot? [y/N] ' confirm
case "$confirm" in y|Y|yes|YES) ;; *) echo "Cancelled."; exit 0 ;; esac

run() { printf '\033[1;34m>\033[0m %s\n' "$*"; "$@"; }

run nmcli radio wifi on
nmcli connection down Hotspot >/dev/null 2>&1 || true
nmcli connection modify Hotspot connection.autoconnect no >/dev/null 2>&1 || true

active_wifi="$(nmcli -t -f NAME,DEVICE connection show --active | awk -F: -v dev="$WIFI_IF" '$2 == dev {print $1; exit}')"
if [ -n "$active_wifi" ]; then
  nmcli connection modify "$active_wifi" connection.autoconnect no >/dev/null 2>&1 || true
  run nmcli connection down "$active_wifi"
fi

# IIAB normally provisions hostapd, dnsmasq, br0 and ap0. This helper checks
# that those objects exist and then restarts the already-configured services.
ip link show "$BR_IF" >/dev/null 2>&1 || { echo "Bridge $BR_IF is missing; finish IIAB network configuration first." >&2; exit 1; }
ip link show "$AP_IF" >/dev/null 2>&1 || { echo "AP interface $AP_IF is missing; finish IIAB network configuration first." >&2; exit 1; }

# Apply the requested SSID/security to a conventional hostapd configuration.
# A backup is kept on each change. Distro/IIAB layouts may differ.
HOSTAPD_CONF="${CYBERTEK_HOSTAPD_CONF:-/etc/hostapd/hostapd.conf}"
if [ -f "$HOSTAPD_CONF" ]; then
  cp -a "$HOSTAPD_CONF" "$HOSTAPD_CONF.cybertek.bak"
  safe_ssid="$(escape_sed "$SSID")"
  sed -i "s|^ssid=.*|ssid=$safe_ssid|" "$HOSTAPD_CONF"
  if [ "$OPEN_AP" = "1" ]; then
    sed -i '/^wpa=/d;/^wpa_passphrase=/d;/^wpa_key_mgmt=/d;/^rsn_pairwise=/d' "$HOSTAPD_CONF"
  else
    safe_password="$(escape_sed "$CYBERTEK_AP_PASSWORD")"
    sed -i "s|^wpa_passphrase=.*|wpa_passphrase=$safe_password|" "$HOSTAPD_CONF"
    grep -q '^wpa_passphrase=' "$HOSTAPD_CONF" || printf 'wpa=2\nwpa_passphrase=%s\nwpa_key_mgmt=WPA-PSK\nrsn_pairwise=CCMP\n' "$CYBERTEK_AP_PASSWORD" >> "$HOSTAPD_CONF"
  fi
fi
unset AP_PASSWORD CYBERTEK_AP_PASSWORD

run ip link set "$BR_IF" up
run ip addr replace "$LAN_IP/24" dev "$BR_IF"
run ip link set "$AP_IF" up
run ip link set "$AP_IF" master "$BR_IF"
run systemctl restart hostapd
run systemctl restart dnsmasq

printf '\n\033[1;32mOffline library hotspot is running.\033[0m\n'
printf 'Connect to "%s", then open http://box, http://box.lan or http://%s\n' "$SSID" "$LAN_IP"
systemctl --no-pager --quiet is-active hostapd && echo 'hostapd: active'
systemctl --no-pager --quiet is-active dnsmasq && echo 'dnsmasq: active'
