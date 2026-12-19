---
display_name: Cursor IDE Development Workspace
description: Kubernetes-based development workspace with Cursor IDE, Zsh, and Powerlevel10k
icon: ../../../site/static/icon/k8s.png
maintainer_github: raulstechtips
tags: [kubernetes, cursor, python, zsh, powerlevel10k]
---

# Cursor IDE Development Workspace on Kubernetes

A production-ready Coder workspace template that provisions Kubernetes Pods with:
- **Cursor IDE** integration via native desktop app
- **Zsh** shell with Oh My Zsh
- **Powerlevel10k** theme with beautiful, informative prompts
- **zsh-autosuggestions** plugin for enhanced productivity
- **Python** virtual environment support
- **Persistent storage** for your home directory

## Prerequisites

### Infrastructure

**Cluster**: This template requires an existing Kubernetes cluster

**Container Image**: Uses `harbor.dev.raulstechtips.dev/raulstechtips/coder-python:v1.0.0` with Python and development tools preinstalled.

**Local Requirements**:
- [Cursor desktop app](https://cursor.sh/) installed on your local machine
- [MesloLGS NF font](https://github.com/romkatv/powerlevel10k#fonts) installed locally for proper Powerlevel10k icon rendering

### Authentication

This template authenticates using a `~/.kube/config`, if present on the server, or via built-in authentication if the Coder provisioner is running on Kubernetes with an authorized ServiceAccount.

## Architecture

This template provisions:

- **Kubernetes Deployment** (ephemeral, recreated on workspace start)
- **Persistent Volume Claim** (persistent `/home/coder` directory)
- **Cursor Module** ([registry.coder.com/modules/cursor/coder](https://registry.coder.com/modules/cursor/coder))
- **Automated Setup Scripts**:
  - Workspace directory structure
  - Python virtual environment
  - Zsh + Oh My Zsh + Powerlevel10k + zsh-autosuggestions

## Features

### Shell Environment
- **Zsh** as the default shell
- **Oh My Zsh** framework for configuration management
- **Powerlevel10k** theme with:
  - Git status integration
  - Python virtualenv/conda environment display
  - Kubernetes context awareness
  - Command execution time tracking
  - Beautiful, informative two-line prompt
- **zsh-autosuggestions** for command autocompletion

### Development Environment
- Python 3 with `venv` support
- Workspace automatically created at `/home/coder/workspace`
- Python virtual environment at `/home/coder/.venv` (auto-activated)
- GitHub authentication via external auth provider

## Usage

### First Time Setup

1. **Create a workspace** from this template in Coder
2. **Install Cursor** desktop app on your local machine (if not already installed)
3. **Install MesloLGS NF font** on your local machine:
   - [MesloLGS NF Regular](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Regular.ttf)
   - [MesloLGS NF Bold](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold.ttf)
   - [MesloLGS NF Italic](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Italic.ttf)
   - [MesloLGS NF Bold Italic](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold%20Italic.ttf)
4. **Configure Cursor** terminal to use MesloLGS NF font
5. **Install Coder extension** in Cursor
6. **Connect to your workspace** via Coder extension

### Connecting to Workspace

Use the Cursor desktop app with the Coder extension:
1. Open Cursor
2. Press `Cmd/Ctrl + Shift + P`
3. Type "Coder: Open Workspace"
4. Select your workspace
5. Enjoy the beautiful Powerlevel10k prompt in the integrated terminal!

### Python Development

The workspace automatically creates a virtual environment at `/home/coder/.venv` that is activated on shell startup. Install project-specific packages:

```bash
pip install -r requirements.txt
```

### Customization

- **Powerlevel10k**: Run `p10k configure` in the terminal to reconfigure the theme
- **Zsh plugins**: Edit `~/.zshrc` to add more Oh My Zsh plugins
- **Python packages**: Install globally in venv or use project-specific environments

## File Structure

- `main.tf` - Terraform configuration for Kubernetes resources and Cursor module
- `startup_script.tpl` - Orchestrates all setup scripts on workspace start
- `setup_workspace.tpl` - Creates workspace directory structure
- `setup_python_env.tpl` - Configures Python virtual environment
- `setup_zsh.tpl` - Installs and configures Zsh, Oh My Zsh, Powerlevel10k, and plugins

## Resource Configuration

Workspace resources can be customized via Coder parameters:
- **CPU**: Default 500m (configurable)
- **Memory**: Default 1024Mi (configurable)
- **Home Disk Size**: Default 10Gi (1-10Gi range)

## Notes

- Extensions are managed by your **local Cursor installation**, not in the workspace
- Workspace shell is **Zsh by default** - no need to manually switch
- Python packages should be installed **per-project** for flexibility across workspaces
- Persistent data is stored in `/home/coder` - everything else is ephemeral
