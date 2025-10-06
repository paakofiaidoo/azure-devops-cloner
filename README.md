# Azure DevOps Project Cloner 🚀

A powerful, interactive tool for selectively cloning multiple repositories from Azure DevOps projects. Choose exactly which repositories you want to clone with an intuitive interface - no more manual git clone commands!

[![Shell](https://img.shields.io/badge/Shell-Bash/Zsh-green.svg)](https://www.gnu.org/software/bash/)
[![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20Linux-blue.svg)](https://github.com/paakofiaidoo/azure-devops-cloner)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Author](https://img.shields.io/badge/Author-Paa--Kofi%20Aidoo-blue.svg)](mailto:paakofiaidoo17@gmail.com)

## ✨ Features

- **🎮 Interactive Selection**: Navigate with arrow keys, select with 's' key
- **🔢 Numbered Selection**: Choose repositories by numbers and ranges (e.g., `1-5 8 10-15`)
- **📝 Manual Entry**: Type repository names manually
- **🎯 Smart Filtering**: Skip existing directories automatically
- **📊 Progress Tracking**: Real-time feedback during cloning
- **🔍 Repository Discovery**: Automatically fetch all repositories from your project
- **⚡ Bulk Operations**: Select all, select none, or custom selections
- **🛠️ Easy Setup**: One-command Azure DevOps authentication

## 🚀 Quick Start

### 1. Prerequisites

```bash
# Install Azure CLI (macOS)
brew install azure-cli

# Or download from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli

# Verify installation
az --version
git --version
```

### 2. Setup

```bash
# Clone this repository
git clone https://github.com/paakofiaidoo/azure-devops-cloner.git
cd azure-devops-cloner

# Make scripts executable
chmod +x *.sh

# Setup Azure DevOps connection
./azure-cloner.sh setup
```

### 3. Start Cloning!

```bash
# Launch interactive selector (recommended)
./azure-cloner.sh interactive
```

## 🎯 Usage Modes

### Interactive Mode (Recommended)
Navigate through repositories with arrow keys and select with 's':

```bash
./azure-cloner.sh interactive
```

**Controls:**
- `↑↓` - Navigate through repositories
- `s` - Select/deselect current repository
- `a` - Select all repositories
- `n` - Clear all selections
- `Enter` - Start cloning selected repositories
- `q` - Quit

### Numbered Selection Mode
Choose repositories by entering numbers:

```bash
./azure-cloner.sh numbered
```

**Examples:**
- `1 3 5` - Clone repositories 1, 3, and 5
- `1-10` - Clone repositories 1 through 10
- `1-5 8 10-15` - Clone repositories 1-5, 8, and 10-15
- `all` - Clone all repositories

### Manual Entry Mode
Type repository names manually:

```bash
./azure-cloner.sh manual
```

## 📋 All Commands

```bash
./azure-cloner.sh setup              # Setup Azure DevOps authentication
./azure-cloner.sh interactive        # Interactive repository selector
./azure-cloner.sh numbered           # Numbered selection interface
./azure-cloner.sh manual             # Manual repository name entry
./azure-cloner.sh list               # List all repositories
./azure-cloner.sh test-keys          # Test keyboard input
./azure-cloner.sh help               # Show help
```

## 🔧 Configuration

The tool automatically saves your Azure DevOps configuration in `.azure-config`:

```bash
ORG_URL="https://dev.azure.com/YourOrg"
PROJECT_NAME="YourProject"
```

## 📁 Project Structure

```
azure-devops-cloner/
├── azure-cloner.sh           # Main entry point
├── clone-interactive.sh      # Interactive selector
├── clone-numbered.sh         # Numbered selection
├── clone-manual.sh           # Manual entry
├── test_keys.sh             # Key testing utility
├── repositories.txt         # Auto-generated repo list
├── .azure-config           # Your Azure DevOps config
└── README.md               # This file
```

## 🎬 Demo

### Interactive Mode
```
🚀 Azure DevOps Repository Selector
====================================
Organization: Every-Flow | Project: Apps

📋 Select repositories to clone:
   ↑↓ Navigate | [s] Select/Deselect | [ENTER] Clone Selected | [q] Quit

→ ☐ Grundfos.Flow.V1.Backend.DeviceFirmwareUpdater
  ☑ Grundfos.Flow.V1.Backend.DeviceTCPServer
  ☐ Grundfos.Flow.V1.DevOps.InfrastructureOrchestration
  ☑ Grundfos.FlowV1.Backend.BillingService
   ↓ (more repositories below)

📊 Selected: 2 / 63 repositories
```

### Numbered Mode
```
🚀 Azure DevOps Repository Selector
====================================
Found 63 repositories:

  1) Grundfos.Flow.V1.Backend.DeviceFirmwareUpdater
  2) Grundfos.Flow.V1.Backend.DeviceTCPServer
  3) Grundfos.Flow.V1.DevOps.InfrastructureOrchestration
  ...

Your selection: 1-5 10 15-20
```

## 🛠️ Troubleshooting

### Authentication Issues
```bash
# Re-authenticate with Azure
az login
az devops login --organization https://dev.azure.com/YourOrg

# Verify connection
./azure-cloner.sh list
```

### Key Detection Issues
```bash
# Test if keys are detected properly
./azure-cloner.sh test-keys
```

### Permission Issues
```bash
# Make sure scripts are executable
chmod +x *.sh
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## ⭐ Star History

If this tool helped you, please consider giving it a star! ⭐

## 📞 Support

- 🐛 **Bug Reports**: [Open an issue](https://github.com/paakofiaidoo/azure-devops-cloner/issues)
- 💡 **Feature Requests**: [Start a discussion](https://github.com/paakofiaidoo/azure-devops-cloner/discussions)
- 📧 **Questions**: Check existing issues or create a new one

---

Made with ❤️ for developers who love efficient workflows