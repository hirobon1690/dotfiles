#!/usr/bin/env bash
set -euo pipefail

dotfiles_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
backup_dir=

link_config() {
    local source="$dotfiles_dir/$1" target="$2" backup

    if [[ ! -f "$source" ]]; then
        printf 'Missing source: %s\n' "$source" >&2
        return 1
    fi
    if [[ -L "$target" && "$target" -ef "$source" ]]; then
        return
    fi
    if [[ -e "$target" && ! -f "$target" && ! -L "$target" ]]; then
        printf 'Expected a file or symlink: %s\n' "$target" >&2
        return 1
    fi

    mkdir -p -- "$(dirname -- "$target")"
    backup=
    if [[ -e "$target" || -L "$target" ]]; then
        if [[ -z "$backup_dir" ]]; then
            backup_dir="$(mktemp -d "$HOME/.dotfiles-backup.XXXXXXXX")"
            printf 'Backups: %s\n' "$backup_dir"
        fi
        backup="$backup_dir/$1"
        mkdir -p -- "$(dirname -- "$backup")"
        mv -- "$target" "$backup"
    fi
    if ! ln -s -- "$source" "$target"; then
        if [[ -n "$backup" && ! -e "$target" && ! -L "$target" ]]; then
            mv -- "$backup" "$target"
        fi
        return 1
    fi
    printf 'Linked %s -> %s\n' "$target" "$source"
}

link_config .tmux.conf "$HOME/.tmux.conf"
link_config .xremap.yml "$HOME/.xremap.yml"
link_config terminator/config "$config_dir/terminator/config"
link_config tmux-file-dialog "$HOME/.local/bin/tmux-file-dialog"
link_config tmux-calendar "$HOME/.local/bin/tmux-calendar"
link_config tmux-netinfo "$HOME/.local/bin/tmux-netinfo"
link_config tmux-newtab "$HOME/.local/bin/tmux-newtab"
for f in yazi.toml keymap.toml init.lua theme.toml kanagawa-dragon.tmTheme plugins/dialog.yazi/main.lua; do
    link_config "yazi-dialog/$f" "$config_dir/yazi-dialog/$f"
done
