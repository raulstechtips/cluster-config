#!/bin/bash
set -e

# Create workspace directory structure
mkdir -p /home/coder/workspace

# Set workspace as default directory for all shells
echo 'cd /home/coder/workspace' >> /home/coder/.bashrc
echo 'export WORKSPACE_DIR=/home/coder/workspace' >> /home/coder/.bashrc

