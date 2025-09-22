#!/bin/bash

DEVICE_ID="A802DB-F663NV9-ZTEGCDA08BF5"
DEVICE_IP="192.168.44.189"

echo "=== TEST CONNECTION REQUEST UNTUK $DEVICE_ID ==="
echo ""

echo "1. Test ping ke device:"
ping -c 2 $DEVICE_IP | tail -3

echo ""
echo "2. Test connection request URL:"
CONN_URL=$(mongosh genieacs --quiet --eval "
var device = db.devices.findOne({'_id': '$DEVICE_ID'});
if (device && device.InternetGatewayDevice.ManagementServer.ConnectionRequestURL) {
  print(device.InternetGatewayDevice.ManagementServer.ConnectionRequestURL._value);
} else {
  print('URL not found');
}
" 2>/dev/null)

echo "   Connection Request URL: $CONN_URL"

if [[ $CONN_URL != "URL not found" && $CONN_URL != "" ]]; then
    echo ""
    echo "3. Test HTTP connection to device:"
    timeout 5 curl -v --connect-timeout 3 "$CONN_URL" 2>&1 | head -10
fi

echo ""
echo "4. Cek GenieACS config:"
mongosh genieacs --quiet --eval "
db.config.find({'_id': 'cwmp.connectionRequestAuth'}).forEach(function(doc) {
  print('Auth config: ' + doc._value);
});
" 2>/dev/null

echo ""
echo "5. Try manual connection request via GenieACS API:"
curl -s -X POST "http://localhost:7557/devices/$DEVICE_ID/tasks?connection_request" \
  -H "Content-Type: application/json" \
  -d '{}' || echo "API request failed"

echo ""
echo "=== SELESAI ==="
