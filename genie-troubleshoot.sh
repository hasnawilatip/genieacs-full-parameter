#!/bin/bash

echo "=== GENIE ACS TROUBLESHOOTING ==="
echo ""

echo "1. Service Status:"
systemctl is-active genieacs-cwmp genieacs-nbi genieacs-fs genieacs-ui

echo ""
echo "2. Port Status:"
ss -tlnp | grep -E "(3000|7547|7567|7557)"

echo ""
echo "3. Test Ping ke Device:"
ping -c 3 10.10.10.231

echo ""
echo "4. MongoDB Connection Test:"
mongo --eval "db.runCommand({connectionStatus : 1})" genieacs 2>/dev/null || mongosh --eval "db.runCommand({connectionStatus : 1})" genieacs

echo ""
echo "5. Recent CWMP Logs:"
journalctl -u genieacs-cwmp --no-pager -n 5

echo ""
echo "6. Memory Usage:"
free -h

echo ""
echo "7. GenieACS Processes:"
ps aux | grep -E "(genieacs|node)" | grep -v grep

echo ""
echo "=== TROUBLESHOOTING SELESAI ==="
