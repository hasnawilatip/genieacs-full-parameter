#!/bin/bash

show_help() {
    echo "=== VPN USER MANAGEMENT ==="
    echo ""
    echo "USAGE:"
    echo "  $0 add <username> <password>     - Tambah user baru"
    echo "  $0 list                          - Lihat semua user"
    echo "  $0 delete <username>             - Hapus user"
    echo "  $0 change <username> <new_pass>  - Ganti password"
    echo ""
    echo "CONTOH:"
    echo "  $0 add newuser mypassword"
    echo "  $0 list"
    echo "  $0 delete olduser"
    echo "  $0 change wms newpassword"
    echo ""
}

add_user() {
    if [ $# -ne 2 ]; then
        echo "Error: Username dan password diperlukan"
        echo "Usage: $0 add <username> <password>"
        exit 1
    fi
    
    USERNAME=$1
    PASSWORD=$2
    
    # Backup files
    cp /etc/ppp/chap-secrets /etc/ppp/chap-secrets.backup.$(date +%Y%m%d_%H%M%S)
    cp /etc/ppp/pap-secrets /etc/ppp/pap-secrets.backup.$(date +%Y%m%d_%H%M%S)
    
    # Check if user already exists
    if grep -q "^$USERNAME" /etc/ppp/chap-secrets; then
        echo "Warning: User $USERNAME sudah ada!"
        echo "Gunakan 'change' untuk mengganti password"
        exit 1
    fi
    
    # Add user
    echo "$USERNAME       l2tpd     $PASSWORD      *" >> /etc/ppp/chap-secrets
    echo "$USERNAME       *         $PASSWORD      *" >> /etc/ppp/chap-secrets
    echo "$USERNAME       l2tpd     $PASSWORD      *" >> /etc/ppp/pap-secrets  
    echo "$USERNAME       *         $PASSWORD      *" >> /etc/ppp/pap-secrets
    
    echo "✓ User VPN berhasil ditambahkan:"
    echo "  Username: $USERNAME"
    echo "  Password: $PASSWORD"
}

list_users() {
    echo "=== DAFTAR USER VPN ==="
    echo ""
    echo "Username        Password"
    echo "------------    ----------------"
    cat /etc/ppp/chap-secrets | grep -v "^#" | grep "l2tpd" | awk '{printf "%-12s    %s\n", $1, $3}' | sort -u
    echo ""
    echo "Total users: $(cat /etc/ppp/chap-secrets | grep -v "^#" | grep "l2tpd" | wc -l)"
}

delete_user() {
    if [ $# -ne 1 ]; then
        echo "Error: Username diperlukan"
        echo "Usage: $0 delete <username>"
        exit 1
    fi
    
    USERNAME=$1
    
    # Backup files
    cp /etc/ppp/chap-secrets /etc/ppp/chap-secrets.backup.$(date +%Y%m%d_%H%M%S)
    cp /etc/ppp/pap-secrets /etc/ppp/pap-secrets.backup.$(date +%Y%m%d_%H%M%S)
    
    # Remove user from both files
    sed -i "/^$USERNAME\s/d" /etc/ppp/chap-secrets
    sed -i "/^$USERNAME\s/d" /etc/ppp/pap-secrets
    
    echo "✓ User $USERNAME berhasil dihapus"
}

change_password() {
    if [ $# -ne 2 ]; then
        echo "Error: Username dan password baru diperlukan"
        echo "Usage: $0 change <username> <new_password>"
        exit 1
    fi
    
    USERNAME=$1
    NEW_PASSWORD=$2
    
    # Check if user exists
    if ! grep -q "^$USERNAME" /etc/ppp/chap-secrets; then
        echo "Error: User $USERNAME tidak ditemukan"
        exit 1
    fi
    
    # Backup files
    cp /etc/ppp/chap-secrets /etc/ppp/chap-secrets.backup.$(date +%Y%m%d_%H%M%S)
    cp /etc/ppp/pap-secrets /etc/ppp/pap-secrets.backup.$(date +%Y%m%d_%H%M%S)
    
    # Remove old entries
    sed -i "/^$USERNAME\s/d" /etc/ppp/chap-secrets
    sed -i "/^$USERNAME\s/d" /etc/ppp/pap-secrets
    
    # Add with new password
    echo "$USERNAME       l2tpd     $NEW_PASSWORD      *" >> /etc/ppp/chap-secrets
    echo "$USERNAME       *         $NEW_PASSWORD      *" >> /etc/ppp/chap-secrets
    echo "$USERNAME       l2tpd     $NEW_PASSWORD      *" >> /etc/ppp/pap-secrets  
    echo "$USERNAME       *         $NEW_PASSWORD      *" >> /etc/ppp/pap-secrets
    
    echo "✓ Password untuk user $USERNAME berhasil diubah"
}

# Main script
case "$1" in
    "add")
        shift
        add_user "$@"
        ;;
    "list")
        list_users
        ;;
    "delete")
        shift
        delete_user "$@"
        ;;
    "change")
        shift
        change_password "$@"
        ;;
    "help"|"-h"|"--help"|"")
        show_help
        ;;
    *)
        echo "Error: Command tidak dikenali: $1"
        echo ""
        show_help
        exit 1
        ;;
esac
