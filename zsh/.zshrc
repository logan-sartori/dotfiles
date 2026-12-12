# XDG base directories
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"

# Editor
export EDITOR="nvim"
export VISUAL="nvim"

# Pager
if command -v bat >/dev/null 2>&1; then
  export MANPAGER="bat -l man -p"
elif command -v batcat >/dev/null 2>&1; then
  export MANPAGER="batcat -l man -p"
fi

# GPG
export GPG_TTY=$(tty)

# PATH
export PATH="$HOME/.local/bin/scripts:$HOME/.local/bin/llama:$HOME/.local/bin:$HOME/.opencode/bin:$PATH"
export LD_LIBRARY_PATH="$LD_LIBRARY_PATH:$HOME/.local/bin/llama"

# ── Plugins ────────────────────────────────────────────────────────────────────
ZPLUGINDIR="$HOME/.config/zsh/plugins"

_zplugin_load() {
  local plugin_path="${ZPLUGINDIR}/${2}"
  if [[ ! -d "$plugin_path" ]]; then
    mkdir -p "$ZPLUGINDIR"
    echo "Installing ${2}..."
    git clone --depth=1 "https://github.com/${1}/${2}" "$plugin_path" \
      || { echo "ERROR: failed to install ${2}" >&2; return 1; }
  fi
  source "${plugin_path}/${2}.plugin.zsh"
}

zplugin-update() {
  local dir
  for dir in "${ZPLUGINDIR}"/*/; do
    echo "Updating ${dir:t}..."
    git -C "$dir" pull --ff-only
  done
}

_zplugin_load zsh-users zsh-autosuggestions
_zplugin_load zsh-users zsh-history-substring-search
_zplugin_load zdharma-continuum fast-syntax-highlighting

bindkey '^F' autosuggest-accept

# ── Aliases ────────────────────────────────────────────────────────────────────
if command -v eza &>/dev/null; then
  alias l='eza --icons --group-directories-first'
  alias ls='eza -l --icons --group-directories-first'
  alias la='eza -la --icons --group-directories-first'
  alias ll='eza -lah --icons --group-directories-first'
  alias lt='eza --tree --icons'
fi

alias rg='rg --color=auto'
alias diff='diff --color=auto'
alias df='df -h'
alias cat='bat'
alias lg='lazygit'

alias glog='PAGER="less -F -X" git log'
alias gadog='PAGER="less -F -X" git log --all --decorate --oneline --graph'

alias t='tmux'
alias ta='tmux a'
alias tat='tmux a -t'
alias tls='tmux ls'
alias tn='tmux new-session -s'
alias tk='tmux kill-session'

alias cd='z'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

alias sz='source ~/.zshrc'
alias e='exit'
alias rmr='rm -rf'
alias clean-packages='sudo pacman -Rns $(pacman -Qdtq)'
alias usbm='sudo mount /dev/sdb1 /mnt/usb'
alias usbu='sudo umount /dev/sdb1'

alias yt-grab='yt-dlp -f "ba[ext=m4a]" -o "%(title)s.%(ext)s"'

bindkey '^A' beginning-of-line
bindkey '^E' end-of-line

mktmp() {
  cd "$(mktemp -d /tmp/${1:-tmp}.XXXXXXXXXX)"
}

chpwd() l

alias "conf-nvim"="nvim ~/.config/nvim/init.lua"
alias "conf-zsh"="nvim .zshrc"
alias "conf-niri"="nvim ~/.config/niri/config.kdl"
alias "conf-ghostty"="nvim ~/.config/ghostty/config.ghostty"

# ── fzf ────────────────────────────────────────────────────────────────────────
eval "$(fzf --zsh)"

export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'

export FZF_DEFAULT_OPTS='
  --height=60%
  --layout=reverse
  --border=rounded
  --prompt="  "
  --pointer="  "
  --info=inline
  --preview-window=right:65%:wrap:border-left
'

export FZF_CTRL_T_OPTS="
  --walker-skip .git,node_modules,target
  --preview 'bat --color=always --style=plain,numbers --line-range=:500 {}'
  --bind 'ctrl-/:change-preview-window(down|hidden|)'
"

export FZF_ALT_C_OPTS="--preview 'eza --tree --icons --color=always {} | head -50'"
export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window=down:3:wrap"

# ** completion uses --walker flags instead of _fzf_compgen functions
export FZF_COMPLETION_OPTS='--border --info=inline'
export FZF_COMPLETION_PATH_OPTS='--walker file,dir,follow,hidden'
export FZF_COMPLETION_DIR_OPTS='--walker dir,follow'

# git helpers
fgit() {
  git log --oneline --color=always |
    fzf --ansi --preview 'git show --color=always {1}' \
        --bind 'enter:execute(git show --color=always {1} | less -R)'
}

fbr() {
  local branch
  branch=$(git branch --all --color=always | grep -v HEAD |
    fzf --ansi --preview 'git log --oneline --color=always {1}' |
    sed 's/.* //' | sed 's#remotes/[^/]*/##')
  [[ -n "$branch" ]] && git checkout "$branch"
}

# ── Prompt ─────────────────────────────────────────────────────────────────────
eval "$(starship init zsh)"

# ── History ────────────────────────────────────────────────────────────────────
mkdir -p "$XDG_STATE_HOME/zsh"
HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=100000
SAVEHIST=100000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE \
       HIST_EXPIRE_DUPS_FIRST HIST_FIND_NO_DUPS

# ── Behavior ───────────────────────────────────────────────────────────────────
setopt AUTOCD NOBEEP NUMERIC_GLOB_SORT

eval "$(zoxide init zsh)"

autoload -Uz compinit
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
