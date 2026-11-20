"""Config emitters. Each module exposes emit() -> str."""

from . import alacritty, lazygit, tmux

EMITTERS = {
    "alacritty": alacritty.emit,
    "lazygit": lazygit.emit,
    "tmux": tmux.emit,
}

OUTPUTS = {
    "alacritty": "alacritty/mono.toml",
    "lazygit": "lazygit/mono.yml",
    "tmux": "tmux/mono.conf",
}
