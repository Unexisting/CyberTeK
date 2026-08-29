#!/usr/bin/env bash
set -u

TITLE="Cyber Frame"
LOG_DIR="$HOME/cyberdeck-toolbox/logs"
mkdir -p "$LOG_DIR"

pause() {
  echo
  read -r -p "Press Enter to return to the menu..."
}

need() {
  command -v "$1" >/dev/null 2>&1
}

run_log() {
  local name="$1"
  shift
  local stamp out
  stamp="$(date +%Y%m%d-%H%M%S)"
  out="$LOG_DIR/${stamp}-${name}.log"
  echo "Logging to: $out"
  echo "$ $*" | tee "$out"
  "$@" 2>&1 | tee -a "$out"
  pause
}

msg() {
  whiptail --title "$TITLE" --msgbox "$1" 18 76
}

input() {
  whiptail --title "$TITLE" --inputbox "$1" 10 76 "$2" 3>&1 1>&2 2>&3
}

install_tools() {
  cat <<'EOF'
This installs common diagnostic and authorized security-audit tools:

  nmap arp-scan tcpdump tshark mtr-tiny whois netcat-openbsd socat
  lynis clamav smartmontools lshw inxi testdisk gddrescue chntpw
  dislocker exfatprogs ntfs-3g usbutils pciutils

You will be asked for your sudo password.
EOF
  echo
  read -r -p "Install these packages now? [y/N] " ans
  case "$ans" in
    y|Y|yes|YES)
      sudo apt-get update
      sudo apt-get install -y \
        nmap arp-scan tcpdump tshark mtr-tiny whois netcat-openbsd socat \
        lynis clamav smartmontools lshw inxi testdisk gddrescue chntpw \
        dislocker exfatprogs ntfs-3g usbutils pciutils
      ;;
  esac
  pause
}

tool_status() {
  local tools=(
    nmap arp-scan tcpdump tshark iperf3 mtr dig whois curl wget ssh rsync nc socat
    openssl lynis clamscan smartctl lsusb lspci lshw inxi dmidecode journalctl dmesg
    fsck testdisk photorec ddrescue chntpw dislocker ntfsfix
  )
  for t in "${tools[@]}"; do
    if need "$t"; then
      printf "%-14s %s\n" "$t" "$(command -v "$t")"
    else
      printf "%-14s %s\n" "$t" "missing"
    fi
  done
  pause
}

show_interfaces() {
  {
    echo "Hostname: $(hostname 2>/dev/null || true)"
    echo
    ip -brief addr 2>/dev/null || true
    echo
    ip route 2>/dev/null || true
    echo
    resolvectl status 2>/dev/null || cat /etc/resolv.conf
  } | less -R
}

ping_target() {
  local target
  target="$(input "Host/IP to ping:" "8.8.8.8")" || return
  run_log "ping-${target//[^A-Za-z0-9_.-]/_}" ping -c 5 "$target"
}

dns_lookup() {
  local target
  target="$(input "Domain to resolve:" "example.com")" || return
  if need dig; then
    run_log "dns-${target//[^A-Za-z0-9_.-]/_}" dig "$target"
  else
    run_log "dns-${target//[^A-Za-z0-9_.-]/_}" getent hosts "$target"
  fi
}

nmap_ping_sweep() {
  local cidr
  cidr="$(input "Authorized CIDR/range to discover:" "192.168.0.0/24")" || return
  need nmap || { echo "nmap is missing. Use Install/Update Tools first."; pause; return; }
  run_log "nmap-ping-sweep" nmap -sn "$cidr"
}

nmap_service_scan() {
  local target
  target="$(input "Authorized host/IP to scan:" "192.168.0.1")" || return
  need nmap || { echo "nmap is missing. Use Install/Update Tools first."; pause; return; }
  run_log "nmap-service-${target//[^A-Za-z0-9_.-]/_}" nmap -sV -O --top-ports 100 "$target"
}

arp_discovery() {
  local iface
  iface="$(input "Interface for local ARP discovery:" "$(ip route 2>/dev/null | awk '/default/ {print $5; exit}')")" || return
  if need arp-scan; then
    run_log "arp-scan-$iface" sudo arp-scan --interface "$iface" --localnet
  else
    run_log "ip-neigh" ip neigh
  fi
}

tcpdump_capture() {
  local iface seconds
  iface="$(input "Interface to capture:" "$(ip route 2>/dev/null | awk '/default/ {print $5; exit}')")" || return
  seconds="$(input "Capture seconds:" "60")" || return
  need tcpdump || { echo "tcpdump is missing. Use Install/Update Tools first."; pause; return; }
  local stamp file
  stamp="$(date +%Y%m%d-%H%M%S)"
  file="$LOG_DIR/${stamp}-capture-${iface}.pcap"
  echo "Saving packet capture to: $file"
  sudo timeout "$seconds" tcpdump -i "$iface" -w "$file"
  ls -lh "$file"
  pause
}

iperf_server() {
  need iperf3 || { echo "iperf3 is missing. Use Install/Update Tools first."; pause; return; }
  echo "Starting iperf3 server. Stop with Ctrl+C."
  iperf3 -s
  pause
}

iperf_client() {
  local target
  target="$(input "iperf3 server IP/host:" "192.168.0.1")" || return
  need iperf3 || { echo "iperf3 is missing. Use Install/Update Tools first."; pause; return; }
  run_log "iperf3-client-${target//[^A-Za-z0-9_.-]/_}" iperf3 -c "$target"
}

system_summary() {
  {
    echo "== OS =="
    cat /etc/os-release
    echo
    echo "== Kernel =="
    uname -a
    echo
    echo "== CPU/Mem =="
    lscpu 2>/dev/null || true
    free -h
    echo
    echo "== Block Devices =="
    lsblk -f
    echo
    echo "== USB =="
    lsusb 2>/dev/null || true
    echo
    echo "== PCI =="
    lspci 2>/dev/null || true
  } | less -R
}

journal_errors() {
  run_log "journal-errors" journalctl -p warning..alert -n 200 --no-pager
}

dmesg_errors() {
  run_log "dmesg-errors" sudo dmesg --level=err,warn
}

smart_check() {
  local dev
  dev="$(input "Disk device for SMART check:" "/dev/sda")" || return
  need smartctl || { echo "smartctl is missing. Use Install/Update Tools first."; pause; return; }
  run_log "smart-${dev//\//_}" sudo smartctl -a "$dev"
}

usb_pci_info() {
  {
    echo "== USB =="
    lsusb -tv 2>/dev/null || lsusb
    echo
    echo "== PCI =="
    lspci -nnk 2>/dev/null || lspci
  } | less -R
}

windows_driver_stager() {
  cat <<'EOF'
Linux cannot reliably inject Windows drivers the same way WinPE/DISM can.
This helper stages drivers onto an offline Windows volume so you can install
them from Windows Recovery/WinPE with:

  pnputil /add-driver C:\CyberdeckDrivers\*.inf /subdirs /install

or:

  dism /Image:C:\ /Add-Driver /Driver:C:\CyberdeckDrivers /Recurse

EOF
  local mount driver_src
  mount="$(input "Mounted Windows volume path:" "/mnt/windows")" || return
  driver_src="$(input "Folder containing driver .inf files:" "$HOME/Drivers")" || return
  if [ ! -d "$mount" ] || [ ! -d "$driver_src" ]; then
    echo "Missing directory. Mount the Windows partition and provide a driver folder."
    pause
    return
  fi
  sudo mkdir -p "$mount/CyberdeckDrivers"
  sudo rsync -avh "$driver_src"/ "$mount/CyberdeckDrivers"/
  cat <<EOF | sudo tee "$mount/CyberdeckDrivers/INSTALL_FROM_WINPE.txt" >/dev/null
Run from Windows Recovery or WinPE:

  pnputil /add-driver C:\\CyberdeckDrivers\\*.inf /subdirs /install

or:

  dism /Image:C:\\ /Add-Driver /Driver:C:\\CyberdeckDrivers /Recurse
EOF
  echo "Driver files staged at: $mount/CyberdeckDrivers"
  pause
}

rsync_backup() {
  local src dst
  src="$(input "Source path to back up:" "/mnt/source")" || return
  dst="$(input "Destination path:" "$HOME/recovery-backup")" || return
  mkdir -p "$dst"
  run_log "rsync-backup" rsync -aHAX --info=progress2 "$src"/ "$dst"/
}

disk_recovery_menu() {
  while true; do
    local choice
    choice=$(whiptail --title "$TITLE - Recovery" --menu "Recovery and repair tools" 20 78 10 \
      "1" "List disks and filesystems" \
      "2" "SMART disk health check" \
      "3" "NTFS quick repair: ntfsfix" \
      "4" "TestDisk partition recovery" \
      "5" "PhotoRec file recovery" \
      "6" "ddrescue disk/image rescue" \
      "7" "Stage Windows drivers to offline volume" \
      "8" "Rsync backup/copy" \
      "B" "Back" 3>&1 1>&2 2>&3) || return
    case "$choice" in
      1) lsblk -f | less -R ;;
      2) smart_check ;;
      3) local dev; dev="$(input "NTFS device to run ntfsfix on:" "/dev/sda1")" || break; run_log "ntfsfix-${dev//\//_}" sudo ntfsfix "$dev" ;;
      4) need testdisk && sudo testdisk || { echo "testdisk missing."; pause; } ;;
      5) need photorec && sudo photorec || { echo "photorec missing."; pause; } ;;
      6) need ddrescue || { echo "ddrescue missing."; pause; continue; }; echo "Example: sudo ddrescue -f -n /dev/sdX image.dd rescue.log"; pause ;;
      7) windows_driver_stager ;;
      8) rsync_backup ;;
      B) return ;;
    esac
  done
}

local_security_audit() {
  if need lynis; then
    run_log "lynis-audit" sudo lynis audit system
  else
    echo "lynis is missing. Use Install/Update Tools first."
    pause
  fi
}

malware_scan() {
  local path
  path="$(input "Path to scan with ClamAV:" "$HOME")" || return
  need clamscan || { echo "clamscan is missing. Use Install/Update Tools first."; pause; return; }
  run_log "clamscan" clamscan -r --bell "$path"
}

open_ports_local() {
  run_log "local-open-ports" ss -tulpen
}

authorized_note() {
  msg "This toolbox is for systems you own or have explicit permission to test. It does not include payload generation or malware tooling. Use the scan and audit tools only on authorized networks and devices."
}

offline_internet() {
  "$HOME/offline-internet-browser.sh" "http://box.lan/kiwix/" >/dev/null 2>&1 &
}

network_menu() {
  while true; do
    local choice
    choice=$(whiptail --title "$TITLE - Network" --menu "Network diagnostics and discovery" 22 78 12 \
      "1" "Show interfaces, routes, DNS" \
      "2" "Ping host" \
      "3" "DNS lookup" \
      "4" "Local ARP discovery" \
      "5" "Nmap ping sweep" \
      "6" "Nmap service/version scan" \
      "7" "Packet capture to .pcap" \
      "8" "iperf3 server" \
      "9" "iperf3 client" \
      "B" "Back" 3>&1 1>&2 2>&3) || return
    case "$choice" in
      1) show_interfaces ;;
      2) ping_target ;;
      3) dns_lookup ;;
      4) arp_discovery ;;
      5) nmap_ping_sweep ;;
      6) nmap_service_scan ;;
      7) tcpdump_capture ;;
      8) iperf_server ;;
      9) iperf_client ;;
      B) return ;;
    esac
  done
}

diagnostics_menu() {
  while true; do
    local choice
    choice=$(whiptail --title "$TITLE - Diagnostics" --menu "System diagnostics" 20 78 10 \
      "1" "System summary" \
      "2" "USB/PCI device and driver info" \
      "3" "Recent journal warnings/errors" \
      "4" "Kernel dmesg warnings/errors" \
      "5" "Local listening ports" \
      "6" "SMART disk check" \
      "B" "Back" 3>&1 1>&2 2>&3) || return
    case "$choice" in
      1) system_summary ;;
      2) usb_pci_info ;;
      3) journal_errors ;;
      4) dmesg_errors ;;
      5) open_ports_local ;;
      6) smart_check ;;
      B) return ;;
    esac
  done
}

security_menu() {
  while true; do
    local choice
    choice=$(whiptail --title "$TITLE - Security" --menu "Authorized audit tools" 20 78 10 \
      "1" "Authorization note" \
      "2" "Nmap service/version scan" \
      "3" "Local security audit with Lynis" \
      "4" "Packet capture to .pcap" \
      "5" "ClamAV malware scan" \
      "6" "Local open ports" \
      "B" "Back" 3>&1 1>&2 2>&3) || return
    case "$choice" in
      1) authorized_note ;;
      2) nmap_service_scan ;;
      3) local_security_audit ;;
      4) tcpdump_capture ;;
      5) malware_scan ;;
      6) open_ports_local ;;
      B) return ;;
    esac
  done
}

main_menu() {
  while true; do
    local choice
    choice=$(whiptail --title "$TITLE" --menu "Select a toolbox area" 22 78 12 \
      "1" "Network diagnostics and discovery" \
      "2" "System diagnostics" \
      "3" "Recovery and repair" \
      "4" "Authorized security audits" \
      "5" "Open Offline Internet" \
      "6" "Open Local AI Agent" \
      "7" "Installed/missing tool status" \
      "8" "Install/update toolbox packages" \
      "9" "Open logs folder path" \
      "Q" "Quit" 3>&1 1>&2 2>&3) || exit 0
    case "$choice" in
      1) network_menu ;;
      2) diagnostics_menu ;;
      3) disk_recovery_menu ;;
      4) security_menu ;;
      5) offline_internet ;;
      6) "$HOME/local-ai-agent/local-ai-agent.sh" ;;
      7) tool_status ;;
      8) clear; install_tools ;;
      9) echo "Logs are saved in: $LOG_DIR"; pause ;;
      Q) exit 0 ;;
    esac
  done
}

main_menu
