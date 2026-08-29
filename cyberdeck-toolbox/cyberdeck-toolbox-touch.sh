#!/usr/bin/env bash
set -u

TITLE="Cyber Frame"
BASE="$HOME/cyberdeck-toolbox"
CLI="$BASE/cyberdeck-toolbox.sh"
LOG_DIR="$BASE/logs"
mkdir -p "$LOG_DIR"

zen() {
  NO_AT_BRIDGE=1 zenity "$@" 2>/dev/null
}

term() {
  gnome-terminal --title="$1" -- bash -lc "$2; echo; read -r -p 'Press Enter to close...'" 2>/dev/null
}

ask() {
  zen --entry --title="$TITLE" --text="$1" --entry-text="$2" --width=520
}

info() {
  zen --info --title="$TITLE" --text="$1" --width=560
}

missing() {
  info "$1 is not installed. Open Install Tools from the menu first."
}

need() {
  command -v "$1" >/dev/null 2>&1
}

install_tools() {
  term "Install Toolbox Tools" "sudo apt-get update && sudo apt-get install -y nmap arp-scan tcpdump tshark mtr-tiny whois netcat-openbsd socat lynis clamav smartmontools lshw inxi testdisk gddrescue chntpw dislocker exfatprogs ntfs-3g usbutils pciutils"
}

open_offline_internet() {
  "$HOME/offline-internet-browser.sh" "http://box.lan/kiwix/" >/dev/null 2>&1 &
}

network_menu() {
  while true; do
    local choice target iface seconds
    choice=$(zen --list --title="$TITLE - Network" --width=760 --height=520 \
      --column="Action" --column="Description" \
      "Interfaces" "Show IP addresses, routes, and DNS" \
      "Ping" "Ping a host" \
      "DNS" "Resolve a domain" \
      "ARP" "Local network ARP discovery" \
      "Nmap Sweep" "Discover live hosts on an authorized CIDR/range" \
      "Nmap Services" "Service/version scan of an authorized host" \
      "Packet Capture" "Save a short packet capture to logs" \
      "iperf Server" "Start bandwidth-test server" \
      "iperf Client" "Run bandwidth test to server") || return
    case "$choice" in
      Interfaces) term "Interfaces" "ip -brief addr; echo; ip route; echo; resolvectl status 2>/dev/null || cat /etc/resolv.conf" ;;
      Ping) target=$(ask "Host/IP to ping:" "8.8.8.8") || continue; term "Ping $target" "ping -c 5 '$target'" ;;
      DNS) target=$(ask "Domain to resolve:" "example.com") || continue; term "DNS $target" "dig '$target' 2>/dev/null || getent hosts '$target'" ;;
      ARP) iface=$(ask "Interface for ARP scan:" "$(ip route 2>/dev/null | awk '/default/ {print $5; exit}')") || continue; need arp-scan && term "ARP Scan" "sudo arp-scan --interface '$iface' --localnet" || term "Neighbors" "ip neigh" ;;
      "Nmap Sweep") target=$(ask "Authorized CIDR/range:" "192.168.0.0/24") || continue; need nmap && term "Nmap Sweep" "nmap -sn '$target'" || missing nmap ;;
      "Nmap Services") target=$(ask "Authorized host/IP:" "192.168.0.1") || continue; need nmap && term "Nmap Services" "nmap -sV -O --top-ports 100 '$target'" || missing nmap ;;
      "Packet Capture") iface=$(ask "Interface:" "$(ip route 2>/dev/null | awk '/default/ {print $5; exit}')") || continue; seconds=$(ask "Capture seconds:" "60") || continue; need tcpdump && term "Packet Capture" "file='$LOG_DIR/capture-$(date +%Y%m%d-%H%M%S)-$iface.pcap'; echo Saving to \$file; sudo timeout '$seconds' tcpdump -i '$iface' -w \$file; ls -lh \$file" || missing tcpdump ;;
      "iperf Server") need iperf3 && term "iperf3 Server" "iperf3 -s" || missing iperf3 ;;
      "iperf Client") target=$(ask "iperf3 server IP/host:" "192.168.0.1") || continue; need iperf3 && term "iperf3 Client" "iperf3 -c '$target'" || missing iperf3 ;;
    esac
  done
}

diagnostics_menu() {
  while true; do
    local choice dev
    choice=$(zen --list --title="$TITLE - Diagnostics" --width=760 --height=500 \
      --column="Action" --column="Description" \
      "System Summary" "OS, kernel, CPU, memory, disks" \
      "USB and PCI" "Connected devices and driver info" \
      "Journal Errors" "Recent system warnings/errors" \
      "Kernel Errors" "dmesg warnings/errors" \
      "Open Ports" "Local listening TCP/UDP ports" \
      "SMART Disk" "Disk health report") || return
    case "$choice" in
      "System Summary") term "System Summary" "cat /etc/os-release; echo; uname -a; echo; lscpu 2>/dev/null; echo; free -h; echo; lsblk -f" ;;
      "USB and PCI") term "USB and PCI" "lsusb -tv 2>/dev/null || lsusb; echo; lspci -nnk 2>/dev/null || lspci" ;;
      "Journal Errors") term "Journal Errors" "journalctl -p warning..alert -n 200 --no-pager" ;;
      "Kernel Errors") term "Kernel Errors" "sudo dmesg --level=err,warn" ;;
      "Open Ports") term "Open Ports" "ss -tulpen" ;;
      "SMART Disk") dev=$(ask "Disk device:" "/dev/sda") || continue; need smartctl && term "SMART $dev" "sudo smartctl -a '$dev'" || missing smartctl ;;
    esac
  done
}

recovery_menu() {
  while true; do
    local choice dev mount src dst
    choice=$(zen --list --title="$TITLE - Recovery" --width=760 --height=520 \
      --column="Action" --column="Description" \
      "List Disks" "Show disks and filesystems" \
      "NTFS Fix" "Run ntfsfix on an NTFS partition" \
      "TestDisk" "Partition recovery" \
      "PhotoRec" "File recovery" \
      "Driver Stager" "Copy Windows drivers to offline Windows volume" \
      "Backup Copy" "Rsync copy from source to destination") || return
    case "$choice" in
      "List Disks") term "Disks" "lsblk -f" ;;
      "NTFS Fix") dev=$(ask "NTFS device:" "/dev/sda1") || continue; term "NTFS Fix" "sudo ntfsfix '$dev'" ;;
      "TestDisk") need testdisk && term "TestDisk" "sudo testdisk" || missing testdisk ;;
      "PhotoRec") need photorec && term "PhotoRec" "sudo photorec" || missing photorec ;;
      "Driver Stager") mount=$(ask "Mounted Windows volume path:" "/mnt/windows") || continue; src=$(ask "Driver folder containing .inf files:" "$HOME/Drivers") || continue; term "Stage Drivers" "sudo mkdir -p '$mount/CyberdeckDrivers'; sudo rsync -avh '$src/' '$mount/CyberdeckDrivers/'; printf '%s\n' 'Run from WinPE: pnputil /add-driver C:\\CyberdeckDrivers\\*.inf /subdirs /install' | sudo tee '$mount/CyberdeckDrivers/INSTALL_FROM_WINPE.txt'" ;;
      "Backup Copy") src=$(ask "Source path:" "/mnt/source") || continue; dst=$(ask "Destination path:" "$HOME/recovery-backup") || continue; term "Rsync Backup" "mkdir -p '$dst'; rsync -aHAX --info=progress2 '$src/' '$dst/'" ;;
    esac
  done
}

security_menu() {
  while true; do
    local choice target path
    choice=$(zen --list --title="$TITLE - Authorized Security" --width=760 --height=500 \
      --column="Action" --column="Description" \
      "Rules" "Show authorization note" \
      "Nmap Services" "Service/version scan of an authorized host" \
      "Lynis Audit" "Local Linux security audit" \
      "ClamAV Scan" "Malware scan a folder" \
      "Open Ports" "Local listening services") || return
    case "$choice" in
      Rules) info "Use these tools only on systems and networks you own or have explicit written permission to test. Payload/malware generation is not included." ;;
      "Nmap Services") target=$(ask "Authorized host/IP:" "192.168.0.1") || continue; need nmap && term "Nmap Services" "nmap -sV -O --top-ports 100 '$target'" || missing nmap ;;
      "Lynis Audit") need lynis && term "Lynis Audit" "sudo lynis audit system" || missing lynis ;;
      "ClamAV Scan") path=$(ask "Path to scan:" "$HOME") || continue; need clamscan && term "ClamAV Scan" "clamscan -r --bell '$path'" || missing clamscan ;;
      "Open Ports") term "Open Ports" "ss -tulpen" ;;
    esac
  done
}

main_menu() {
  while true; do
    local choice
    choice=$(zen --list --title="$TITLE" --width=780 --height=560 \
      --column="Area" --column="What it does" \
      "Network" "Discovery, scans, packet capture, bandwidth tests" \
      "Diagnostics" "System, driver, disk, logs, ports" \
      "Recovery" "Disk repair, recovery, driver staging, backups" \
      "Security Audit" "Authorized scans and local audits" \
      "Offline Internet" "Open local IIAB library with browser navigation" \
      "Local AI Agent" "Open offline AI chat and file-editing agent" \
      "Terminal Menu" "Open full keyboard terminal menu" \
      "Install Tools" "Install/update toolbox packages" \
      "Logs" "Open logs folder") || exit 0
    case "$choice" in
      Network) network_menu ;;
      Diagnostics) diagnostics_menu ;;
      Recovery) recovery_menu ;;
      "Security Audit") security_menu ;;
      "Offline Internet") open_offline_internet ;;
      "Local AI Agent") "$HOME/local-ai-agent/local-ai-agent-touch.sh" >/dev/null 2>&1 & ;;
      "Terminal Menu") gnome-terminal --title="$TITLE" -- "$CLI" ;;
      "Install Tools") install_tools ;;
      Logs) xdg-open "$LOG_DIR" >/dev/null 2>&1 & ;;
    esac
  done
}

main_menu
