#!/bin/bash

echo "=== PERBAIKAN KONEKSI 192.168.44.177 ==="
echo ""

echo "1. Cek koneksi gateway dulu..."
if ping -c 1 -W 2 192.168.44.1 >/dev/null 2>&1; then
    echo "   ✓ Gateway 192.168.44.1 dapat diakses"
else
    echo "   ✗ Gateway 192.168.44.1 tidak dapat diakses"
    echo "   Mencoba restart PPP connection..."
    systemctl restart xl2tpd
    sleep 5
fi

echo ""
echo "2. Coba ping dengan parameter berbeda..."
echo "   Ping dengan TTL rendah:"
ping -c 2 -t 64 192.168.44.177 | head -5

echo ""
echo "3. Coba dengan packet size kecil:"
ping -c 2 -s 32 192.168.44.177 | head -5

echo ""
echo "4. Alternatif troubleshooting:"
echo "   a) Cek apakah device 192.168.44.177 online"
echo "   b) Cek firewall di sisi remote"
echo "   c) Mungkin device tidak respond ping (security)"
echo "   d) Coba akses service lain (SSH, HTTP, etc)"

echo ""
echo "5. Test koneksi ke IP lain di network yang sama:"
for ip in 192.168.44.1 192.168.44.10 192.168.44.254; do
    echo -n "   Testing $ip: "
    ping -c 1 -W 2 $ip >/dev/null 2>&1 && echo "OK" || echo "FAIL"
done

echo ""
echo "=== SELESAI ==="
