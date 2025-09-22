#!/bin/bash

echo "=== PPP CONNECTION MONITOR ==="
echo ""

echo "1. Active PPP Interfaces:"
ip a show | grep -A 5 "ppp" || echo "   No active PPP interfaces"
echo ""

echo "2. PPP Process Status:"
ps aux | grep pppd | grep -v grep || echo "   No active pppd processes"
echo ""

echo "3. Recent PPP Logs:"
echo "   From /var/log/xl2tpd.log:"
if [ -f /var/log/xl2tpd.log ]; then
    tail -10 /var/log/xl2tpd.log
else
    echo "   Log file not found, checking journal:"
    journalctl -u xl2tpd --since "2 minutes ago" --no-pager -q | tail -5
fi
echo ""

echo "4. PPP Configuration Check:"
echo "   PPP options file exists: $(test -f /etc/ppp/options.xl2tpd && echo 'YES' || echo 'NO')"
echo "   CHAP secrets exist: $(test -f /etc/ppp/chap-secrets && echo 'YES' || echo 'NO')"
echo "   PAP secrets exist: $(test -f /etc/ppp/pap-secrets && echo 'YES' || echo 'NO')"
echo ""

echo "5. PPP Modules Loaded:"
lsmod | grep ppp
echo ""

echo "6. Current Connections:"
echo "   L2TP tunnels:"
if command -v xl2tpd-control >/dev/null 2>&1; then
    xl2tpd-control list 2>/dev/null || echo "   xl2tpd-control not available"
else
    echo "   Use 'ipsec status' for connection info"
fi
echo ""

echo "7. Network Routing for VPN:"
echo "   Routes to VPN subnet:"
ip route | grep 192.168.1 || echo "   No VPN routes found"