#!/bin/bash

# Script untuk menambah user VPN L2TP dengan PPP Support
# Usage: ./add-vpn-user.sh <username> <password>

if [ $# -ne 2 ]; then
    echo "Usage: $0 <username> <password>"
    echo "Example: $0 john MySecretPass123"
    exit 1
fi

USERNAME=$1
PASSWORD=$2

# Backup files
cp /etc/ppp/chap-secrets /etc/ppp/chap-secrets.backup.$(date +%Y%m%d_%H%M%S)
cp /etc/ppp/pap-secrets /etc/ppp/pap-secrets.backup.$(date +%Y%m%d_%H%M%S)

# Tambah user ke chap-secrets (untuk CHAP/MSCHAP-v2)
echo "$USERNAME       l2tpd     $PASSWORD      *" >> /etc/ppp/chap-secrets
echo "$USERNAME       *         $PASSWORD      *" >> /etc/ppp/chap-secrets

# Tambah user ke pap-secrets (untuk PAP - backup auth)
echo "$USERNAME       l2tpd     $PASSWORD      *" >> /etc/ppp/pap-secrets  
echo "$USERNAME       *         $PASSWORD      *" >> /etc/ppp/pap-secrets

echo "User VPN berhasil ditambahkan:"
echo "Username: $USERNAME"
echo "Password: $PASSWORD"
echo ""
echo "Files updated:"
echo "- /etc/ppp/chap-secrets (for CHAP/MSCHAP-v2)"
echo "- /etc/ppp/pap-secrets (for PAP fallback)"
echo ""
echo "User dapat menggunakan autentikasi CHAP, MSCHAP-v2, atau PAP."