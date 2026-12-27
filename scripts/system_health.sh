#!/bin/bash

# System Health Monitoring Script

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80

echo "=================================="
echo "       SYSTEM HEALTH REPORT"
echo "=================================="

# CPU Usage
CPU_USAGE=$(awk '
/^cpu / {
    idle = $5
    total = 0
    for (i = 2; i <= NF; i++) total += $i
    print total, idle
}' /proc/stat | {
    read total1 idle1
    sleep 1
    read total2 idle2 < <(awk '
    /^cpu / {
        idle = $5
        total = 0
        for (i = 2; i <= NF; i++) total += $i
        print total, idle
    }' /proc/stat)

    awk -v t1="$total1" -v i1="$idle1" \
        -v t2="$total2" -v i2="$idle2" \
        'BEGIN {printf "%.0f", (1 - (i2-i1)/(t2-t1))*100}'
})
echo "CPU Usage: ${CPU_USAGE}%"

if [ "$CPU_USAGE" -ge "$CPU_THRESHOLD" ]; then
    echo "CPU Status: WARNING - High utilization!"
else
    echo "CPU Status: HEALTHY"
fi

# Memory Usage
MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.0f", $3/$2 * 100}')

echo "Memory Usage: ${MEMORY_USAGE}%"

if [ "$MEMORY_USAGE" -ge "$MEMORY_THRESHOLD" ]; then
    echo "Memory Status: WARNING - High utilization!"
else
    echo "Memory Status: HEALTHY"
fi

# Disk Usage
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | tr -d '%')

echo "Disk Usage: ${DISK_USAGE}%"

if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]; then
    echo "Disk Status: WARNING - High utilization!"
else
    echo "Disk Status: HEALTHY"
fi

# Running Processes
PROCESS_COUNT=$(ps -e --no-headers | wc -l)

echo "Running Processes: ${PROCESS_COUNT}"

echo "=================================="
echo "       HEALTH CHECK COMPLETE"
echo "=================================="
