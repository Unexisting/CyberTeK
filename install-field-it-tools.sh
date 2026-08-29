#!/usr/bin/env bash
set -euo pipefail

echo "Cyber Frame Field IT Tools Installer"
echo
echo "This installs GUI and terminal tools for authorized field diagnosis:"
echo "  Wireshark, Remmina, FreeRDP, PuTTY, HTTPie, SMB/SNMP tools,"
echo "  netdiscover, traceroute, MTR, iperf3, and disk utilities."
echo
echo "You will be asked for your sudo password."
echo

sudo -v

echo "Configuring Wireshark capture permissions..."
echo "wireshark-common wireshark-common/install-setuid boolean true" | sudo debconf-set-selections

sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
  wireshark tshark nmap arp-scan netdiscover traceroute mtr-tiny iperf3 \
  remmina freerdp2-x11 putty httpie curl wget whois dnsutils netcat-openbsd socat \
  smbclient cifs-utils nbtscan snmp onesixtyone \
  gparted gnome-disk-utility smartmontools testdisk gddrescue chntpw \
  dislocker exfatprogs ntfs-3g usbutils pciutils lshw inxi lynis clamav

if getent group wireshark >/dev/null 2>&1; then
  sudo usermod -aG wireshark "$USER"
fi

echo
echo "Done."
echo
echo "Important: log out and back in before normal Wireshark capture permissions fully apply."
echo "Until then, terminal captures can still use sudo tcpdump/tshark."
