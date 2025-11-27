#!/bin/bash

collect_system_data() {
    declare -gA SYSTEM_DATA
    
    # Basic system info
    SYSTEM_DATA[HOSTNAME]=$(get_hostname_info)
    SYSTEM_DATA[TIMEZONE]=$(get_timezone_info)
    SYSTEM_DATA[USER]=$(whoami)
    SYSTEM_DATA[OS]=$(get_os_info)
    SYSTEM_DATA[DATE]=$(date "+%d %b %Y %H:%M:%S")
    SYSTEM_DATA[UPTIME]=$(uptime -p | sed 's/up //')
    SYSTEM_DATA[UPTIME_SEC]=$(awk '{print int($1)}' /proc/uptime)
    
    # Network info
    IFS=';' read -r ip mask gateway interface <<< "$(get_network_info)"
    SYSTEM_DATA[IP]="$ip"
    SYSTEM_DATA[MASK]="$mask"
    SYSTEM_DATA[GATEWAY]="$gateway"
    
    # Memory info
    IFS=';' read -r ram_total ram_used ram_free <<< "$(get_memory_info)"
    SYSTEM_DATA[RAM_TOTAL]="$ram_total"
    SYSTEM_DATA[RAM_USED]="$ram_used"
    SYSTEM_DATA[RAM_FREE]="$ram_free"
    
    # Disk info
    IFS=';' read -r disk_total disk_used disk_free <<< "$(get_disk_info)"
    SYSTEM_DATA[SPACE_ROOT]="$disk_total"
    SYSTEM_DATA[SPACE_ROOT_USED]="$disk_used"
    SYSTEM_DATA[SPACE_ROOT_FREE]="$disk_free"
}
