#!/usr/bin/env zsh
# netutil.sh — macOS network utility script

# ── Colors ────────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ── Helpers ───────────────────────────────────────────────────────────────────
header() { echo "\n${BOLD}${CYAN}── $1 ──${RESET}"; }
ok()     { echo "${GREEN}✔ $1${RESET}"; }
warn()   { echo "${YELLOW}⚠ $1${RESET}"; }
err()    { echo "${RED}✘ $1${RESET}"; }

# ── Functions ─────────────────────────────────────────────────────────────────

show_local_ip() {
  header "Local IP Addresses"
  # Active interfaces with IPs
  ifconfig | awk '
    /^[a-z]/ { iface = $1 }
    /inet / && !/127\.0\.0\.1/ {
      printf "  %-12s %s\n", iface, $2
    }
  '
}

show_public_ip() {
  header "Public IP"
  local ip
  ip=$(curl -sf --max-time 5 https://api.ipify.org) || { err "Could not reach ipify.org"; return; }
  ok "$ip"
}

flush_dns() {
  header "Flush DNS Cache"
  sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder
  ok "DNS cache flushed"
}

ping_test() {
  header "Ping Test"
  local targets=("1.1.1.1" "8.8.8.8" "github.com")
  for t in "${targets[@]}"; do
    local result
    result=$(ping -c 3 -q "$t" 2>/dev/null | tail -1)
    if [[ $? -eq 0 ]]; then
      ok "$t — $result"
    else
      err "$t — unreachable"
    fi
  done
}

ping_custom() {
  header "Custom Ping"
  echo -n "  Host to ping: "
  read -r host
  ping -c 4 "$host"
}

trace_route() {
  header "Traceroute"
  echo -n "  Target host: "
  read -r host
  traceroute "$host"
}

check_port() {
  header "Check Open Port"
  echo -n "  Host: "
  read -r host
  echo -n "  Port: "
  read -r port
  if nc -z -w 5 "$host" "$port" 2>/dev/null; then
    ok "$host:$port is open"
  else
    err "$host:$port is closed or unreachable"
  fi
}

ssh_test() {
  header "Test SSH Connection"
  echo -n "  user@host: "
  read -r target
  ssh -o BatchMode=yes -o ConnectTimeout=5 "$target" exit 2>/dev/null
  if [[ $? -eq 0 ]]; then
    ok "SSH to $target succeeded"
  else
    warn "SSH to $target failed or requires password (key auth test only)"
  fi
}

show_dns() {
  header "Current DNS Servers"
  scutil --dns | grep "nameserver\[" | sort -u | sed 's/^/  /'
}

show_routes() {
  header "Routing Table (default gateway)"
  netstat -rn | grep -E "^default|^0\.0\.0\.0" | sed 's/^/  /'
}

show_listening_ports() {
  header "Listening Ports (local)"
  sudo lsof -iTCP -iUDP -sTCP:LISTEN -P -n 2>/dev/null | awk 'NR==1 || /LISTEN/' | sed 's/^/  /'
}

wifi_info() {
  header "Wi-Fi Info"
  local airport="/System/Library/PrivateFrameworks/Apple80211.framework/Versions/Current/Resources/airport"
  if [[ -x "$airport" ]]; then
    "$airport" -I | sed 's/^/  /'
  else
    warn "airport binary not found (may have moved in your macOS version)"
    networksetup -getinfo Wi-Fi | sed 's/^/  /'
  fi
}

# ── Menu ──────────────────────────────────────────────────────────────────────

show_menu() {
  echo "\n${BOLD}netutil — macOS Network Utility${RESET}"
  echo "────────────────────────────────"
  echo "  1) Local IP addresses"
  echo "  2) Public IP"
  echo "  3) DNS servers"
  echo "  4) Wi-Fi info"
  echo "  5) Ping common targets (1.1.1.1, 8.8.8.8, github.com)"
  echo "  6) Ping custom host"
  echo "  7) Traceroute"
  echo "  8) Check if port is open"
  echo "  9) Test SSH connection (key auth)"
  echo " 10) Show routing table"
  echo " 11) Show listening ports"
  echo " 12) Flush DNS cache"
  echo "  q) Quit"
  echo ""
  echo -n "Choice: "
}

main() {
  while true; do
    show_menu
    read -r choice
    case "$choice" in
      1)  show_local_ip ;;
      2)  show_public_ip ;;
      3)  show_dns ;;
      4)  wifi_info ;;
      5)  ping_test ;;
      6)  ping_custom ;;
      7)  trace_route ;;
      8)  check_port ;;
      9)  ssh_test ;;
      10) show_routes ;;
      11) show_listening_ports ;;
      12) flush_dns ;;
      q|Q) echo "\nBye.\n"; exit 0 ;;
      *)  warn "Invalid choice" ;;
    esac
  done
}

main