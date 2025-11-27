#!/bin/bash

if [ $# -ne 1 ]; then
    echo "usage: $0 ,text."
    exit 1
fi

input="$1"

if [[ "$input" =~ ^-?[0-9]+([.][0-9]+)?$ ]] then
    echo "invalid input: the input cannot be a number"
    exit 1
fi

echo "$input"
