# mono

A pure-neutral grayscale theme generated from a CIELAB L\* ladder, for
Alacritty, tmux and lazygit. Dark only. Every emitted colour has
`R == G == B`. ANSI slots alias on purpose.

## Generate

```sh
./gen.py            # write every file under out/
./gen.py tmux       # only some emitters
./gen.py --check    # slot table, contrast, alias report; writes nothing
./gen.py --preview  # truecolor preview plus real ANSI slot test
```

No dependencies: Python 3.11+ and the standard library. (`PyYAML` is used to
sanity-check the lazygit fragment only if it happens to be installed.)

## Install

```sh
./install.sh --dry-run   # show what would be copied
./install.sh             # copy into the config dirs
```

The script copies the generated files into the standard locations and prints
the snippet needed to enable each app. It does not edit application config
files.

## Apply manually

### Alacritty

```sh
mkdir -p ~/.config/alacritty/themes
cp out/alacritty/mono.toml ~/.config/alacritty/themes/mono.toml
```

```toml
# ~/.config/alacritty/alacritty.toml
[general]
import = ["themes/mono.toml"]
```

Imported files load first, so keep your own `[colors.*]` sections out of
`alacritty.toml` or they will override the theme.

### tmux

```sh
mkdir -p ~/.config/tmux
cp out/tmux/mono.conf ~/.config/tmux/
```

```tmux
# ~/.config/tmux/tmux.conf
source-file ~/.config/tmux/mono.conf
```

### lazygit

```sh
mkdir -p ~/.config/lazygit
cp out/lazygit/mono.yml ~/.config/lazygit/
```

```sh
export LG_CONFIG_FILE=~/.config/lazygit/config.yml,~/.config/lazygit/mono.yml
```

## The ladder

| tier | L\* | hex | use |
|---|---|---|---|
| void | 6 | `#131313` | background |
| ink | 16 | `#282828` | ANSI black, panels |
| faint | 30 | `#474747` | faint borders |
| dim | 42 | `#636363` | comments, ANSI bright black |
| low | 50 | `#777777` | ANSI blue, punctuation |
| low+ | 57 | `#898989` | ANSI cyan, types |
| mid | 64 | `#9b9b9b` | ANSI magenta, keywords |
| mid+ | 70 | `#ababab` | ANSI green, strings |
| high | 78 | `#c1c1c1` | ANSI red, errors |
| high+ | 84 | `#d1d1d1` | ANSI yellow, warnings |
| fg | 90 | `#e2e2e2` | body text |
| peak | 97 | `#f6f6f6` | emphasis |

Normal ANSI slots are 7 L\* apart. Bright variants are `+8`, dim variants
`−14`, both clamped. The 16 ANSI slots resolve to 15 distinct grays
(`normal.red` and `bright.green` coincide); that is the alias-by-design
trade-off for keeping the normal band readable and well separated.

Because gray has only one axis, emphasis is carried by **inversion** and
**weight** wherever the target supports it: selected lines, current windows,
messages and search matches are light-on-dark blocks; comments are dim;
keywords and focused borders are bold.

## Files

```
gen.py              CLI
palette.py          L* maths, ladder, ANSI mapping, tokens, checks
emitters/           one module per application
out/                generated configs
```

## Status

- Alacritty — TOML theme with normal/bright/dim ANSI plus indexed 16–255
- tmux — sourceable styles
- lazygit — `gui.theme` fragment

Generated files are written on every run; `out/` is the source of truth for
installing, not a cache to edit.
