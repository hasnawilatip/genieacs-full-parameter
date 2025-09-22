#!/bin/bash

# VPN Route Management System
# Usage: ./route-manager.sh [add|remove|list|show] [network/ip] [gateway]

ROUTE_CONFIG="/etc/vpn-routes.conf"
LOG_FILE="/var/log/vpn-routes.log"

log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

show_usage() {
    echo "VPN Route Manager Usage:"
    echo "  $0 add <network/ip> <gateway>     - Add static route"
    echo "  $0 remove <network/ip>            - Remove static route"
    echo "  $0 list                           - Show all configured routes"
    echo "  $0 show                           - Show current routing table"
    echo "  $0 apply                          - Apply all configured routes"
    echo ""
    echo "Examples:"
    echo "  $0 add 10.10.10.0/24 192.168.1.200"
    echo "  $0 add 10.10.10.231/32 192.168.1.200"
    echo "  $0 remove 10.10.10.231/32"
    echo "  $0 list"
}

initialize_config() {
    if [ ! -f "$ROUTE_CONFIG" ]; then
        touch "$ROUTE_CONFIG"
        log_message "Created route configuration file: $ROUTE_CONFIG"
    fi
}

add_route() {
    local network="$1"
    local gateway="$2"
    
    if [ -z "$network" ] || [ -z "$gateway" ]; then
        echo "Error: Network and gateway required"
        show_usage
        exit 1
    fi
    
    # Validate network format
    if [[ ! "$network" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+(/[0-9]+)?$ ]]; then
        echo "Error: Invalid network format. Use IP/CIDR (e.g., 10.10.10.0/24 or 10.10.10.231/32)"
        exit 1
    fi
    
    # Add /32 if no CIDR specified
    if [[ ! "$network" =~ / ]]; then
        network="$network/32"
    fi
    
    # Check if route already exists in config
    if grep -q "^$network " "$ROUTE_CONFIG" 2>/dev/null; then
        echo "Route $network already exists in configuration"
        sed -i "s|^$network .*|$network $gateway|" "$ROUTE_CONFIG"
        log_message "Updated route: $network via $gateway"
    else
        echo "$network $gateway" >> "$ROUTE_CONFIG"
        log_message "Added route: $network via $gateway"
    fi
    
    # Apply the route immediately
    if ip route add "$network" via "$gateway" 2>/dev/null; then
        echo "Route added successfully: $network via $gateway"
        log_message "Applied route: $network via $gateway"
    else
        # Route might already exist in kernel, try to replace
        if ip route replace "$network" via "$gateway" 2>/dev/null; then
            echo "Route updated successfully: $network via $gateway"
            log_message "Replaced route: $network via $gateway"
        else
            echo "Warning: Could not apply route (might already exist)"
        fi
    fi
}

remove_route() {
    local network="$1"
    
    if [ -z "$network" ]; then
        echo "Error: Network required"
        show_usage
        exit 1
    fi
    
    # Add /32 if no CIDR specified
    if [[ ! "$network" =~ / ]]; then
        network="$network/32"
    fi
    
    # Remove from config file
    if grep -q "^$network " "$ROUTE_CONFIG" 2>/dev/null; then
        sed -i "/^$network /d" "$ROUTE_CONFIG"
        echo "Removed route from configuration: $network"
        log_message "Removed route from config: $network"
    else
        echo "Route not found in configuration: $network"
    fi
    
    # Remove from kernel routing table
    if ip route del "$network" 2>/dev/null; then
        echo "Route removed from kernel: $network"
        log_message "Removed route from kernel: $network"
    else
        echo "Route not found in kernel routing table: $network"
    fi
}

list_routes() {
    echo "=== Configured VPN Routes ==="
    if [ -f "$ROUTE_CONFIG" ] && [ -s "$ROUTE_CONFIG" ]; then
        while read -r network gateway; do
            echo "  $network via $gateway"
        done < "$ROUTE_CONFIG"
    else
        echo "  No routes configured"
    fi
    echo ""
}

show_routing_table() {
    echo "=== Current Routing Table ==="
    ip route show | grep -E "(ppp|192\.168\.1\.)" || echo "  No VPN routes found"
    echo ""
    echo "=== All Routes ==="
    ip route show
}

apply_routes() {
    echo "=== Applying All Configured Routes ==="
    if [ -f "$ROUTE_CONFIG" ] && [ -s "$ROUTE_CONFIG" ]; then
        while read -r network gateway; do
            if ip route add "$network" via "$gateway" 2>/dev/null; then
                echo "Applied: $network via $gateway"
                log_message "Applied route: $network via $gateway"
            else
                if ip route replace "$network" via "$gateway" 2>/dev/null; then
                    echo "Updated: $network via $gateway"
                    log_message "Updated route: $network via $gateway"
                else
                    echo "Failed: $network via $gateway"
                fi
            fi
        done < "$ROUTE_CONFIG"
    else
        echo "No routes to apply"
    fi
}

# Main script logic
initialize_config

case "$1" in
    "add")
        add_route "$2" "$3"
        ;;
    "remove")
        remove_route "$2"
        ;;
    "list")
        list_routes
        ;;
    "show")
        show_routing_table
        ;;
    "apply")
        apply_routes
        ;;
    *)
        show_usage
        exit 1
        ;;
esac