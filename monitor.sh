#!/bin/bash

# ================================
# Server Health Monitor Script
# Author: Your Name
# ================================

# Colors for output
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# Log file location
LOG_FILE="./logs/health_report.log"
DATE=$(date '+%Y-%m-%d %H:%M:%S')

# Thresholds
CPU_THRESHOLD=80
RAM_THRESHOLD=80
DISK_THRESHOLD=80

echo "================================" | tee -a $LOG_FILE
echo "Server Health Report" | tee -a $LOG_FILE
echo "Date: $DATE" | tee -a $LOG_FILE
echo "================================" | tee -a $LOG_FILE

# ── CPU Check ──
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'.' -f1)

if [ "$CPU_USAGE" -gt "$CPU_THRESHOLD" ]; then
    echo -e "${RED}CPU Usage: $CPU_USAGE% ⚠️ CRITICAL${NC}" | tee -a $LOG_FILE
else
    echo -e "${GREEN}CPU Usage: $CPU_USAGE% ✅ Normal${NC}" | tee -a $LOG_FILE
fi

# ── RAM Check ──
RAM_USAGE=$(free | grep Mem | awk '{printf("%.0f"), $3/$2 * 100}')

if [ "$RAM_USAGE" -gt "$RAM_THRESHOLD" ]; then
    echo -e "${RED}RAM Usage: $RAM_USAGE% ⚠️ CRITICAL${NC}" | tee -a $LOG_FILE
else
    echo -e "${GREEN}RAM Usage: $RAM_USAGE% ✅ Normal${NC}" | tee -a $LOG_FILE
fi

# ── Disk Check ──
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | cut -d'%' -f1)

if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    echo -e "${RED}Disk Usage: $DISK_USAGE% ⚠️ CRITICAL${NC}" | tee -a $LOG_FILE
else
    echo -e "${GREEN}Disk Usage: $DISK_USAGE% ✅ Normal${NC}" | tee -a $LOG_FILE
fi

# ── Services Check ──
SERVICES=("ssh" "ufw")
echo "" | tee -a $LOG_FILE
echo "Services Status:" | tee -a $LOG_FILE

for SERVICE in "${SERVICES[@]}"; do
    if systemctl is-active --quiet $SERVICE; then
        echo -e "${GREEN}$SERVICE: Running ✅${NC}" | tee -a $LOG_FILE
    else
        echo -e "${RED}$SERVICE: Stopped ⚠️${NC}" | tee -a $LOG_FILE
    fi
done

echo "================================" | tee -a $LOG_FILE
echo "" | tee -a $LOG_FILE
