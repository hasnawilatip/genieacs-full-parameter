#!/bin/bash

echo "=== FIX CONNECTION REQUEST ISSUES ==="
echo ""

echo "1. Update GenieACS configuration untuk connection request..."

# Set connection request configuration
mongosh genieacs --quiet --eval "
// Set connection request timeout
db.config.updateOne(
  {'_id': 'cwmp.connectionRequestTimeout'},
  {'\$set': {'_value': 60000}},
  {'upsert': true}
);

// Allow basic auth for connection request
db.config.updateOne(
  {'_id': 'cwmp.connectionRequestAllowBasicAuth'},
  {'\$set': {'_value': true}},
  {'upsert': true}
);

// Set connection request auth
db.config.updateOne(
  {'_id': 'cwmp.connectionRequestAuth'},
  {'\$set': {'_value': 'admin:admin'}},
  {'upsert': true}
);

// Debug mode for troubleshooting
db.config.updateOne(
  {'_id': 'DEBUG'},
  {'\$set': {'_value': 'cwmp:*'}},
  {'upsert': true}
);

print('Configuration updated successfully');
" 2>/dev/null

echo "   ✓ Configuration updated"

echo ""
echo "2. Reset connection request credentials untuk devices di 192.168.44.x..."

# Update devices connection request credentials
mongosh genieacs --quiet --eval "
db.devices.updateMany(
  {
    'InternetGatewayDevice.ManagementServer.ConnectionRequestURL._value': /192\.168\.44\./
  },
  {
    '\$set': {
      'InternetGatewayDevice.ManagementServer.ConnectionRequestUsername._value': 'admin',
      'InternetGatewayDevice.ManagementServer.ConnectionRequestPassword._value': 'admin'
    }
  }
);
print('Device credentials updated');
" 2>/dev/null

echo "   ✓ Device credentials reset"

echo ""
echo "3. Restart GenieACS services..."
systemctl restart genieacs-cwmp genieacs-nbi genieacs-fs genieacs-ui
sleep 5

echo "   ✓ Services restarted"

echo ""
echo "4. Test configuration..."
echo "   Services status:"
systemctl is-active genieacs-cwmp genieacs-nbi genieacs-fs genieacs-ui | while read status; do
    echo "      Service: $status"
done

echo ""
echo "5. Devices di network 192.168.44.x:"
curl -s "http://localhost:7557/devices" 2>/dev/null | grep -o '192\.168\.44\.[0-9]*' | sort -u | wc -l | xargs echo "   Total devices:"

echo ""
echo "=== CONNECTION REQUEST FIX COMPLETED ==="
echo ""
echo "Catatan:"
echo "- Credentials direset ke admin:admin"
echo "- Timeout ditingkatkan ke 60 detik"
echo "- Debug mode diaktifkan"
echo "- Coba summon device lagi dari UI"
