#!/bin/bash

# Azure DevOps Project Cloner
# A powerful tool to selectively clone repositories from Azure DevOps  
# Author: Paa-Kofi Aidoo <paakofiaidoo17@gmail.com>
# https://github.com/paakofiaidoo/azure-devops-cloner

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ORG_URL=""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

print_banner() {
    echo -e "${BLUE}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                 Azure DevOps Project Cloner                 ║"
    echo "║              Selective Repository Cloning Tool              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

show_help() {
    print_banner
    echo -e "${GREEN}Usage:${NC}"
    echo "  ./azure-cloner.sh [command] [options]"
    echo ""
    echo -e "${GREEN}Commands:${NC}"
    echo "  setup              Setup Azure DevOps authentication and organization"
    echo "  list               List all repositories in your project"
    echo "  interactive        Launch interactive repository selector (recommended)"
    echo "  numbered           Use numbered selection interface"
    echo "  manual             Manually enter repository names"
    echo "  test-keys          Test keyboard input (for troubleshooting)"
    echo "  help               Show this help message"
    echo ""
    echo -e "${GREEN}Examples:${NC}"
    echo "  ./azure-cloner.sh setup"
    echo "  ./azure-cloner.sh interactive"
    echo "  ./azure-cloner.sh list > my-repos.txt"
    echo ""
    echo -e "${GREEN}Prerequisites:${NC}"
    echo "  - Azure CLI installed (az command)"
    echo "  - Git installed"
    echo "  - Azure DevOps authentication configured"
}

setup_azure() {
    print_banner
    echo -e "${YELLOW}Setting up Azure DevOps connection...${NC}"
    echo ""
    
    # Check if Azure CLI is installed
    if ! command -v az &> /dev/null; then
        echo -e "${RED}❌ Azure CLI not found!${NC}"
        echo "Please install Azure CLI first:"
        echo "  brew install azure-cli"
        exit 1
    fi
    
    # Check if DevOps extension is installed
    echo "Installing Azure DevOps extension..."
    az extension add --name azure-devops --only-show-errors 2>/dev/null || true
    
    echo ""
    read -p "Enter your Azure DevOps Organization URL (e.g., https://dev.azure.com/YourOrg): " org_url
    read -p "Enter your Project name: " project_name
    
    # Configure defaults
    az devops configure --defaults organization="$org_url" project="$project_name"
    
    # Test connection
    echo ""
    echo -e "${YELLOW}Testing connection...${NC}"
    if az repos list --output table &>/dev/null; then
        echo -e "${GREEN}✅ Connection successful!${NC}"
        
        # Save configuration
        echo "ORG_URL=\"$org_url\"" > "$SCRIPT_DIR/.azure-config"
        echo "PROJECT_NAME=\"$project_name\"" >> "$SCRIPT_DIR/.azure-config"
        
        echo ""
        echo "Setup complete! You can now run:"
        echo "  ./azure-cloner.sh interactive"
    else
        echo -e "${RED}❌ Connection failed!${NC}"
        echo "Please check your credentials and try again."
        echo "You may need to authenticate with:"
        echo "  az login"
        echo "  az devops login --organization $org_url"
        exit 1
    fi
}

list_repositories() {
    if ! az repos list --output tsv --query "[].name" 2>/dev/null; then
        echo -e "${RED}❌ Failed to list repositories${NC}"
        echo "Please run: ./azure-cloner.sh setup"
        exit 1
    fi
}

update_repo_list() {
    echo -e "${YELLOW}Updating repository list...${NC}"
    az repos list --output tsv --query "[].name" > "$SCRIPT_DIR/repositories.txt"
    local count=$(wc -l < "$SCRIPT_DIR/repositories.txt")
    echo -e "${GREEN}✅ Found $count repositories${NC}"
}

case "${1:-help}" in
    "setup")
        setup_azure
        ;;
    "list")
        list_repositories
        ;;
    "interactive")
        update_repo_list
        cd "$SCRIPT_DIR"
        ./clone-interactive.sh
        ;;
    "numbered")
        update_repo_list
        cd "$SCRIPT_DIR"
        ./clone-numbered.sh
        ;;
    "manual")
        cd "$SCRIPT_DIR"
        ./clone-manual.sh
        ;;
    "test-keys")
        cd "$SCRIPT_DIR"
        ./test_keys.sh
        ;;
    "help"|"--help"|"-h")
        show_help
        ;;
    *)
        echo -e "${RED}Unknown command: $1${NC}"
        echo ""
        show_help
        exit 1
        ;;
esac