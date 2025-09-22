#!/bin/bash

echo "=== RESTORE MISSING ROUTES ==="
echo ""

echo "1. Cek interface PPP yang aktif:"
ip addr show | grep -E "ppp[0-9]:" | while read line; do
    interface=$(echo $line | cut -d: -f2 | tr -d ' ')
    echo "   Found: $interface"
done

echo ""
echo "2. Menambahkan routes yang hilang..."

# Tambah semua routes custom
ROUTES=(
    "10.10.10.0/24"
    "192.168.43.0/24" 
    "192.168.44.0/24"
    "192.168.45.0/24"
    "192.168.10.0/24"
)

# Pilih interface PPP yang akan digunakan (biasanya ppp0)
PPP_INTERFACE="ppp0"

if ip addr show $PPP_INTERFACE >/dev/null 2>&1; then
    echo "   Using interface: $PPP_INTERFACE"
    
    for route in "${ROUTES[@]}"; do
        echo -n "   Adding route $route: "
        if ip route add $route dev $PPP_INTERFACE 2>/dev/null; then
            echo "SUCCESS"
        else
            echo "ALREADY EXISTS or ERROR"
        fi
    done
else
    echo "   ERROR: $PPP_INTERFACE not found!"
    echo "   Available PPP interfaces:"
    ip addr show | grep -E "ppp[0-9]:" | cut -d: -f2 | tr -d ' ' | while read iface; do
        echo "     $iface"
    done
fi

echo ""
echo "3. Status routes setelah restore:"
ip route show | grep -E "(192.168|10.10.10)" | sort

echo ""
echo "4. Test connectivity:"
GATEWAYS=("10.10.10.1" "192.168.43.1" "192.168.44.1" "192.168.45.1")
for gw in "${GATEWAYS[@]}"; do
    echo -n "   $gw: "
    ping -c 1 -W 2 $gw >/dev/null 2>&1 && echo "OK" || echo "FAIL"
done

echo ""
echo "=== RESTORE COMPLETED ==="
