#!/bin/bash

DEVICE_ID="30CC21-F663NV9-ZTEGCE295B8F"

echo "=== TEST SUMMON DEVICE $DEVICE_ID ==="
echo ""

echo "1. Cek device status via API:"
curl -s "http://localhost:7557/devices/$DEVICE_ID" | head -20

echo ""
echo "2. Coba connection request:"
curl -X POST "http://localhost:7557/devices/$DEVICE_ID/tasks?connection_request" \
  -H "Content-Type: application/json" \
  -d '{}'

echo ""
echo "3. Cek recent logs:"
tail -10 /var/log/genieacs/genieacs-cwmp-access.log | grep -E "($DEVICE_ID|192.168.44)" || echo "No recent activity"

echo ""
echo "4. Status ping ke device (contoh IP):"
ping -c 1 -W 2 192.168.44.177 >/dev/null 2>&1 && echo "   192.168.44.177: REACHABLE" || echo "   192.168.44.177: UNREACHABLE"

echo ""
echo "=== SELESAI ==="
