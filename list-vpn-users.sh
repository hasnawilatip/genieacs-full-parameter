#!/bin/bash

# Script untuk melihat daftar user VPN L2TP

echo "=== DAFTAR USER VPN L2TP ==="
echo "Username        Password"
echo "--------        --------"

# Tampilkan user dari chap-secrets (kecuali comment)
grep -v '^#' /etc/ppp/chap-secrets | grep -v '^$' | while read line; do
    username=$(echo $line | awk '{print $1}')
    password=$(echo $line | awk '{print $3}')
    echo "$username        $password"
done

echo ""
echo "=== STATUS VPN SERVER ==="
echo "L2TP Service: $(systemctl is-active xl2tpd)"
echo "IPSec Service: $(systemctl is-active strongswan-starter)"
echo ""
echo "Port yang listening:"
ss -ulnp | grep -E "(500|4500|1701)" | awk '{print $1, $5}' | sort | uniq