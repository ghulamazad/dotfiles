#!/usr/bin/env bash
# bt-device.sh <pair|connect|disconnect|forget> <address>: one Bluetooth device action.
# Every step has a timeout so a stuck device cannot hang the panel.
#   pair        power on, pair (waits for you to answer the PIN/confirm in the
#               panel), trust the device, then connect
#   connect     power on, trust, connect
#   disconnect  disconnect
#   forget      disconnect, then remove the pairing
# Trusting before connecting is what lets the device reconnect by itself later.
# Needs: bluez-utils (bluetoothctl).
set -e

usage() {
    echo "Usage: bt-device.sh <pair|connect|disconnect|forget> <address>" >&2
    exit 1
}

action=${1:-}
address=${2:-}

[[ $action == pair || $action == connect || $action == disconnect || $action == forget ]] || usage
[[ $address =~ ^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$ ]] || usage

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

power_on() {
    [[ $(timeout 2s bluetoothctl show 2>/dev/null) == *"Powered: yes"* ]] && return
    # Not bluetoothctl directly: a rfkill soft block makes BlueZ refuse to power on.
    "$here/bt-power.sh" on || true
}

trust_device() {
    bluetoothctl trust "$address" >/dev/null 2>&1 || true
}

# run <seconds> <bluetoothctl args...>: run one step and fail loudly. The last
# line bluetoothctl printed goes to stderr, where the panel shows it. A device
# that is already paired or connected is not an error.
run() {
    local seconds=$1 out rc
    shift
    out=$(timeout "${seconds}s" bluetoothctl "$@" 2>&1) && rc=0 || rc=$?
    if [[ $out == *AlreadyExists* || $out == *AlreadyConnected* ]]; then
        return 0
    fi
    if (( rc != 0 )) || [[ $out == *Failed* ]]; then
        local line
        line=$(printf '%s\n' "$out" | grep -E 'Failed|Error|error' | tail -n 1)
        [[ -n $line ]] || line=$(printf '%s\n' "$out" | tail -n 1)
        echo "${line:-bluetoothctl $1 failed (exit $rc)}" >&2
        return 1
    fi
}

case "$action" in
    pair)
        power_on
        # 60 s: the pairing agent waits up to 50 s for you to answer a prompt.
        run 60 pair "$address"
        trust_device
        run 20 connect "$address"
        ;;
    connect)
        power_on
        trust_device
        run 20 connect "$address"
        ;;
    disconnect)
        run 10 disconnect "$address"
        ;;
    forget)
        power_on
        timeout 10s bluetoothctl disconnect "$address" >/dev/null 2>&1 || true
        run 10 remove "$address"
        ;;
esac
