#!/bin/bash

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
