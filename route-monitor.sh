#!/bin/bash

# Route Monitor - Advanced monitoring untuk routes VPN
# Created: $(date)

LOG_FILE="/var/log/route-monitor.log"
ALERT_FILE="/tmp/route-alert.log"

# Function untuk log dengan timestamp
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Check apakah routes ada
check_routes() {
    local required_routes=("10.10.10.0/24" "192.168.43.0/24" "192.168.44.0/24" "192.168.45.0/24")
    local missing_routes=()
    
    for route in "${required_routes[@]}"; do
        if ! ip route show | grep -q "$route"; then
            missing_routes+=("$route")
        fi
    done
    
    if [ ${#missing_routes[@]} -gt 0 ]; then
        log_message "ALERT: Routes missing: ${missing_routes[*]}"
        echo "Routes missing at $(date): ${missing_routes[*]}" >> "$ALERT_FILE"
        return 1
    else
        log_message "INFO: All routes present"
        return 0
    fi
}

# Check PPP interfaces
check_ppp_interfaces() {
    local ppp_count=$(ip link show | grep -c "ppp[0-9]")
    log_message "INFO: PPP interfaces active: $ppp_count"
    
    if [ "$ppp_count" -eq 0 ]; then
        log_message "ALERT: No PPP interfaces found!"
        return 1
    fi
    
    return 0
}

# Main monitoring function
main() {
    log_message "=== ROUTE MONITOR START ==="
    
    if ! check_routes; then
        log_message "ACTION: Running auto-restore script"
        /root/auto-restore-routes.sh
        
        # Check again after restore
        sleep 2
        if check_routes; then
            log_message "SUCCESS: Routes restored successfully"
        else
            log_message "ERROR: Routes still missing after restore"
        fi
    fi
    
    check_ppp_interfaces
    
    log_message "=== ROUTE MONITOR END ==="
    echo "" >> "$LOG_FILE"
}

# Parse command line arguments
case "$1" in
    "check")
        check_routes && echo "All routes OK" || echo "Routes missing"
        ;;
    "ppp")
        check_ppp_interfaces
        ;;
    "log")
        tail -n 20 "$LOG_FILE"
        ;;
    "alerts")
        if [ -f "$ALERT_FILE" ]; then
            cat "$ALERT_FILE"
        else
            echo "No alerts found"
        fi
        ;;
    "clear-alerts")
        rm -f "$ALERT_FILE"
        echo "Alerts cleared"
        ;;
    *)
        main
        ;;
esac