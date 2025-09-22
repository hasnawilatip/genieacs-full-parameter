#!/bin/bash

# Script untuk otomatis restore routes ketika PPP connection berubah
# Dijalankan setiap PPP up/down

LOCK_FILE="/var/run/auto-restore-routes.lock"
LOG_FILE="/var/log/auto-restore-routes.log"

# Prevent multiple instances
if [ -f "$LOCK_FILE" ]; then
    exit 0
fi

touch "$LOCK_FILE"

log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

log_message "Auto-restore routes started"

# Wait for PPP interface to be fully up
sleep 2

# Routes yang harus selalu ada
ROUTES=(
    "10.10.10.0/24"
    "192.168.43.0/24" 
    "192.168.44.0/24"
    "192.168.45.0/24"
    "192.168.10.0/24"
)

# Cari interface PPP yang aktif
PPP_INTERFACE=$(ip addr show | grep -E "ppp[0-9]:" | head -1 | cut -d: -f2 | tr -d ' ')

if [ -n "$PPP_INTERFACE" ]; then
    log_message "Using PPP interface: $PPP_INTERFACE"
    
    for route in "${ROUTES[@]}"; do
        if ! ip route show | grep -q "$route"; then
            log_message "Adding missing route: $route"
            ip route add $route dev $PPP_INTERFACE 2>/dev/null
        fi
    done
else
    log_message "No PPP interface found"
fi

rm -f "$LOCK_FILE"
log_message "Auto-restore routes completed"
