#!/bin/bash

# Backup Status Checker
echo "🔍 GIT BACKUP STATUS REPORT"
echo "============================"
echo ""

echo "📅 Last Backup Information:"
echo "Last commit: $(git log -1 --format='%cd' --date=local)"
echo "Commit hash: $(git log -1 --format='%h')"
echo "Message: $(git log -1 --format='%s')"
echo ""

echo "🌐 Remote Sync Status:"
git fetch origin main
LOCAL=$(git rev-parse main)
REMOTE=$(git rev-parse origin/main)

if [ $LOCAL = $REMOTE ]; then
    echo "✅ Local and remote are in sync"
else
    echo "⚠️  Local and remote are out of sync!"
    echo "   Push required: git push origin main"
fi
echo ""

echo "📁 Current Repository Size:"
du -sh .git/
echo ""

echo "📝 Recent Backup History:"
git log --oneline -5
echo ""

echo "🔄 Files with uncommitted changes:"
if [[ -n $(git status --porcelain) ]]; then
    git status --porcelain
    echo ""
    echo "⚠️  Run backup to save these changes!"
else
    echo "✅ No uncommitted changes"
fi