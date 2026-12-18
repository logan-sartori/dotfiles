# ── Paths ──────────────────────────────────────────────────
ZPLUGINS=/usr/share/zsh/plugins
ZCACHE=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
mkdir -p $ZCACHE
export PATH=$PATH:$HOME/.local/bin

export EDITOR="nvim"
export VISUAL="nvim"

# ── Options & history ──────────────────────────────────────
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT EXTENDED_GLOB INTERACTIVE_COMMENTS NO_BEEP
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS
HISTFILE=~/.zsh_history HISTSIZE=50000 SAVEHIST=50000

# ── Completion ─────────────────────────────────────────────
autoload -Uz compinit
if [[ -n $ZCACHE/zcompdump(#qN.mh+24) ]]; then
  compinit -d $ZCACHE/zcompdump        # rebuild once a day
else
  compinit -C -d $ZCACHE/zcompdump     # otherwise use cache
fi
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path $ZCACHE/zcompcache

# ── Keys ───────────────────────────────────────────────────
bindkey -e

# Up/Down: prefix history search (type "git ", press Up)
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
bindkey "${terminfo[kcud1]}" down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search      # fallback, normal mode
bindkey '^[OA' up-line-or-beginning-search      # application mode (tmux etc.)
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# Ctrl+Left/Right: move by word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# Home / End / Delete
bindkey "${terminfo[khome]}" beginning-of-line
bindkey "${terminfo[kend]}"  end-of-line
bindkey "${terminfo[kdch1]}" delete-char


# ── Plugins ────────────────────────────────────────────────
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
source $ZPLUGINS/zsh-autosuggestions/zsh-autosuggestions.zsh
bindkey '^ ' autosuggest-accept

# ── Tools ──────────────────────────────────────────────────
source <(fzf --zsh) # Ctrl+R / Ctrl+T / Alt+C (fzf >= 0.48)
export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border'
eval "$(zoxide init zsh --cmd cd)"
eval "$(starship init zsh)"

# ── Aliases ────────────────────────────────────────────────
alias ..="cd .." ...="cd ../.."
alias lg="lazygit"

alias ssh="TERM=xterm-256color ssh"

if command -v bat &>/dev/null; then
    alias cat="bat --no-paging"
fi

alias t='tmux'
alias ta='tmux a'
alias tt='tmux a -t'
alias tl='tmux ls'
alias tn='tmux new-session -s'
alias tk='tmux kill-session'

mktmp() {
  cd "$(mktemp -d /tmp/${1:-tmp}.XXXXXXXXXX)"
}

if command -v eza &>/dev/null; then
  alias l='eza --icons --group-directories-first'
  alias ls='eza -l --icons --group-directories-first'
  alias la='eza -la --icons --group-directories-first'
  alias ll='eza -lah --icons --group-directories-first'
  alias lt='eza --tree --icons'
fi

chpwd() l

# ── Syntax highlighting: must be last ──────────────────────
source $ZPLUGINS/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
