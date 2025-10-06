#!/bin/bash

# Interactive Azure DevOps Repository Cloner with Checkboxes
# Usage: ./interactive_clone.sh

ORG_URL="https://Every-Flow@dev.azure.com/Every-Flow/Apps/_git"

# Read repositories from file
if [ ! -f "repositories.txt" ]; then
    echo "❌ repositories.txt file not found!"
    echo "Run: az repos list --output tsv --query \"[].name\" > repositories.txt"
    exit 1
fi

# Load repositories into array, filtering out empty lines
REPOS=()
while IFS= read -r line; do
    if [[ -n "$line" ]]; then
        REPOS+=("$line")
    fi
done < repositories.txt

if [ ${#REPOS[@]} -eq 0 ]; then
    echo "❌ No repositories found in repositories.txt"
    exit 1
fi

# Initialize selection array (all false)
SELECTED=()
for i in "${!REPOS[@]}"; do
    SELECTED[$i]="false"
done

CURRENT_INDEX=0

# Function to draw the menu
draw_menu() {
    clear
    echo "🚀 Azure DevOps Repository Selector"
    echo "===================================="
    echo "Organization: Every-Flow | Project: Apps"
    echo ""
    echo "📋 Select repositories to clone:"
    echo "   ↑↓ Navigate | [s] Select/Deselect | [ENTER] Clone Selected | [q] Quit"
    echo ""
    
    # Calculate display window
    local start_idx=0
    local end_idx=$((${#REPOS[@]} - 1))
    local window_size=15
    
    if [ ${#REPOS[@]} -gt $window_size ]; then
        if [ $CURRENT_INDEX -gt $((window_size / 2)) ]; then
            start_idx=$((CURRENT_INDEX - window_size / 2))
        fi
        if [ $start_idx -gt $((${#REPOS[@]} - window_size)) ]; then
            start_idx=$((${#REPOS[@]} - window_size))
        fi
        end_idx=$((start_idx + window_size - 1))
        if [ $end_idx -ge ${#REPOS[@]} ]; then
            end_idx=$((${#REPOS[@]} - 1))
        fi
    fi
    
    # Show scroll indicator
    if [ $start_idx -gt 0 ]; then
        echo "   ↑ (more repositories above)"
    fi
    
    # Display repositories
    for i in $(seq $start_idx $end_idx); do
        local checkbox="☐"
        local arrow="  "
        
        if [ "${SELECTED[$i]}" = "true" ]; then
            checkbox="☑"
        fi
        
        if [ $i -eq $CURRENT_INDEX ]; then
            arrow="→ "
            # Highlight current item
            if [ "${SELECTED[$i]}" = "true" ]; then
                printf "\033[32m%s%s %s\033[0m\n" "$arrow" "$checkbox" "${REPOS[$i]}"
            else
                printf "\033[33m%s%s %s\033[0m\n" "$arrow" "$checkbox" "${REPOS[$i]}"
            fi
        else
            if [ "${SELECTED[$i]}" = "true" ]; then
                printf "\033[32m%s%s %s\033[0m\n" "$arrow" "$checkbox" "${REPOS[$i]}"
            else
                printf "%s%s %s\n" "$arrow" "$checkbox" "${REPOS[$i]}"
            fi
        fi
    done
    
    # Show scroll indicator
    if [ $end_idx -lt $((${#REPOS[@]} - 1)) ]; then
        echo "   ↓ (more repositories below)"
    fi
    
    echo ""
    
    # Show selection summary
    local selected_count=0
    for sel in "${SELECTED[@]}"; do
        if [ "$sel" = "true" ]; then
            ((selected_count++))
        fi
    done
    
    echo "📊 Selected: $selected_count / ${#REPOS[@]} repositories"
}

# Function to handle key input
handle_input() {
    local key char1 char2
    
    # Read first character
    read -rsn1 key
    
    if [[ $key == $'\x1b' ]]; then
        # Escape sequence - read next two characters
        read -rsn1 char1
        read -rsn1 char2
        
        if [[ $char1 == '[' ]]; then
            case $char2 in
                'A') # Up arrow
                    if [ $CURRENT_INDEX -gt 0 ]; then
                        ((CURRENT_INDEX--))
                    fi
                    ;;
                'B') # Down arrow
                    if [ $CURRENT_INDEX -lt $((${#REPOS[@]} - 1)) ]; then
                        ((CURRENT_INDEX++))
                    fi
                    ;;
            esac
        fi
    else
        case "$key" in
            's'|'S') # s key - toggle selection
                if [ "${SELECTED[$CURRENT_INDEX]}" = "true" ]; then
                    SELECTED[$CURRENT_INDEX]="false"
                else
                    SELECTED[$CURRENT_INDEX]="true"
                fi
                ;;
            '') # Enter key
                return 1
                ;;
            'q'|'Q') # Quit
                clear
                echo "❌ Cancelled by user"
                exit 0
                ;;
            'a'|'A') # Select all
                for i in "${!SELECTED[@]}"; do
                    SELECTED[$i]="true"
                done
                ;;
            'n'|'N') # Select none
                for i in "${!SELECTED[@]}"; do
                    SELECTED[$i]="false"
                done
                ;;
        esac
    fi
    return 0
}

# Main interactive loop
echo "Loading repositories..."
sleep 1

while true; do
    draw_menu
    echo "Shortcuts: [a] Select All | [n] Select None | [q] Quit | [s] Toggle | [ENTER] Start Cloning"
    
    if ! handle_input; then
        break
    fi
done

# Collect selected repositories
SELECTED_REPOS=()
for i in "${!REPOS[@]}"; do
    if [ "${SELECTED[$i]}" = "true" ]; then
        SELECTED_REPOS+=("${REPOS[$i]}")
    fi
done

if [ ${#SELECTED_REPOS[@]} -eq 0 ]; then
    echo ""
    echo "❌ No repositories selected"
    exit 0
fi

# Show final selection
clear
echo "🚀 Ready to Clone Selected Repositories"
echo "======================================"
echo ""
echo "📥 Selected repositories (${#SELECTED_REPOS[@]}):"
for i in "${!SELECTED_REPOS[@]}"; do
    printf "%3d) %s\n" $((i+1)) "${SELECTED_REPOS[$i]}"
done

echo ""
read -p "Proceed with cloning these ${#SELECTED_REPOS[@]} repositories? (y/N): " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "🔄 Starting clone process..."
    
    for repo_name in "${SELECTED_REPOS[@]}"; do
        echo ""
        echo "📥 Cloning: $repo_name"
        
        if [ -d "$repo_name" ]; then
            echo "⚠️  Directory '$repo_name' already exists, skipping..."
        else
            git clone "$ORG_URL/$repo_name" "$repo_name"
            if [ $? -eq 0 ]; then
                echo "✅ Successfully cloned: $repo_name"
            else
                echo "❌ Failed to clone: $repo_name"
            fi
        fi
    done
    
    echo ""
    echo "🎉 Clone process completed!"
    echo "📊 Successfully processed ${#SELECTED_REPOS[@]} repositories"
else
    echo "❌ Clone cancelled by user"
fi