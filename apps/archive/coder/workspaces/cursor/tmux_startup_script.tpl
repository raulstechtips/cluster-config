#!/bin/bash
set -e

# Set terminal environment variables for tmux's terminal sessions
export TERM="xterm-256color"
export COLORTERM="truecolor"

echo "Setting up tmux..."
cd /home/coder/workspace

# Check if tmux session exists
if tmux has-session -t main 2>/dev/null; then
  echo "tmux session 'main' already exists. Attaching to it..."
  tmux attach-session -t main
else
  echo "Starting tmux session 'main'..."
  tmux new-session -s main
fi