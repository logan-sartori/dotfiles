# Path
PATH=/home/logan/.local/bin/scripts:$PATH
# Config reload
alias sz='source ~/.zshrc'
alias clean-packages='sudo pacman -Rns $(pacman -Qdtq)'
alias t='tmux'
alias ta='tmux a'
alias tat='tmux a -t'
alias tl='tmux ls'
alias tn='tmux new-session -t'
alias tk='tmux kill-session -t'
alias e='exit'

mktmp() {
  cd "$(mktemp -d /tmp/${1:-tmp}.XXXXXXXXXX)"
}

# File system
if command -v eza &> /dev/null; then
  alias ls='eza -lh --group-directories-first --icons=auto'
  alias lsa='ls -a'
  alias lt='eza --tree --level=2 --long --icons --git'
  alias lta='lt -a'
fi

alias ff="fzf --preview 'bat --style=numbers --color=always {}'"

if command -v zoxide &> /dev/null; then
  alias cd="zd"
  zd() {
    if [ $# -eq 0 ]; then
      builtin cd ~ && return
    elif [ -d "$1" ]; then
      builtin cd "$1"
    else
      z "$@" && printf "\U000F17A9 " && pwd || echo "Error: Directory not found"
    fi
  }
fi

# Directories
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# Tools
alias d='docker'
n() { if [ "$#" -eq 0 ]; then nvim .; else nvim "$@"; fi; }

# Git
alias s='git status'
alias g='git'
alias gcm='git commit -m'
alias gcam='git commit -a -m'
alias gcad='git commit -a --amend'

eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
