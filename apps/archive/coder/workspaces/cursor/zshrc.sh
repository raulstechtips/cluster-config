# Fix terminal environment for code-server and other web terminals
# This must be at the very top, before instant prompt
# Force TERM to xterm-256color for proper color support in web terminals
if [[ -t 1 ]]; then
  # Always set TERM to xterm-256color for web terminals (code-server, etc.)
  # This ensures proper rendering of Powerlevel10k and other terminal features
  export TERM="xterm-256color"
  
  # Ensure COLORTERM is set for better color support
  export COLORTERM="truecolor"
  
  # Ensure we have proper locale for Unicode characters
  [[ -z "$LANG" ]] && export LANG="en_US.UTF-8"
  [[ -z "$LC_ALL" ]] && export LC_ALL="en_US.UTF-8"
fi

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Path to your oh-my-zsh installation.
export ZSH="/home/coder/.oh-my-zsh"

# Set name of the theme to load
ZSH_THEME="powerlevel10k/powerlevel10k"

# Which plugins would you like to load?
plugins=(
    git
    zsh-autosuggestions
)

source $ZSH/oh-my-zsh.sh

# User configuration

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

