# 🚀 Quick Start Guide

Get up and running with Azure DevOps Project Cloner in 2 minutes!

## ⚡ Instant Usage

```bash
# 1. Setup (one-time only)
./azure-cloner.sh setup

# 2. Start cloning with interactive mode
./azure-cloner.sh interactive
```

That's it! The tool handles Azure authentication and repository discovery automatically.

## 🎮 Interactive Mode Controls

Once in interactive mode:

- `↑↓` - Navigate through repositories
- `s` - Select/deselect repository (☐ ↔ ☑)
- `a` - Select all repositories
- `n` - Clear all selections
- `Enter` - Clone selected repositories
- `q` - Quit

## 🔧 Troubleshooting

### "Azure CLI not found"
```bash
brew install azure-cli
```

### "Authentication required"
```bash
az login
az devops login --organization https://dev.azure.com/YourOrg
```

### "Key not working"
```bash
./azure-cloner.sh test-keys  # Test keyboard input
```

## 🎯 Pro Tips

- **First time**: Run `./azure-cloner.sh setup` to configure your organization
- **Bulk selection**: Use numbered mode for ranges like `1-10 15 20-25`
- **Existing repos**: Tool automatically skips directories that already exist
- **Fresh repos**: Delete `repositories.txt` to refresh the repository list

## 📋 All Available Modes

```bash
./azure-cloner.sh interactive  # Arrow keys + visual selection
./azure-cloner.sh numbered     # Number-based selection (1-5 8 10)  
./azure-cloner.sh manual       # Type repository names manually
```

Happy cloning! 🎉