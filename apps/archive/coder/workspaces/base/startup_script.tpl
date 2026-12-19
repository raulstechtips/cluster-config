#!/bin/bash
set -e

# Setup workspace directory
${setup_workspace}

# Setup uv for Python
${setup_uv}

# Install dotfiles (installs zsh, oh-my-zsh, powerlevel10k, plugins)
echo "Setting up dotfiles from oh-my-zsh-dev-env..."
DOTFILES_REPO="https://github.com/raulstechtips/oh-my-zsh-dev-env"
DOTFILES_DIR="/home/coder/dotfiles"

if [ ! -d "$DOTFILES_DIR" ]; then
  echo "Cloning dotfiles repository..."
  git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
else
  echo "Dotfiles directory exists, pulling latest changes..."
  cd "$DOTFILES_DIR"
  git pull origin main || git pull origin master || true
  cd ~
fi

echo "Running dotfiles install.sh..."
cd "$DOTFILES_DIR"
bash install.sh
cd ~

echo "Dotfiles setup complete!"

# Setup code-server (tmux will now use zsh)
${setup_code_server}
