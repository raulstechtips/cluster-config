#!/bin/bash
set -e

# Create virtual environment if it doesn't exist
if [ ! -d "/home/coder/.venv" ]; then
  echo "Creating Python virtual environment..."
  python3 -m venv /home/coder/.venv
  /home/coder/.venv/bin/pip install --upgrade pip setuptools wheel
fi

# Configure virtual environment activation
echo 'source /home/coder/.venv/bin/activate' >> /home/coder/.bashrc
echo 'export VIRTUAL_ENV=/home/coder/.venv' >> /home/coder/.bashrc
echo 'export PATH="/home/coder/.venv/bin:$PATH"' >> /home/coder/.bashrc

# Activate for current session
source /home/coder/.venv/bin/activate

