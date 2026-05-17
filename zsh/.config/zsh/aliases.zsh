if command -v eza &> /dev/null; then
  alias l='eza --group-directories-first --icons=auto'
  alias ls='eza -l --group-directories-first --icons=auto'
  alias la='ls -a'
  alias tree='eza --tree --icons'
fi
compdef eza=ls

alias rg='rg --color=auto'
alias diff='diff --color=auto'
alias df='df -h'
alias glog='PAGER="less -F -X" git log'
alias gadog='PAGER="less -F -X" git log --all --decorate --oneline --graph'
alias sz='source ~/.zshrc'
alias clean-packages='sudo pacman -Rns $(pacman -Qdtq)'
alias t='tmux'
alias ta='tmux a'
alias tat='tmux a -t'
alias tls='tmux ls'
alias tn='tmux new-session -s'
alias tk='tmux kill-session'
alias e='exit'
alias cat='bat'
alias lg='lazygit'
alias l='eza --icons --group-directories-first'
alias ls='eza -l --icons --group-directories-first'
alias la='eza -la --icons --group-directories-first'
alias ll='eza -lah --icons --group-directories-first'
alias lt='eza --tree --icons'
alias cd="z"
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias usbm='sudo mount /dev/sdb1 /mnt/usb'
alias usbu='sudo umount /dev/sdb1'
alias rmr="rm -rf"
mktmp() {
  cd "$(mktemp -d /tmp/${1:-tmp}.XXXXXXXXXX)"
}
