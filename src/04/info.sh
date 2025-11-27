#!/bin/bash

# System information functions
get_hostname_info() {
    echo "$(hostname)"
}

get_network_info() {
    local interface=$(ip route get 1 2>/dev/null | awk '{print $5; exit}')
    
    if [[ -z "$interface" ]]; then
        echo ";;;"
        return
    fi
    
    local ip=$(ip addr show "$interface" 2>/dev/null | grep -oP 'inet \K[\d.]+' | head -1)
    local mask=$(ifconfig "$interface" 2>/dev/null | grep -oP 'netmask \K[\d.]+' | head -1)
    local gateway=$(ip route 2>/dev/null | grep default | awk '{print $3}' | head -1)
    
    echo "$ip;$mask;$gateway"
}

get_timezone_info() {
    local timezone=$(timedatectl show --property=Timezone --value 2>/dev/null || echo "Unknown")
    local offset=$(date +%z)
    local formatted_offset="${offset:0:3}:${offset:3:2}"
    echo "$timezone UTC $formatted_offset"
}

get_os_info() {
    if [[ -f /etc/os-release ]]; then
        source /etc/os-release
        echo "$PRETTY_NAME"
    else
        echo "Unknown OS"
    fi
}

get_memory_info() {
    local total used free
    read total used free <<< $(free -b | awk 'NR==2{print $2,$3,$4}')
    
    printf "%.3f;%.3f;%.3f" \
        $(echo "$total/1024/1024/1024" | bc -l) \
        $(echo "$used/1024/1024/1024" | bc -l) \
        $(echo "$free/1024/1024/1024" | bc -l)
}

get_disk_info() {
    local total used free
    read total used free <<< $(df / 2>/dev/null | awk 'NR==2{print $2,$3,$4}')
    
    printf "%.2f;%.2f;%.2f" \
        $(echo "$total/1024" | bc -l) \
        $(echo "$used/1024" | bc -l) \
        $(echo "$free/1024" | bc -l)
}

collect_system_data() {
    declare -gA SYSTEM_DATA
    
    SYSTEM_DATA[HOSTNAME]=$(get_hostname_info)
    SYSTEM_DATA[TIMEZONE]=$(get_timezone_info)
    SYSTEM_DATA[USER]=$(whoami)
    SYSTEM_DATA[OS]=$(get_os_info)
    SYSTEM_DATA[DATE]=$(date "+%d %b %Y %H:%M:%S")
    SYSTEM_DATA[UPTIME]=$(uptime -p | sed 's/up //')
    SYSTEM_DATA[UPTIME_SEC]=$(awk '{print int($1)}' /proc/uptime)
    
    IFS=';' read -r ip mask gateway <<< "$(get_network_info)"
    SYSTEM_DATA[IP]="$ip"
    SYSTEM_DATA[MASK]="$mask"
    SYSTEM_DATA[GATEWAY]="$gateway"
    
    IFS=';' read -r ram_total ram_used ram_free <<< "$(get_memory_info)"
    SYSTEM_DATA[RAM_TOTAL]="$ram_total"
    SYSTEM_DATA[RAM_USED]="$ram_used"
    SYSTEM_DATA[RAM_FREE]="$ram_free"
    
    IFS=';' read -r disk_total disk_used disk_free <<< "$(get_disk_info)"
    SYSTEM_DATA[SPACE_ROOT]="$disk_total"
    SYSTEM_DATA[SPACE_ROOT_USED]="$disk_used"
    SYSTEM_DATA[SPACE_ROOT_FREE]="$disk_free"
}
