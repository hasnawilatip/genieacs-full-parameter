#!/bin/bash

echo "=== ANALISIS KENAPA ROUTES HILANG ==="
echo ""

echo "1. PPP Connection History:"
journalctl -u xl2tpd --no-pager -n 5 | tail -5 | while read line; do
    echo "   $line"
done

echo ""
echo "2. Current PPP Interfaces:"
ip addr show | grep -E "ppp[0-9]:" | while read line; do
    interface=$(echo $line | cut -d: -f2 | tr -d ' ')
    status=$(echo $line | grep -o "state [A-Z]*" | cut -d' ' -f2)
    echo "   $interface: $status"
done

echo ""
echo "3. Current Routes:"
echo "   PPP Routes:"
ip route show | grep ppp | while read route; do
    echo "     $route"
done

echo ""
echo "4. Kemungkinan Penyebab Routes Hilang:"
echo "   a) PPP connection restart/reconnect"
echo "   b) Network interface down/up"
echo "   c) System restart"
echo "   d) Manual route deletion"
echo "   e) VPN client disconnect/reconnect"

echo ""
echo "5. Solusi Pencegahan:"
echo "   • Gunakan /root/restore-routes.sh untuk restore manual"
echo "   • Gunakan /root/auto-restore-routes.sh untuk auto-restore"
echo "   • Monitor dengan /root/show-routes.sh"

echo ""
echo "6. Setup Auto-Restore (Recommended):"
echo "   # Tambah ke cron job untuk check setiap 5 menit"
echo "   echo '*/5 * * * * /root/auto-restore-routes.sh' | crontab -"
echo ""
echo "   # Atau jalankan manual saat diperlukan:"
echo "   /root/restore-routes.sh"

echo ""
echo "=== ANALYSIS COMPLETED ==="
