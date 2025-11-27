#!/bin/bash

# ===== COLOR CONFIGURATION =====
declare -A COLORS=(
    [1]='97'  # white
    [2]='31'  # red
    [3]='32'  # green
    [4]='34'  # blue
    [5]='35'  # purple
    [6]='30'  # black
)

declare -A BG_COLORS=(
    [1]='107' # white background
    [2]='41'  # red background
    [3]='42'  # green background
    [4]='44'  # blue background
    [5]='45'  # purple background
    [6]='40'  # black background
)

# ===== VALIDATION FUNCTIONS =====
validate_parameters() {
    if [ $# -ne 4 ]; then
        echo "Error: Exactly 4 parameters required."
        echo "Usage: $0 <bg_name> <font_name> <bg_value> <font_value>"
        echo "Colors: 1-white, 2-red, 3-green, 4-blue, 5-purple, 6-black"
        exit 1
    fi

    for param in "$@"; do
        if ! [[ "$param" =~ ^[1-6]$ ]]; then
            echo "Error: All parameters must be numbers from 1 to 6."
            echo "You provided: $@"
            exit 1
        fi
    done

    # Check for color conflicts
    if [ "$1" -eq "$2" ]; then
        echo "Error: Name background ($1) and name font ($2) colors cannot match."
        echo "Please run the script again with different colors."
        exit 1
    fi

    if [ "$3" -eq "$4" ]; then
        echo "Error: Value background ($3) and value font ($4) colors cannot match."
        echo "Please run the script again with different colors."
        exit 1
    fi

    # Set global color variables
    BG_NAME=${BG_COLORS[$1]}
    FONT_NAME=${COLORS[$2]}
    BG_VALUE=${BG_COLORS[$3]}
    FONT_VALUE=${COLORS[$4]}
}

# ===== COLOR FUNCTIONS =====
apply_name_style() {
    echo -e "\033[${FONT_NAME};${BG_NAME}m$1\033[0m"
}

apply_value_style() {
    echo -e "\033[${FONT_VALUE};${BG_VALUE}m$1\033[0m"
}

# ===== SYSTEM FUNCTIONS =====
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

# ===== DATA COLLECTION =====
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

# ===== DISPLAY FUNCTIONS =====
display_system_info() {
    echo "=== SYSTEM INFORMATION ==="
    
    echo -n "$(apply_name_style "HOSTNAME") = "
    echo "$(apply_value_style "${SYSTEM_DATA[HOSTNAME]}")"
    
    echo -n "$(apply_name_style "TIMEZONE") = "
    echo "$(apply_value_style "${SYSTEM_DATA[TIMEZONE]}")"
    
    echo -n "$(apply_name_style "USER") = "
    echo "$(apply_value_style "${SYSTEM_DATA[USER]}")"
    
    echo -n "$(apply_name_style "OS") = "
    echo "$(apply_value_style "${SYSTEM_DATA[OS]}")"
    
    echo -n "$(apply_name_style "DATE") = "
    echo "$(apply_value_style "${SYSTEM_DATA[DATE]}")"
    
    echo -n "$(apply_name_style "UPTIME") = "
    echo "$(apply_value_style "${SYSTEM_DATA[UPTIME]}")"
    
    echo -n "$(apply_name_style "UPTIME_SEC") = "
    echo "$(apply_value_style "${SYSTEM_DATA[UPTIME_SEC]}")"
    
    echo -n "$(apply_name_style "IP") = "
    echo "$(apply_value_style "${SYSTEM_DATA[IP]}")"
    
    echo -n "$(apply_name_style "MASK") = "
    echo "$(apply_value_style "${SYSTEM_DATA[MASK]}")"
    
    echo -n "$(apply_name_style "GATEWAY") = "
    echo "$(apply_value_style "${SYSTEM_DATA[GATEWAY]}")"
    
    echo -n "$(apply_name_style "RAM_TOTAL") = "
    echo "$(apply_value_style "${SYSTEM_DATA[RAM_TOTAL]} GB")"
    
    echo -n "$(apply_name_style "RAM_USED") = "
    echo "$(apply_value_style "${SYSTEM_DATA[RAM_USED]} GB")"
    
    echo -n "$(apply_name_style "RAM_FREE") = "
    echo "$(apply_value_style "${SYSTEM_DATA[RAM_FREE]} GB")"
    
    echo -n "$(apply_name_style "SPACE_ROOT") = "
    echo "$(apply_value_style "${SYSTEM_DATA[SPACE_ROOT]} MB")"
    
    echo -n "$(apply_name_style "SPACE_ROOT_USED") = "
    echo "$(apply_value_style "${SYSTEM_DATA[SPACE_ROOT_USED]} MB")"
    
    echo -n "$(apply_name_style "SPACE_ROOT_FREE") = "
    echo "$(apply_value_style "${SYSTEM_DATA[SPACE_ROOT_FREE]} MB")"
}

# ===== MAIN EXECUTION =====
main() {
    validate_parameters "$@"
    
    echo "Colorful System Information Collector"
    echo "====================================="
    echo "Name BG: $1, Name Font: $2, Value BG: $3, Value Font: $4"
    echo
    
    collect_system_data
    display_system_info
}

main "$@"
