#!/bin/bash
set -e

# Don't install zsh here - let dotfiles handle it
# Just set it as default shell if it exists
echo "Checking for zsh..."
if command -v zsh &> /dev/null; then
  echo "Setting zsh as default shell..."
  sudo chsh -s $(which zsh) coder || true
  echo "Zsh setup complete!"
else
  echo "Zsh not found - dotfiles will install it"
fi

# echo "Installing Zsh and dependencies..."
# echo "Installing Zsh..."
# sudo apt-get update -qq
# sudo apt-get install -y -qq zsh
# sudo apt-get install -y -qq zsh git curl fonts-powerline unzip fontconfig

# Install MesloLGS Nerd Font (recommended for Powerlevel10k)
# echo "Installing MesloLGS Nerd Font..."
# FONT_DIR="/home/coder/.local/share/fonts"
# mkdir -p "$FONT_DIR"

# # Download and install MesloLGS NF Regular
# curl -fsSL -o /tmp/MesloLGS-NF-Regular.ttf \
#   "https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Regular.ttf"
# mv /tmp/MesloLGS-NF-Regular.ttf "$FONT_DIR/"

# # Download and install MesloLGS NF Bold
# curl -fsSL -o /tmp/MesloLGS-NF-Bold.ttf \
#   "https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold.ttf"
# mv /tmp/MesloLGS-NF-Bold.ttf "$FONT_DIR/"

# # Download and install MesloLGS NF Italic
# curl -fsSL -o /tmp/MesloLGS-NF-Italic.ttf \
#   "https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Italic.ttf"
# mv /tmp/MesloLGS-NF-Italic.ttf "$FONT_DIR/"

# # Download and install MesloLGS NF Bold Italic
# curl -fsSL -o /tmp/MesloLGS-NF-Bold-Italic.ttf \
#   "https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold%20Italic.ttf"
# mv /tmp/MesloLGS-NF-Bold-Italic.ttf "$FONT_DIR/"

# # Update font cache
# fc-cache -f -v "$FONT_DIR" || true

# # Install Oh My Zsh non-interactively
# if [ ! -d "/home/coder/.oh-my-zsh" ]; then
#   echo "Installing Oh My Zsh..."
#   RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
# fi

# # Install Powerlevel10k theme
# if [ ! -d "/home/coder/.oh-my-zsh/custom/themes/powerlevel10k" ]; then
#   echo "Installing Powerlevel10k theme..."
#   git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
#     /home/coder/.oh-my-zsh/custom/themes/powerlevel10k
# fi

# # Install zsh-autosuggestions plugin
# if [ ! -d "/home/coder/.oh-my-zsh/custom/plugins/zsh-autosuggestions" ]; then
#   echo "Installing zsh-autosuggestions plugin..."
#   git clone https://github.com/zsh-users/zsh-autosuggestions \
#     /home/coder/.oh-my-zsh/custom/plugins/zsh-autosuggestions
# fi

# # Wait for config mount to be available
# echo "Waiting for zsh config mount..."
# timeout=30
# elapsed=0
# while [ ! -f "/etc/zsh-config/.zshrc" ] && [ $elapsed -lt $timeout ]; do
#   sleep 1
#   elapsed=$((elapsed + 1))
# done

# if [ ! -f "/etc/zsh-config/.zshrc" ]; then
#   echo "WARNING: Config mount not found, using defaults"
# else
#   # Copy zsh configurations from mounted ConfigMap
#   echo "Copying zsh configurations..."
#   cp /etc/zsh-config/.zshrc /home/coder/.zshrc
#   cp /etc/zsh-config/.p10k.zsh /home/coder/.p10k.zsh
# fi

# Change default shell to zsh
# echo "Setting zsh as default shell..."
# sudo chsh -s $(which zsh) coder || true

# echo "Zsh setup complete!"
