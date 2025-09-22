#!/bin/bash

# Auto Backup Script untuk GenieACS
# Jalankan via crontab setiap hari

DATE=$(date +"%Y-%m-%d %H:%M:%S")
LOG_FILE="/root/backup.log"

echo "[$DATE] Starting automatic backup..." >> $LOG_FILE

cd /root

# Check for changes
if [[ -n $(git status --porcelain) ]]; then
    echo "[$DATE] Changes detected, creating backup..." >> $LOG_FILE
    
    # Add all changes
    git add .
    
    # Commit with timestamp
    git commit -m "Auto backup: $DATE"
    
    # Push to GitHub
    if git push origin main; then
        echo "[$DATE] Backup successful!" >> $LOG_FILE
    else
        echo "[$DATE] Backup failed!" >> $LOG_FILE
    fi
else
    echo "[$DATE] No changes detected" >> $LOG_FILE
fi

echo "[$DATE] Backup process completed" >> $LOG_FILE
echo "----------------------------------------" >> $LOG_FILE