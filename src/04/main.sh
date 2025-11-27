#!/bin/bash

# Source all function files
source ./color.sh
source ./info.sh

# Configuration file
CONFIG_FILE="config.conf"

read_config_file() {
    declare -gA CONFIG
    
    # Set defaults first
    CONFIG[column1_background]=$DEFAULT_COLUMN1_BACKGROUND
    CONFIG[column1_font_color]=$DEFAULT_COLUMN1_FONT
    CONFIG[column2_background]=$DEFAULT_COLUMN2_BACKGROUND
    CONFIG[column2_font_color]=$DEFAULT_COLUMN2_FONT
    
    # Read from config file if it exists
    if [[ -f "$CONFIG_FILE" ]]; then
        while IFS='=' read -r key value; do
            # Remove whitespace and comments
            key=$(echo "$key" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
            value=$(echo "$value" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//; s/#.*$//')
            
            if [[ -n "$key" && -n "$value" && "$key" =~ ^(column1_background|column1_font_color|column2_background|column2_font_color)$ ]]; then
                if [[ "$value" =~ ^[1-6]$ ]]; then
                    CONFIG["$key"]="$value"
                else
                    echo "Warning: Invalid value '$value' for $key. Using default."
                fi
            fi
        done < "$CONFIG_FILE"
    else
        echo "Config file '$CONFIG_FILE' not found. Using default color scheme."
    fi
}

validate_colors() {
    local bg1="${CONFIG[column1_background]}"
    local font1="${CONFIG[column1_font_color]}"
    local bg2="${CONFIG[column2_background]}"
    local font2="${CONFIG[column2_font_color]}"
    
    if [[ "$bg1" -eq "$font1" ]]; then
        echo "Error: Column 1 background ($bg1) and font ($font1) colors cannot match."
        echo "Please fix the configuration file and run the script again."
        exit 1
    fi
    
    if [[ "$bg2" -eq "$font2" ]]; then
        echo "Error: Column 2 background ($bg2) and font ($font2) colors cannot match."
        echo "Please fix the configuration file and run the script again."
        exit 1
    fi
    
    # Set global color variables
    BG_NAME=${BG_COLORS[$bg1]}
    FONT_NAME=${COLORS[$font1]}
    BG_VALUE=${BG_COLORS[$bg2]}
    FONT_VALUE=${COLORS[$font2]}
}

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

display_color_scheme() {
    echo
    echo "Color Scheme:"
    
    local bg1="${CONFIG[column1_background]}"
    local font1="${CONFIG[column1_font_color]}"
    local bg2="${CONFIG[column2_background]}"
    local font2="${CONFIG[column2_font_color]}"
    
    # Column 1 background
    if [[ "$bg1" == "$DEFAULT_COLUMN1_BACKGROUND" ]]; then
        echo "Column 1 background = default (${COLOR_NAMES[$bg1]})"
    else
        echo "Column 1 background = $bg1 (${COLOR_NAMES[$bg1]})"
    fi
    
    # Column 1 font color
    if [[ "$font1" == "$DEFAULT_COLUMN1_FONT" ]]; then
        echo "Column 1 font color = default (${COLOR_NAMES[$font1]})"
    else
        echo "Column 1 font color = $font1 (${COLOR_NAMES[$font1]})"
    fi
    
    # Column 2 background
    if [[ "$bg2" == "$DEFAULT_COLUMN2_BACKGROUND" ]]; then
        echo "Column 2 background = default (${COLOR_NAMES[$bg2]})"
    else
        echo "Column 2 background = $bg2 (${COLOR_NAMES[$bg2]})"
    fi
    
    # Column 2 font color
    if [[ "$font2" == "$DEFAULT_COLUMN2_FONT" ]]; then
        echo "Column 2 font color = default (${COLOR_NAMES[$font2]})"
    else
        echo "Column 2 font color = $font2 (${COLOR_NAMES[$font2]})"
    fi
}

main() {
    read_config_file
    validate_colors
    
    echo "System Information Collector (Config File)"
    echo "=========================================="
    
    collect_system_data
    display_system_info
    display_color_scheme
}

main "$@"
