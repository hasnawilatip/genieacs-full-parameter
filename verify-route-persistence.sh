#!/bin/bash

# VPN Route Persistence Verification Script
# Created: $(date)

echo "=== VPN ROUTE PERSISTENCE VERIFICATION ==="
echo

# 1. Check SystemD Service
echo "1. SystemD Service Status:"
if systemctl is-enabled vpn-routes.service >/dev/null 2>&1; then
    echo "   ✓ vpn-routes.service is ENABLED"
    systemctl status vpn-routes.service --no-pager -l
else
    echo "   ✗ vpn-routes.service is NOT enabled"
fi
echo

# 2. Check rc.local
echo "2. RC.Local Backup:"
if [ -f /etc/rc.local ] && [ -x /etc/rc.local ]; then
    echo "   ✓ /etc/rc.local exists and is executable"
    echo "   Content preview:"
    head -n 5 /etc/rc.local | sed 's/^/     /'
else
    echo "   ✗ /etc/rc.local missing or not executable"
fi
echo

# 3. Check udev rules
echo "3. Udev PPP Rules:"
if [ -f /etc/udev/rules.d/99-ppp-routes.rules ]; then
    echo "   ✓ PPP udev rules configured"
    cat /etc/udev/rules.d/99-ppp-routes.rules | sed 's/^/     /'
else
    echo "   ✗ PPP udev rules missing"
fi
echo

# 4. Check cron job
echo "4. Cron Job Status:"
if crontab -l 2>/dev/null | grep -q "auto-restore-routes"; then
    echo "   ✓ Auto-restore cron job configured"
    crontab -l | grep "auto-restore-routes" | sed 's/^/     /'
else
    echo "   ✗ Auto-restore cron job missing"
fi
echo

# 5. Check current routes
echo "5. Current Route Status:"
required_routes=("10.10.10.0/24" "192.168.43.0/24" "192.168.44.0/24" "192.168.45.0/24")
missing_count=0

for route in "${required_routes[@]}"; do
    if ip route show | grep -q "$route"; then
        echo "   ✓ $route"
    else
        echo "   ✗ $route (MISSING)"
        ((missing_count++))
    fi
done
echo

# 6. Check PPP interfaces
echo "6. PPP Interface Status:"
ppp_count=$(ip link show | grep -c "ppp[0-9]")
echo "   Active PPP interfaces: $ppp_count"
if [ "$ppp_count" -gt 0 ]; then
    ip link show | grep "ppp[0-9]" | sed 's/^/     /'
fi
echo

# 7. Available restore scripts
echo "7. Available Restore Scripts:"
scripts=("/root/restore-routes.sh" "/root/auto-restore-routes.sh" "/root/route-monitor.sh")
for script in "${scripts[@]}"; do
    if [ -f "$script" ] && [ -x "$script" ]; then
        echo "   ✓ $script"
    else
        echo "   ✗ $script (missing or not executable)"
    fi
done
echo

# Summary
echo "=== SUMMARY ==="
if [ "$missing_count" -eq 0 ]; then
    echo "✓ All routes are present"
else
    echo "⚠ $missing_count routes are missing - run /root/restore-routes.sh"
fi

if systemctl is-enabled vpn-routes.service >/dev/null 2>&1 && [ -f /etc/rc.local ]; then
    echo "✓ Boot-time persistence configured"
else
    echo "⚠ Boot-time persistence needs attention"
fi

echo
echo "=== RECOMMENDED ACTIONS ==="
echo "• Test reboot: 'sudo reboot' (routes should auto-restore)"
echo "• Monitor logs: 'tail -f /var/log/boot-routes.log'"
echo "• Manual restore: '/root/restore-routes.sh'"
echo "• Check status: '/root/show-routes.sh'"