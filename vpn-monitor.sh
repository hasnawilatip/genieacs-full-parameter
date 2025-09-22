#!/bin/bash

# VPN Route Monitor and Auto-Recovery
# Monitors PPP connections and maintains routes automatically

LOG_FILE="/var/log/vpn-monitor.log"
ROUTE_CONFIG="/etc/vpn-routes.conf"
LOCK_FILE="/var/run/vpn-monitor.lock"

log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

check_lock() {
    if [ -f "$LOCK_FILE" ]; then
        PID=$(cat "$LOCK_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            echo "Monitor already running (PID: $PID)"
            exit 1
        else
            rm -f "$LOCK_FILE"
        fi
    fi
    echo $$ > "$LOCK_FILE"
}

cleanup() {
    rm -f "$LOCK_FILE"
    log_message "VPN monitor stopped"
    exit 0
}

trap cleanup INT TERM

check_and_restore_routes() {
    # Get active PPP interfaces and their peer IPs
    PPP_INTERFACES=$(ip link show | grep -o 'ppp[0-9]*' | sort -u)
    
    if [ -z "$PPP_INTERFACES" ]; then
        log_message "No PPP interfaces found - clearing routes"
        return 1
    fi
    
    for iface in $PPP_INTERFACES; do
        if ip link show "$iface" | grep -q "state UP"; then
            PEER_IP=$(ip addr show "$iface" | grep 'peer ' | awk '{print $4}' | cut -d'/' -f1)
            
            if [ -n "$PEER_IP" ]; then
                log_message "Active PPP interface: $iface (peer: $PEER_IP)"
                
                # Check and restore configured routes
                if [ -f "$ROUTE_CONFIG" ] && [ -s "$ROUTE_CONFIG" ]; then
                    while read -r network gateway; do
                        if [ "$gateway" = "$PEER_IP" ]; then
                            # Check if route exists
                            if ! ip route show | grep -q "$network via $gateway"; then
                                if ip route add "$network" via "$gateway" 2>/dev/null; then
                                    log_message "Restored route: $network via $gateway"
                                fi
                            fi
                        fi
                    done < "$ROUTE_CONFIG"
                fi
            fi
        fi
    done
}

ping_test() {
    local target="$1"
    local description="$2"
    
    if ping -c 1 -W 2 "$target" >/dev/null 2>&1; then
        return 0
    else
        return 1
    fi
}

monitor_connectivity() {
    # Test targets from configuration
    PING_TARGETS=()
    if [ -f "$ROUTE_CONFIG" ] && [ -s "$ROUTE_CONFIG" ]; then
        while read -r network gateway; do
            # Extract IP from network (remove CIDR)
            IP=$(echo "$network" | cut -d'/' -f1)
            PING_TARGETS+=("$IP")
        done < "$ROUTE_CONFIG"
    fi
    
    # Add default targets
    PING_TARGETS+=("8.8.8.8" "1.1.1.1")
    
    for target in "${PING_TARGETS[@]}"; do
        if ! ping_test "$target" "Connectivity test"; then
            log_message "Connectivity lost to $target - checking routes"
            check_and_restore_routes
            break
        fi
    done
}

show_status() {
    echo "=== VPN Route Monitor Status ==="
    echo "Log file: $LOG_FILE"
    echo "Route config: $ROUTE_CONFIG"
    echo "Lock file: $LOCK_FILE"
    echo ""
    
    echo "Active PPP connections:"
    PPP_INTERFACES=$(ip link show | grep -o 'ppp[0-9]*' | sort -u)
    if [ -n "$PPP_INTERFACES" ]; then
        for iface in $PPP_INTERFACES; do
            if ip link show "$iface" | grep -q "state UP"; then
                LOCAL_IP=$(ip addr show "$iface" | grep 'inet ' | awk '{print $2}' | cut -d'/' -f1)
                PEER_IP=$(ip addr show "$iface" | grep 'peer ' | awk '{print $4}' | cut -d'/' -f1)
                echo "  $iface: $LOCAL_IP <-> $PEER_IP"
            fi
        done
    else
        echo "  None"
    fi
    
    echo ""
    echo "Configured routes:"
    if [ -f "$ROUTE_CONFIG" ] && [ -s "$ROUTE_CONFIG" ]; then
        while read -r network gateway; do
            if ip route show | grep -q "$network via $gateway"; then
                echo "  ✓ $network via $gateway"
            else
                echo "  ✗ $network via $gateway (missing)"
            fi
        done < "$ROUTE_CONFIG"
    else
        echo "  None configured"
    fi
    
    echo ""
    echo "Recent log entries:"
    if [ -f "$LOG_FILE" ]; then
        tail -5 "$LOG_FILE"
    else
        echo "  No log file found"
    fi
}

case "$1" in
    "start")
        check_lock
        log_message "VPN route monitor started"
        
        while true; do
            check_and_restore_routes
            monitor_connectivity
            sleep 30
        done
        ;;
    "stop")
        if [ -f "$LOCK_FILE" ]; then
            PID=$(cat "$LOCK_FILE")
            if ps -p "$PID" > /dev/null 2>&1; then
                kill "$PID"
                echo "Monitor stopped"
            else
                echo "Monitor not running"
                rm -f "$LOCK_FILE"
            fi
        else
            echo "Monitor not running"
        fi
        ;;
    "status")
        show_status
        ;;
    "once")
        log_message "Manual route check initiated"
        check_and_restore_routes
        echo "Route check completed"
        ;;
    *)
        echo "VPN Route Monitor"
        echo "Usage: $0 {start|stop|status|once}"
        echo ""
        echo "Commands:"
        echo "  start   - Start monitoring (background)"
        echo "  stop    - Stop monitoring"
        echo "  status  - Show current status"
        echo "  once    - Run route check once"
        ;;
esac