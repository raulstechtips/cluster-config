#!/bin/bash
set -e

# Install the latest code-server
curl -fsSL https://code-server.dev/install.sh | sh -s -- --method=standalone --prefix=/tmp/code-server

# Install Claude Code
curl -fsSL https://claude.ai/install.sh | bash

# Set terminal environment variables for code-server's terminal sessions
export TERM="xterm-256color"
export COLORTERM="truecolor"

# Create code-server settings directory
mkdir -p /home/coder/.local/share/code-server/User

# Configure code-server terminal to use MesloLGS Nerd Font
cat > /home/coder/.local/share/code-server/User/settings.json << 'EOF'
{
  "terminal.integrated.fontFamily": "'MesloLGS NF', 'MesloLGS NF', monospace",
  "terminal.integrated.fontSize": 14,
  "terminal.integrated.fontWeight": "normal",
  "terminal.integrated.fontWeightBold": "bold",
  "terminal.integrated.cursorStyle": "block",
  "terminal.integrated.cursorBlinking": true,
  "terminal.integrated.letterSpacing": 0
}
EOF

# Start code-server in the workspace directory
# The terminal environment will be inherited by spawned shell sessions
/tmp/code-server/bin/code-server --auth none --port 13337 /home/coder/workspace >/tmp/code-server.log 2>&1 &

