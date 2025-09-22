#!/bin/bash

echo "=== TROUBLESHOOTING GENIEACS SUMMON ISSUES ==="
echo ""

echo "1. Cek Status Services GenieACS:"
systemctl status genieacs-cwmp genieacs-nbi --no-pager | grep -E "(Active|Main)"

echo ""
echo "2. Cek Connection Request Configuration:"
echo "   Mencari devices dengan IP 192.168.44.x..."

# Cek devices via API
echo ""
echo "3. Test API Connection:"
curl -s "http://localhost:7557/devices" | head -100 | grep -o '"192\.168\.44\.[0-9]*"' | sort -u

echo ""
echo "4. Cek GenieACS Config untuk Connection Request:"
mongosh genieacs --quiet --eval "
db.config.find({
  '_id': {
    '\$regex': /cwmp\.connectionRequest/
  }
}).forEach(function(doc) {
  print('Config: ' + doc._id + ' = ' + doc._value);
});
" 2>/dev/null

echo ""
echo "5. Solusi yang bisa dicoba:"
echo "   a) Reset connection request credentials"
echo "   b) Update device connection request URL"
echo "   c) Cek firewall untuk port connection request"
echo "   d) Restart GenieACS services"

echo ""
echo "6. Commands untuk fix:"
echo "   systemctl restart genieacs-cwmp"
echo "   systemctl restart genieacs-nbi"

echo ""
echo "=== SELESAI ==="
