#!/bin/bash

# Manual Azure DevOps Repository Cloner
# Usage: ./clone-manual.sh

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

# Load configuration if exists
if [ -f ".azure-config" ]; then
    source .azure-config
else
    ORG_URL="https://Every-Flow@dev.azure.com/Every-Flow/Apps/_git"
fi

echo "🚀 Azure DevOps Repository Cloner"
echo "=================================="
echo "Organization: Every-Flow"
echo "Project: Apps"
echo ""

echo "Please provide repository names (one per line)."
echo "When finished, type 'done' and press Enter:"
echo ""

REPOS=()
while true; do
    read -p "Repository name (or 'done' to finish): " repo_name
    
    if [[ "$repo_name" == "done" ]]; then
        break
    elif [[ -n "$repo_name" ]]; then
        REPOS+=("$repo_name")
        echo "✅ Added: $repo_name"
    fi
done

if [ ${#REPOS[@]} -eq 0 ]; then
    echo "❌ No repositories provided"
    exit 1
fi

echo ""
echo "📋 Repositories to clone:"
for i in "${!REPOS[@]}"; do
    printf "%3d) %s\n" $((i+1)) "${REPOS[$i]}"
done

echo ""
read -p "Proceed with cloning these ${#REPOS[@]} repositories? (y/N): " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🔄 Starting clone process..."
    
    for repo_name in "${REPOS[@]}"; do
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
else
    echo "❌ Clone cancelled by user"
fi