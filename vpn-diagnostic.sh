#!/bin/bash

echo "=== VPN L2TP/IPSec DIAGNOSTIC TOOL ==="
echo ""
echo "1. Checking Services Status:"
echo "   - strongSwan: $(systemctl is-active strongswan-starter)"
echo "   - xl2tpd: $(systemctl is-active xl2tpd)"
echo ""

echo "2. Checking Listening Ports:"
ss -ulnp | grep -E "(500|4500|1701)" | while read line; do
    port=$(echo $line | awk '{print $5}' | cut -d: -f2)
    process=$(echo $line | grep -o 'users:((.*))' | sed 's/users:((//' | sed 's/))//' | cut -d, -f1 | tr -d '"')
    echo "   - Port $port: $process"
done
echo ""

echo "3. IPSec Status:"
ipsec status | head -3
echo ""

echo "4. Recent VPN Connection Logs:"
echo "   Recent xl2tpd activity:"
journalctl -u xl2tpd --since "5 minutes ago" --no-pager -q | tail -5
echo ""

echo "5. Firewall Rules Check:"
echo "   IPTables INPUT rules for VPN:"
iptables -L INPUT | grep -E "(500|4500|1701|esp|ah)" 
echo ""
echo "   IPTables NAT rules:"
iptables -t nat -L POSTROUTING | grep 192.168.1
echo ""

echo "6. Configuration Files:"
echo "   /etc/ipsec.conf exists: $(test -f /etc/ipsec.conf && echo 'YES' || echo 'NO')"
echo "   /etc/ipsec.secrets exists: $(test -f /etc/ipsec.secrets && echo 'YES' || echo 'NO')"
echo "   /etc/xl2tpd/xl2tpd.conf exists: $(test -f /etc/xl2tpd/xl2tpd.conf && echo 'YES' || echo 'NO')"
echo "   /etc/ppp/chap-secrets exists: $(test -f /etc/ppp/chap-secrets && echo 'YES' || echo 'NO')"
echo ""

echo "7. IP Forwarding:"
echo "   IP Forward enabled: $(sysctl net.ipv4.ip_forward | cut -d= -f2 | xargs)"
echo ""

echo "8. Connection Instructions:"
echo "   Server IP: $(hostname -I | awk '{print $1}')"
echo "   Pre-shared Key: VPNPassword123!"
echo "   VPN Type: L2TP/IPSec with PSK"
echo "   Available Users: $(grep -v '^#' /etc/ppp/chap-secrets | grep -v '^$' | wc -l) accounts"