#!/bin/bash

# Emergency Restore Script
# Usage: ./emergency-restore.sh [commit-hash]

echo "🚨 EMERGENCY RESTORE SCRIPT 🚨"
echo "================================="

if [ $# -eq 0 ]; then
    echo "📋 Available restore points:"
    git log --oneline -10
    echo ""
    echo "Usage: $0 <commit-hash>"
    echo "Example: $0 abc1234"
    exit 1
fi

COMMIT_HASH=$1
BACKUP_DIR="/root/emergency-backup-$(date +%Y%m%d-%H%M%S)"

echo "🔄 Creating safety backup in: $BACKUP_DIR"
mkdir -p $BACKUP_DIR
cp -r /root/* $BACKUP_DIR/ 2>/dev/null

echo "⏳ Restoring to commit: $COMMIT_HASH"
git reset --hard $COMMIT_HASH

echo "🔧 Restarting services..."
systemctl restart genieacs-cwmp
systemctl restart genieacs-nbi  
systemctl restart genieacs-fs

echo "✅ Emergency restore completed!"
echo "💾 Current state backed up to: $BACKUP_DIR"
echo ""
echo "🔍 Verify services:"
echo "systemctl status genieacs-*"