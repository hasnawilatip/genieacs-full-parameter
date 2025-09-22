#!/bin/bash

echo "=== ROUTING TABLE UNTUK VPN ==="
echo ""

echo "1. Default Routes:"
ip route show | head -3

echo ""
echo "2. PPP Routes:"
ip route show | grep ppp0

echo ""
echo "3. Custom Network Routes:"
echo "   10.10.10.0/24    -> PPP0 (VPN)"
echo "   192.168.43.0/24  -> PPP0 (VPN)"
echo "   192.168.44.0/24  -> PPP0 (VPN)"
echo "   192.168.45.0/24  -> PPP0 (VPN)"
echo "   192.168.100.0/24 -> PPP0 (VPN Pool)"

echo ""
echo "4. Test Connectivity:"
echo -n "   10.10.10.1: "
ping -c 1 -W 2 10.10.10.1 >/dev/null 2>&1 && echo "OK" || echo "FAIL"
echo -n "   192.168.43.1: "
ping -c 1 -W 2 192.168.43.1 >/dev/null 2>&1 && echo "OK" || echo "FAIL"
echo -n "   192.168.44.1: "
ping -c 1 -W 2 192.168.44.1 >/dev/null 2>&1 && echo "OK" || echo "FAIL"
echo -n "   192.168.45.1: "
ping -c 1 -W 2 192.168.45.1 >/dev/null 2>&1 && echo "OK" || echo "FAIL"

echo ""
echo "5. Active PPP Connections:"
if pgrep pppd >/dev/null; then
    ps aux | grep pppd | grep -v grep | wc -l | xargs echo "   Active PPP sessions:"
else
    echo "   No active PPP sessions"
fi

echo ""
echo "=== ROUTING SUMMARY ==="
