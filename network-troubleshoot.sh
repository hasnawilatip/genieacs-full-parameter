#!/bin/bash

echo "=== NETWORK TROUBLESHOOTING UNTUK 192.168.44.177 ==="
echo ""

echo "1. Routing Check:"
echo "   Route: $(ip route get 192.168.44.177 2>/dev/null | head -1)"
echo "   PPP Routes:"
ip route show | grep ppp0 | while read line; do echo "   $line"; done

echo ""
echo "2. Interface Status:"
echo "   PPP0 Interface:"
ip addr show ppp0 2>/dev/null | grep -E "(inet|state)" | sed 's/^/   /'

echo ""
echo "3. Connectivity Tests:"
echo -n "   Gateway 192.168.44.1: "
ping -c 1 -W 2 192.168.44.1 >/dev/null 2>&1 && echo "OK" || echo "FAIL"
echo -n "   Target 192.168.44.177: "
ping -c 1 -W 2 192.168.44.177 >/dev/null 2>&1 && echo "OK" || echo "FAIL"

echo ""
echo "4. PPP Status:"
if pgrep pppd >/dev/null; then
    echo "   PPP Daemon: Running"
    ps aux | grep pppd | grep -v grep | tail -1 | awk '{print "   PID: " $2 ", Command: " $11 " " $12 " " $13}'
else
    echo "   PPP Daemon: Not Running"
fi

echo ""
echo "5. VPN Client Logs:"
echo "   Recent PPP activity:"
journalctl -u xl2tpd --no-pager -n 3 | tail -3 | sed 's/^/   /'

echo ""
echo "6. Possible Issues:"
echo "   - Target device 192.168.44.177 might be offline"
echo "   - Firewall on target device blocking ICMP"
echo "   - Network segmentation on remote side"
echo "   - PPP connection might be unstable"

echo ""
echo "=== TROUBLESHOOTING SELESAI ==="
