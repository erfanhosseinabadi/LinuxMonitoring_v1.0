#!/bin/bash

# Color configuration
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

declare -A COLOR_NAMES=(
    [1]="white"
    [2]="red"
    [3]="green"
    [4]="blue"
    [5]="purple"
    [6]="black"
)

# Default color scheme
DEFAULT_COLUMN1_BACKGROUND="6"
DEFAULT_COLUMN1_FONT="1"
DEFAULT_COLUMN2_BACKGROUND="2"
DEFAULT_COLUMN2_FONT="4"

# Color application functions
apply_name_style() {
    echo -e "\033[${FONT_NAME};${BG_NAME}m$1\033[0m"
}

apply_value_style() {
    echo -e "\033[${FONT_VALUE};${BG_VALUE}m$1\033[0m"
}
