#!/bin/bash

# Numbered Repository Selector for Azure DevOps
# Usage: ./clone-numbered.sh

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

# Load configuration if exists
if [ -f ".azure-config" ]; then
    source .azure-config
else
    ORG_URL="https://Every-Flow@dev.azure.com/Every-Flow/Apps/_git"
fi

# Function to fetch repositories
fetch_repositories() {
    echo -e "${YELLOW}Fetching repositories from Azure DevOps...${NC}"
    
    if ! command -v az &> /dev/null; then
        echo -e "${RED}❌ Azure CLI not found!${NC}"
        exit 1
    fi
    
    if az repos list --output tsv --query "[].name" > repositories.txt 2>/dev/null; then
        local count=$(wc -l < repositories.txt)
        echo -e "${GREEN}✅ Found $count repositories${NC}"
    else
        echo -e "${YELLOW}Please authenticate: az login && az devops login${NC}"
        exit 1
    fi
}

# Fetch repositories if needed
if [ ! -f "repositories.txt" ] || [ ! -s "repositories.txt" ]; then
    fetch_repositories
fi

# Load repositories
REPOS=()
while IFS= read -r line; do
    if [[ -n "$line" ]]; then
        REPOS+=("$line")
    fi
done < repositories.txt

if [ ${#REPOS[@]} -eq 0 ]; then
    echo "❌ No repositories found"
    exit 1
fi

# Show repositories with numbers
echo "🚀 Azure DevOps Repository Selector"
echo "===================================="
echo "Found ${#REPOS[@]} repositories:"
echo ""

for i in "${!REPOS[@]}"; do
    printf "%3d) %s\n" $((i+1)) "${REPOS[$i]}"
done

echo ""
echo "📝 Selection options:"
echo "   • Enter numbers separated by spaces (e.g: 1 3 5 7-10 15)"
echo "   • Use ranges with dash (e.g: 1-5 means repositories 1,2,3,4,5)"
echo "   • Type 'all' to select all repositories"
echo "   • Type 'quit' or 'q' to exit"
echo ""

while true; do
    read -p "Your selection: " selection
    
    if [[ "$selection" =~ ^[Qq](uit)?$ ]]; then
        echo "❌ Exiting..."
        exit 0
    elif [[ "$selection" == "all" ]]; then
        SELECTED_REPOS=("${REPOS[@]}")
        break
    else
        # Parse selection
        SELECTED_REPOS=()
        IFS=' ' read -ra PARTS <<< "$selection"
        
        for part in "${PARTS[@]}"; do
            if [[ "$part" =~ ^([0-9]+)-([0-9]+)$ ]]; then
                # Range like 1-5
                start=${BASH_REMATCH[1]}
                end=${BASH_REMATCH[2]}
                
                if [ "$start" -ge 1 ] && [ "$end" -le ${#REPOS[@]} ] && [ "$start" -le "$end" ]; then
                    for ((j=start; j<=end; j++)); do
                        SELECTED_REPOS+=("${REPOS[$((j-1))]}")
                    done
                else
                    echo "⚠️  Invalid range: $part"
                fi
            elif [[ "$part" =~ ^[0-9]+$ ]]; then
                # Single number
                if [ "$part" -ge 1 ] && [ "$part" -le ${#REPOS[@]} ]; then
                    SELECTED_REPOS+=("${REPOS[$((part-1))]}")
                else
                    echo "⚠️  Invalid number: $part"
                fi
            else
                echo "⚠️  Invalid input: $part"
            fi
        done
        
        if [ ${#SELECTED_REPOS[@]} -gt 0 ]; then
            # Remove duplicates
            UNIQUE_REPOS=($(printf '%s\n' "${SELECTED_REPOS[@]}" | sort -u))
            SELECTED_REPOS=("${UNIQUE_REPOS[@]}")
            break
        else
            echo "❌ No valid repositories selected. Try again."
        fi
    fi
done

# Show selection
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
    
    SUCCESS_COUNT=0
    SKIP_COUNT=0
    FAIL_COUNT=0
    
    for repo_name in "${SELECTED_REPOS[@]}"; do
        echo ""
        echo "📥 Cloning: $repo_name"
        
        if [ -d "$repo_name" ]; then
            echo "⚠️  Directory '$repo_name' already exists, skipping..."
            ((SKIP_COUNT++))
        else
            if git clone "$ORG_URL/$repo_name" "$repo_name" 2>/dev/null; then
                echo "✅ Successfully cloned: $repo_name"
                ((SUCCESS_COUNT++))
            else
                echo "❌ Failed to clone: $repo_name"
                ((FAIL_COUNT++))
            fi
        fi
    done
    
    echo ""
    echo "🎉 Clone process completed!"
    echo "📊 Summary: $SUCCESS_COUNT successful, $SKIP_COUNT skipped, $FAIL_COUNT failed"
else
    echo "❌ Clone cancelled by user"
fi