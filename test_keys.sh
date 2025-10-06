#!/bin/bash

echo "Key Test - Press keys and see what's detected:"
echo "Press 'q' to quit"

while true; do
    echo -n "Press a key: "
    read -rsn1 key
    
    if [[ $key == $'\x1b' ]]; then
        read -rsn1 char1
        read -rsn1 char2
        echo "Arrow key detected: $char1$char2"
        if [[ $char1 == '[' ]]; then
            case $char2 in
                'A') echo "UP ARROW" ;;
                'B') echo "DOWN ARROW" ;;
                *) echo "Other arrow: $char2" ;;
            esac
        fi
    else
        case "$key" in
            'q') echo "QUIT"; exit 0 ;;
            's') echo "S KEY DETECTED!" ;;
            '') echo "ENTER KEY DETECTED!" ;;
            ' ') echo "SPACE KEY DETECTED!" ;;
            *) echo "Other key: '$key' (ASCII: $(printf '%d' "'$key"))" ;;
        esac
    fi
done