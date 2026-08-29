#!/usr/bin/env bash
set -u

TITLE="Cyber Frame"
BASE="$HOME/cyberdeck-toolbox"
LOG_DIR="$BASE/logs"
mkdir -p "$LOG_DIR"

ESC="$(printf '\033')"
RESET="${ESC}[0m"
BOLD="${ESC}[1m"
DIM="${ESC}[2m"
CYAN="${ESC}[38;5;51m"
BLUE="${ESC}[38;5;39m"
PINK="${ESC}[38;5;213m"
GREEN="${ESC}[38;5;85m"
AMBER="${ESC}[38;5;222m"
RED="${ESC}[38;5;203m"
WHITE="${ESC}[38;5;255m"

cleanup() {
  printf '%b' "${ESC}[?25h${RESET}"
}
trap cleanup EXIT

need() {
  command -v "$1" >/dev/null 2>&1
}

pause() {
  printf '\n%b' "${DIM}Press Enter to return to Cyber Frame...${RESET}"
  read -r _
}

run_term() {
  local title="$1"
  shift
  if need gnome-terminal && [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
    gnome-terminal --title="$title" -- bash -lc "$*; echo; read -r -p 'Press Enter to close...'" >/dev/null 2>&1 &
  else
    bash -lc "$*"
    pause
  fi
}

open_offline_internet() {
  "$HOME/offline-internet-browser.sh" "http://box.lan/kiwix/" >/dev/null 2>&1 &
}

open_local_ai() {
  if [ -x "$HOME/local-ai-agent/local-ai-agent.sh" ]; then
    run_term "Cyber Frame - Local AI" "'$HOME/local-ai-agent/local-ai-agent.sh'"
  else
    run_term "Cyber Frame - Ollama" "ollama run qwen2.5-coder:14b"
  fi
}

status_line() {
  local iiab="READY" ollama="CHECK" npu="CHECK" gpu="CHECK"
  [ -e /dev/aipu ] && npu="READY"
  [ -e /dev/mali0 ] && gpu="READY"
  if ss -ltn 2>/dev/null | grep -q ':11434 '; then
    ollama="READY"
  fi
  printf '%bIIAB%b %s   %bAI%b %s   %bNPU%b %s   %bGPU%b %s%b\n' \
    "$CYAN" "$RESET" "$iiab" "$PINK" "$RESET" "$ollama" "$GREEN" "$RESET" "$npu" "$AMBER" "$RESET" "$gpu" "$RESET"
}

boot_anim() {
  clear
  printf '%b' "${ESC}[?25l"
  printf '\n\n'
  printf '        %b%s%b\n' "$CYAN$BOLD" "CYBER FRAME" "$RESET"
  printf '        %b' "$DIM"
  local frames=("[=         ]" "[===       ]" "[=====     ]" "[=======   ]" "[========= ]" "[==========]")
  local f
  for f in "${frames[@]}"; do
    printf '\r        initializing %s' "$f"
    sleep 0.045
  done
  printf '%b\n' "$RESET"
}

card_line() {
  local key="$1" label="$2" desc="$3" color="$4"
  printf '%b|%b %b%2s%b  %-18s %b|%b %-23s %b|%b\n' \
    "$color" "$RESET" "$BOLD$WHITE" "$key" "$RESET" "$label" "$color" "$DIM" "$desc" "$color" "$RESET"
}

card_pair() {
  local k1="$1" l1="$2" d1="$3" c1="$4"
  local k2="$5" l2="$6" d2="$7" c2="$8"
  printf '  %b+------------------------+-------------------------+%b  %b+------------------------+-------------------------+%b\n' "$c1" "$RESET" "$c2" "$RESET"
  printf '  '
  card_line "$k1" "$l1" "$d1" "$c1"
  printf '  '
  card_line "$k2" "$l2" "$d2" "$c2"
  printf '  %b+------------------------+-------------------------+%b  %b+------------------------+-------------------------+%b\n' "$c1" "$RESET" "$c2" "$RESET"
}

single_card() {
  local key="$1" label="$2" desc="$3" color="$4"
  printf '  %b+------------------------+-------------------------+%b\n' "$color" "$RESET"
  printf '  '
  card_line "$key" "$label" "$desc" "$color"
  printf '  %b+------------------------+-------------------------+%b\n' "$color" "$RESET"
}

draw_menu() {
  clear
  printf '%b' "$RESET"
  printf '\n%b%s%b\n' "$CYAN$BOLD" "  _______      __              ______                         " "$RESET"
  printf '%b%s%b\n' "$CYAN$BOLD" " / ___/ /_  __/ /_  ___  _____/ ____/________ _____ ___  ___  " "$RESET"
  printf '%b%s%b\n' "$PINK$BOLD" " \\__ \\/ / / / __ \\/ _ \\/ ___/ /_  / ___/ __ |/ __ |__ \\/ _ \\ " "$RESET"
  printf '%b%s%b\n' "$PINK$BOLD" "___/ / /_/ / /_/ /  __/ /  / __/ / /  / /_/ / / / / / /  __/ " "$RESET"
  printf '%b%s%b\n' "$CYAN$BOLD" "/____/\\__, /_.___/\\___/_/  /_/   /_/   \\__,_/_/ /_/ /_/\\___/  " "$RESET"
  printf '%b%s%b\n\n' "$CYAN$BOLD" "     /____/                                                     " "$RESET"
  printf '  '
  status_line
  printf '\n'
  printf '  %b%s%b\n\n' "$DIM" "Type a number or letter, then press Enter." "$RESET"

  card_pair "1" "Offline Internet" "IIAB / Kiwix library" "$CYAN" "2" "Local AI Agent" "Ollama workflow" "$PINK"
  printf '\n'
  card_pair "3" "Network Scan" "Authorized discovery" "$GREEN" "4" "Diagnostics" "System and drivers" "$BLUE"
  printf '\n'
  card_pair "5" "Security Audit" "Authorized audit" "$AMBER" "6" "Recovery" "Disk rescue tools" "$CYAN"
  printf '\n'
  card_pair "7" "Accelerators" "CPU RAM GPU NPU" "$GREEN" "8" "Classic Menu" "Full terminal menu" "$PINK"
  printf '\n'
  card_pair "9" "Install Tools" "Refresh packages" "$AMBER" "L" "Logs" "Saved reports" "$BLUE"
  printf '\n'
  single_card "Q" "Quit" "Close Cyber Frame" "$RED"
  printf '\n'
}

network_scan() {
  local target
  printf '%bAuthorized CIDR/range%b [192.168.0.0/24]: ' "$GREEN" "$RESET"
  read -r target
  target="${target:-192.168.0.0/24}"
  run_term "Cyber Frame - Network Scan" "if command -v nmap >/dev/null 2>&1; then nmap -sn '$target'; else echo 'nmap is missing. Use Install Tools first.'; fi"
}

diagnostics() {
  run_term "Cyber Frame - Diagnostics" "cat /etc/os-release; echo; uname -a; echo; lscpu 2>/dev/null; echo; free -h; echo; lsblk -f; echo; ip -brief addr; echo; ss -tulpen"
}

security_audit() {
  run_term "Cyber Frame - Security Audit" "echo 'Use only on systems you own or have permission to test.'; echo; if command -v lynis >/dev/null 2>&1; then sudo lynis audit system; else echo 'lynis is missing. Use Install Tools first.'; fi"
}

recovery() {
  run_term "Cyber Frame - Recovery" "echo 'Disk and recovery overview'; echo; lsblk -f; echo; echo 'Available recovery tools:'; command -v testdisk photorec ddrescue ntfsfix smartctl 2>/dev/null || true"
}

accelerators() {
  run_term "Cyber Frame - Accelerators" "echo '== Devices =='; ls -l /dev/aipu /dev/mali0 /dev/dri/renderD* 2>/dev/null || true; echo; echo '== Modules =='; lsmod | grep -Ei 'aipu|mali|npu|drm' || true; echo; echo '== Memory =='; free -h; echo; echo '== Ollama models =='; ollama list 2>/dev/null || true"
}

install_tools() {
  run_term "Cyber Frame - Install Tools" "sudo apt-get update && sudo apt-get install -y nmap arp-scan tcpdump tshark mtr-tiny whois netcat-openbsd socat lynis clamav smartmontools lshw inxi testdisk gddrescue chntpw dislocker exfatprogs ntfs-3g usbutils pciutils"
}

open_logs() {
  if need xdg-open; then
    xdg-open "$LOG_DIR" >/dev/null 2>&1 &
  else
    printf '%bLogs:%b %s\n' "$CYAN" "$RESET" "$LOG_DIR"
    pause
  fi
}

main() {
  boot_anim
  while true; do
    draw_menu
    printf '  %bCyber Frame >%b ' "$CYAN$BOLD" "$RESET"
    read -r choice
    case "${choice^^}" in
      1) open_offline_internet ;;
      2) open_local_ai ;;
      3) network_scan ;;
      4) diagnostics ;;
      5) security_audit ;;
      6) recovery ;;
      7) accelerators ;;
      8) "$BASE/cyberdeck-toolbox.sh" ;;
      9) install_tools ;;
      L) open_logs ;;
      Q) exit 0 ;;
      *) printf '%bUnknown selection.%b\n' "$RED" "$RESET"; sleep 0.7 ;;
    esac
  done
}

main
