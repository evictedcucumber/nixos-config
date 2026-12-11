#!/usr/bin/env bash
#
# yubikey_toggle.sh
#
# Manually toggle a YubiKey between Windows and WSL using usbipd-win.
#
# Usage:
#   yubikey_toggle.sh [--wsl | attach | --windows | detach | --status | -h]
#
# Options:
#   (none)              Toggle: attached -> detach, otherwise attach.
#   --wsl, attach       Attach the key to WSL (no-op if already attached).
#   --windows, detach   Detach the key back to Windows (no-op if not attached).
#   --status            Print where the key is: WSL, Windows or not connected.
#   -h, --help          Show this help.
#
# Environment:
#   USBIPD           Path to usbipd.exe
#                    (default: /mnt/c/Program Files/usbipd-win/usbipd.exe).
#   YUBIKEY_VIDPID   VID:PID of the key (default: 1050:0407).
#
# Notes:
#   - The key is exclusive: while it is in WSL, Windows cannot use it.
#   - Toggling briefly freezes the system while the driver swaps.
#   - The first attach shows one UAC prompt (`usbipd bind` needs Administrator);
#     the share persists.
#   - A key attached to another host (not this WSL VM) is never detached.
#   - After a successful toggle, scdaemon is restarted (gpgconf --kill) so
#     gpg and ssh pick up the key change.
#
# Requirements: WSL2 with Windows interop, usbipd-win 4+ on Windows, jq,
# wslpath, ip. powershell.exe is used only for the elevated bind.

set -euo pipefail

USBIPD="${USBIPD:-/mnt/c/Program Files/usbipd-win/usbipd.exe}"
VIDPID="${YUBIKEY_VIDPID:-1050:0407}"
POWERSHELL="/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe"
USBIPD_TIMEOUT=30

usage() {
  sed -n '/^# yubikey_toggle.sh$/,/^$/{/^$/d;s/^# \{0,1\}//;p}' "${BASH_SOURCE[0]}"
}

die() {
  echo "Error: $*" >&2
  exit 1
}

# Escape a value for a PowerShell single-quoted string.
ps_quote() {
  local q="'"
  printf '%s' "${1//$q/$q$q}"
}

# Print this WSL VM's IPv4 address (eth0).
local_ip() {
  local addr
  read -r _ _ _ addr _ < <(ip -4 -o addr show dev eth0) || true
  [[ -n "${addr:-}" ]] || die "could not find the IPv4 address of eth0"
  printf '%s' "${addr%%/*}"
}

# Print "<connected> <attached-here> <shared> <client>": true/false words and
# the client IP ("-" if none). "multiple" if several devices match.
read_state() {
  local json instance
  instance="VID_${VIDPID%%:*}&PID_${VIDPID##*:}"
  json="$(timeout "$USBIPD_TIMEOUT" "$USBIPD" state | tr -d '\r')" || die "usbipd state failed"
  jq -r --arg id "$instance" --arg ip "$(local_ip)" '
    [.Devices[]
      | select(.BusId != null)
      | select(.InstanceId | ascii_upcase | contains($id | ascii_upcase))]
    | if length == 0 then "false false false -"
      elif length > 1 then "multiple"
      else .[0] | "true \(.ClientIPAddress == $ip) \(.PersistedGuid != null) \(.ClientIPAddress // "-")" end
  ' <<<"$json" || die "could not parse usbipd state"
}

load_state() {
  local out
  out="$(read_state)"
  read -r CONNECTED ATTACHED SHARED CLIENT <<<"$out"
  [[ "$CONNECTED" != multiple ]] || die "several devices match $VIDPID; unplug the others"
}

# Fail if the key is attached to a host other than this WSL VM.
require_not_elsewhere() {
  [[ "$CLIENT" == - || "$ATTACHED" == true ]] || die "YubiKey ($VIDPID) is attached elsewhere ($CLIENT), not to this WSL; leaving it alone"
}

# Poll up to ~5 s until ATTACHED equals $1 (true/false).
wait_attached() {
  local _
  for _ in {1..10}; do
    load_state
    [[ "$ATTACHED" == "$1" ]] && return 0
    sleep 0.5
  done
  return 1
}

restart_scdaemon() {
  if command -v gpgconf >/dev/null; then
    gpgconf --kill scdaemon
  fi
}

status() {
  load_state
  if [[ "$CONNECTED" != true ]]; then
    echo "YubiKey ($VIDPID) not connected"
  elif [[ "$ATTACHED" == true ]]; then
    echo "YubiKey ($VIDPID) is attached to WSL"
  elif [[ "$CLIENT" != - ]]; then
    echo "YubiKey ($VIDPID) is attached elsewhere ($CLIENT)"
  else
    echo "YubiKey ($VIDPID) is on Windows"
  fi
}

bind_key() {
  local win_path
  win_path="$(ps_quote "$(wslpath -w "$USBIPD")")"
  echo "Sharing the YubiKey with usbipd (one-time; a UAC prompt will appear)..."
  "$POWERSHELL" -NoProfile -Command \
    "Start-Process -FilePath '$win_path' -ArgumentList 'bind','--hardware-id','$(ps_quote "$VIDPID")' -Verb RunAs -Wait -WindowStyle Hidden" \
    || die "elevated usbipd bind failed"
}

do_attach() {
  load_state
  [[ "$CONNECTED" == true ]] || die "YubiKey ($VIDPID) not connected"
  require_not_elsewhere
  if [[ "$ATTACHED" == true ]]; then
    echo "YubiKey ($VIDPID) is already attached to WSL"
    return 0
  fi
  if [[ "$SHARED" != true ]]; then
    bind_key
    load_state
    [[ "$SHARED" == true ]] || die "YubiKey ($VIDPID) is still not shared after bind"
  fi
  timeout "$USBIPD_TIMEOUT" "$USBIPD" attach --wsl --hardware-id "$VIDPID" || die "usbipd attach failed"
  wait_attached true || die "attach reported success but the key is not attached"
  restart_scdaemon
  echo "YubiKey ($VIDPID) attached to WSL"
}

do_detach() {
  load_state
  [[ "$CONNECTED" == true ]] || die "YubiKey ($VIDPID) not connected"
  require_not_elsewhere
  if [[ "$ATTACHED" != true ]]; then
    echo "YubiKey ($VIDPID) is already on Windows"
    return 0
  fi
  timeout "$USBIPD_TIMEOUT" "$USBIPD" detach --hardware-id "$VIDPID" || die "usbipd detach failed"
  wait_attached false || die "detach reported success but the key is still attached"
  restart_scdaemon
  echo "YubiKey ($VIDPID) returned to Windows"
}

do_toggle() {
  load_state
  [[ "$CONNECTED" == true ]] || die "YubiKey ($VIDPID) not connected"
  if [[ "$ATTACHED" == true ]]; then
    do_detach
  else
    do_attach
  fi
}

main() {
  if [[ $# -gt 1 ]]; then
    usage >&2
    exit 1
  fi
  case "${1:-}" in
    -h | --help) usage; return 0 ;;
  esac
  [[ "$VIDPID" =~ ^[0-9A-Fa-f]{4}:[0-9A-Fa-f]{4}$ ]] || die "YUBIKEY_VIDPID must look like 1050:0407, got '$VIDPID'"
  [[ -x "$POWERSHELL" ]] || die "powershell.exe not found at '$POWERSHELL'"
  [[ -x "$USBIPD" ]] || die "usbipd.exe not found at '$USBIPD' (set USBIPD)"
  command -v jq >/dev/null || die "jq is required"
  case "${1:-}" in
    "") do_toggle ;;
    --wsl | attach) do_attach ;;
    --windows | detach) do_detach ;;
    --status) status ;;
    *) echo "Error: unknown argument '$1'" >&2; usage >&2; exit 1 ;;
  esac
}

main "$@"
