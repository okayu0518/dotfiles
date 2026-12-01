#!/bin/bash
# Install CLI tools and link dotfiles. Safe to re-run.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STOW_PACKAGES=(
    bash shell git tmux vim emacs nvim claude
    hypr waybar wlogout kanshi rofi swaync
    ghostty foot wezterm alacritty kitty
)
COMMON_PACKAGES=(
    git curl stow jq tmux xsel neovim ripgrep
    unzip tree fzf btop fastfetch
)

# A folded link would put credentials and history inside this repository.
check_agent_dirs() {
    local dir
    for dir in "$HOME/.claude" "$HOME/.codex"; do
        if [ -L "$dir" ]; then
            echo "Error: $dir is a symlink. Replace it with a real directory first (see README.md)." >&2
            exit 1
        fi
    done
}

install_packages() {
    . /etc/os-release
    case "$ID" in
        ubuntu | debian | linuxmint)
            sudo apt-get update
            sudo apt-get install -y "${COMMON_PACKAGES[@]}" gh fd-find vim-gtk3
            ;;
        fedora)
            sudo dnf install -y "${COMMON_PACKAGES[@]}" gh fd-find vim-enhanced
            ;;
        arch)
            sudo pacman -Syu --needed --noconfirm "${COMMON_PACKAGES[@]}" github-cli fd vim
            ;;
        *)
            echo "Error: unsupported OS: $ID" >&2
            exit 1
            ;;
    esac
}

install_uv() {
    if ! command -v uv >/dev/null && [ ! -x "$HOME/.local/bin/uv" ]; then
        # PATH is already managed by env.sh.
        curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh
    fi
}

link_configs() {
    local file
    for file in .bashrc .gitconfig .vimrc .tmux.conf; do
        if [ -f "$HOME/$file" ] && [ ! -L "$HOME/$file" ]; then
            mv -v --backup=numbered "$HOME/$file" "$HOME/$file.bak"
        fi
    done

    # Real directories make stow link individual files inside them.
    mkdir -p "$HOME/.config" "$HOME/.claude" "$HOME/.codex"
    stow -v -R -d "$DOTFILES" -t "$HOME" "${STOW_PACKAGES[@]}"
}

# The agents rewrite these files, so copy them once instead of linking.
copy_if_missing() {
    [ -e "$2" ] || cp -v "$1" "$2"
}

check_agent_dirs
install_packages
install_uv
link_configs
copy_if_missing "$DOTFILES/agents/claude.json" "$HOME/.claude/settings.json"
copy_if_missing "$DOTFILES/agents/codex.toml" "$HOME/.codex/config.toml"
echo "Setup completed! Please restart your terminal session."
