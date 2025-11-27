#!/bin/bash

get_hostname_info() {
    echo "$(hostname)"
}

get_network_info() {
    local interface=$(ip route get 1 2>/dev/null | awk '{print $5; exit}')
    
    if [[ -z "$interface" ]]; then
        echo ";;;"  # Return empty values
        return
    fi
    
    local ip=$(ip addr show "$interface" 2>/dev/null | grep -oP 'inet \K[\d.]+' | head -1)
    local mask=$(ifconfig "$interface" 2>/dev/null | grep -oP 'netmask \K[\d.]+' | head -1)
    local gateway=$(ip route 2>/dev/null | grep default | awk '{print $3}' | head -1)
    
    echo "$ip;$mask;$gateway;$interface"
}
