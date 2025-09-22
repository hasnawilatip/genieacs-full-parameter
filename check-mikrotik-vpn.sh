#!/bin/bash

echo "=== STATUS VPN SERVER UNTUK MIKROTIK ==="
echo ""

echo "1. IPSec Status:"
ipsec status | head -10

echo ""
echo "2. Active IPSec Connections:"
ipsec statusall | grep -A5 "Security Associations"

echo ""
echo "3. L2TP Service Status:"
systemctl is-active xl2tpd

echo ""
echo "4. Port Listening Status:"
ss -tulnp | grep -E "(1701|500|4500)" | while read line; do
    echo "   $line"
done

echo ""
echo "5. Active PPP Connections:"
if [ -d /var/run/xl2tpd ]; then
    ls -la /var/run/xl2tpd/
else
    echo "   No PPP connections active"
fi

echo ""
echo "6. Recent VPN Logs (last 10 lines):"
journalctl -u xl2tpd --no-pager -n 10

echo ""
echo "7. Firewall Rules for VPN:"
iptables -L INPUT | grep -E "(500|4500|1701)"

echo ""
echo "=== READY FOR MIKROTIK CONNECTION ==="
echo "Server IP: 10.30.127.40"
echo "PSK: VPNPassword123!"
echo "IP Pool: 192.168.100.100-200"
echo "Gateway: 192.168.100.1"
