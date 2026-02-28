#!/bin/bash

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Load .env from script directory
if [ -f "$SCRIPT_DIR/.env" ]; then
    source "$SCRIPT_DIR/.env"
fi

if [ -z "$WEBHOOK_URL" ]; then
    echo "Error: WEBHOOK_URL not set."
    exit 1
fi

echo "DEBUG: WEBHOOK_URL=$WEBHOOK_URL"

# -----------------------------
# Environment
# -----------------------------
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

#WEBHOOK_URL=""
STATE_FILE="/tmp/server_health_state"

DISK_THRESHOLD=80
MEM_THRESHOLD=80
CPU_THRESHOLD=80

TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
HOSTNAME=$(hostname)

EXIT_STATUS=0

echo "======================================"
echo "Server Health Check - $TIMESTAMP"
echo "======================================"

# -----------------------------
# Disk Check
# -----------------------------
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
echo "Disk Usage: $DISK_USAGE%"

if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]; then
    echo "⚠️ Disk usage exceeded threshold!"
    EXIT_STATUS=1
else
    echo "✅ Disk usage is under control."
fi

echo ""

# -----------------------------
# Memory Check
# -----------------------------
MEM_USAGE=$(free | awk '/Mem:/ {printf("%.0f"), $3/$2 * 100}')
echo "Memory Usage: $MEM_USAGE%"

if [ "$MEM_USAGE" -ge "$MEM_THRESHOLD" ]; then
    echo "⚠️ Memory usage exceeded threshold!"
    EXIT_STATUS=1
else
    echo "✅ Memory usage is under control."
fi

echo ""

# -----------------------------
# CPU Check
# -----------------------------
CPU_USAGE=$(top -bn1 | awk '/Cpu\(s\)/ {print 100 - $8}' | cut -d'.' -f1)
echo "CPU Usage: $CPU_USAGE%"

if [ "$CPU_USAGE" -ge "$CPU_THRESHOLD" ]; then
    echo "⚠️ CPU usage exceeded threshold!"
    EXIT_STATUS=1
else
    echo "✅ CPU usage is under control."
fi

echo ""

# -----------------------------
# Service Check
# -----------------------------
SERVICES=("ssh" "cron" )

for SERVICE in "${SERVICES[@]}"; do
    if systemctl is-active --quiet "$SERVICE"; then
        echo "✅ $SERVICE service is running."
    else
        echo "❌ $SERVICE service is NOT running."
        EXIT_STATUS=1
    fi
done

echo ""
echo "Health Check Completed."
echo ""

# -----------------------------
# State Handling
# -----------------------------
PREVIOUS_STATE="healthy"

if [ -f "$STATE_FILE" ]; then
    PREVIOUS_STATE=$(cat "$STATE_FILE")
fi

CURRENT_STATE="healthy"
if [ "$EXIT_STATUS" -ne 0 ]; then
    CURRENT_STATE="unhealthy"
fi

# -----------------------------
# Alert Logic (Rate Limited)
# -----------------------------
if [ "$CURRENT_STATE" != "$PREVIOUS_STATE" ]; then

    if [ "$CURRENT_STATE" = "unhealthy" ]; then
        MESSAGE=$(printf "🚨 SERVER ALERT 🚨\nHost: %s\nDisk: %s%%\nMemory: %s%%\nCPU: %s%%\nTime: %s" \
        "$HOSTNAME" "$DISK_USAGE" "$MEM_USAGE" "$CPU_USAGE" "$TIMESTAMP")
    else
        MESSAGE=$(printf "✅ SERVER RECOVERED ✅\nHost: %s\nTime: %s" \
        "$HOSTNAME" "$TIMESTAMP")
    fi

    echo "Sending alert..."

    JSON_PAYLOAD=$(jq -n --arg msg "$MESSAGE" '{content: $msg}')

    curl -H "Content-Type: application/json" \
    -X POST \
    -d "$JSON_PAYLOAD" \
    "$WEBHOOK_URL"

    echo "$CURRENT_STATE" > "$STATE_FILE"
fi

exit $EXIT_STATUS
