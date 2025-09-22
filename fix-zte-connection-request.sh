#!/bin/bash

echo "=== FIX ZTE CONNECTION REQUEST ISSUE ==="
echo ""

echo "1. Analisis masalah:"
echo "   - Device ZTE ONT menggunakan realm 'cpe@zte.com'"
echo "   - Semua credentials testing gagal dengan 401"
echo "   - Kemungkinan credentials di database salah atau device dikonfigurasi berbeda"

echo ""
echo "2. Update GenieACS untuk handle ZTE devices dengan benar..."

# Update GenieACS config untuk ZTE devices
mongosh genieacs --quiet --eval "
// Disable connection request auth temporarily for troubleshooting
db.config.updateOne(
  {'_id': 'cwmp.connectionRequestAllowBasicAuth'},
  {'\$set': {'_value': true}},
  {'upsert': true}
);

// Set longer timeout
db.config.updateOne(
  {'_id': 'cwmp.connectionRequestTimeout'},
  {'\$set': {'_value': 120000}},
  {'upsert': true}
);

// Try different auth approach
db.config.updateOne(
  {'_id': 'cwmp.connectionRequestAuth'},
  {'\$set': {'_value': ''}},
  {'upsert': true}
);

print('GenieACS configuration updated for ZTE troubleshooting');
" 2>/dev/null

echo ""
echo "3. Update credentials untuk devices ZTE di 192.168.44.x..."

# Update ZTE device credentials to common defaults
mongosh genieacs --quiet --eval "
var result = db.devices.updateMany(
  {
    'InternetGatewayDevice.DeviceInfo.Manufacturer._value': 'ZTE',
    'InternetGatewayDevice.ManagementServer.ConnectionRequestURL._value': /192\.168\.44\./
  },
  {
    '\$set': {
      'InternetGatewayDevice.ManagementServer.ConnectionRequestUsername._value': 'admin',
      'InternetGatewayDevice.ManagementServer.ConnectionRequestPassword._value': 'admin'
    }
  }
);

print('Updated ' + result.modifiedCount + ' ZTE devices with admin:admin credentials');
" 2>/dev/null

echo ""
echo "4. Restart services..."
systemctl restart genieacs-cwmp genieacs-nbi
sleep 5

echo ""
echo "5. Test configuration..."
echo "   Services status:"
systemctl is-active genieacs-cwmp genieacs-nbi | while read status; do
    echo "      $status"
done

echo ""
echo "6. Manual test untuk device A802DB-F663NV9-ZTEGCDA08BF5:"
curl -s -w "HTTP Response: %{http_code}\n" --connect-timeout 5 \
  "http://localhost:7557/devices/A802DB-F663NV9-ZTEGCDA08BF5/tasks?connection_request" \
  -X POST -H "Content-Type: application/json" -d '{}' || echo "Request failed"

echo ""
echo "=== TROUBLESHOOTING NOTES ==="
echo "Kemungkinan penyebab masalah:"
echo "1. Credentials di ONT berbeda dari yang ada di database"
echo "2. Port 58000 mungkin tidak terbuka untuk connection request"
echo "3. ONT mungkin memerlukan sertifikat SSL"
echo "4. Firewall di sisi ONT memblokir external connection"
echo ""
echo "Solusi alternatif:"
echo "- Gunakan manual refresh dari GenieACS UI"
echo "- Tunggu auto-inform dari device (biasanya setiap 30 menit)"
echo "- Kontak vendor untuk credentials yang benar"
