#!/bin/bash

display_system_info() {
    echo "=== SYSTEM INFORMATION ==="
    echo "HOSTNAME = ${SYSTEM_DATA[HOSTNAME]}"
    echo "TIMEZONE = ${SYSTEM_DATA[TIMEZONE]}"
    echo "USER = ${SYSTEM_DATA[USER]}"
    echo "OS = ${SYSTEM_DATA[OS]}"
    echo "DATE = ${SYSTEM_DATA[DATE]}"
    echo "UPTIME = ${SYSTEM_DATA[UPTIME]}"
    echo "UPTIME_SEC = ${SYSTEM_DATA[UPTIME_SEC]}"
    echo "IP = ${SYSTEM_DATA[IP]}"
    echo "MASK = ${SYSTEM_DATA[MASK]}"
    echo "GATEWAY = ${SYSTEM_DATA[GATEWAY]}"
    echo "RAM_TOTAL = ${SYSTEM_DATA[RAM_TOTAL]} GB"
    echo "RAM_USED = ${SYSTEM_DATA[RAM_USED]} GB"
    echo "RAM_FREE = ${SYSTEM_DATA[RAM_FREE]} GB"
    echo "SPACE_ROOT = ${SYSTEM_DATA[SPACE_ROOT]} MB"
    echo "SPACE_ROOT_USED = ${SYSTEM_DATA[SPACE_ROOT_USED]} MB"
    echo "SPACE_ROOT_FREE = ${SYSTEM_DATA[SPACE_ROOT_FREE]} MB"
}

save_to_file() {
    local filename=$(date +"%d_%m_%y_%H_%M_%S").status
    
    {
        echo "HOSTNAME = ${SYSTEM_DATA[HOSTNAME]}"
        echo "TIMEZONE = ${SYSTEM_DATA[TIMEZONE]}"
        echo "USER = ${SYSTEM_DATA[USER]}"
        echo "OS = ${SYSTEM_DATA[OS]}"
        echo "DATE = ${SYSTEM_DATA[DATE]}"
        echo "UPTIME = ${SYSTEM_DATA[UPTIME]}"
        echo "UPTIME_SEC = ${SYSTEM_DATA[UPTIME_SEC]}"
        echo "IP = ${SYSTEM_DATA[IP]}"
        echo "MASK = ${SYSTEM_DATA[MASK]}"
        echo "GATEWAY = ${SYSTEM_DATA[GATEWAY]}"
        echo "RAM_TOTAL = ${SYSTEM_DATA[RAM_TOTAL]} GB"
        echo "RAM_USED = ${SYSTEM_DATA[RAM_USED]} GB"
        echo "RAM_FREE = ${SYSTEM_DATA[RAM_FREE]} GB"
        echo "SPACE_ROOT = ${SYSTEM_DATA[SPACE_ROOT]} MB"
        echo "SPACE_ROOT_USED = ${SYSTEM_DATA[SPACE_ROOT_USED]} MB"
        echo "SPACE_ROOT_FREE = ${SYSTEM_DATA[SPACE_ROOT_FREE]} MB"
    } > "$filename"
    
    echo "✓ Data saved to: $filename"
}
