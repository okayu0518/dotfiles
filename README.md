# Dotfiles - Keep It Simple

シンプルで効率的な開発環境設定

## インストール

対応OS: Ubuntu / Debian / Linux Mint、Fedora、Arch Linux
(`fastfetch` が標準リポジトリにないバージョンは非対応。例: Ubuntu 24.04)

```bash
# git がなければ先に入れる (例: sudo apt install -y git)
git clone https://github.com/okayu0518/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

- ツール: git, gh, curl, stow, jq, tmux, xsel, vim, neovim, ripgrep, fd, unzip, tree, fzf, btop, fastfetch, uv
- 既存の `.bashrc` / `.gitconfig` / `.vimrc` / `.tmux.conf` は `*.bak` に退避する
- 設定は stow でリンクする。Claude / Codex の設定 (`agents/`) は、ファイルがないときだけコピーする
- `~/.claude` と `~/.codex` は実ディレクトリにし、認証情報や履歴をリポジトリに置かない

ログイン (`gh auth login` など)、SSH 鍵、Claude / Codex / Emacs / Node.js 本体は手動で用意する。

### `~/.claude` がリンクになっている端末の移行

Claude Code をすべて終了してから、通常のターミナルで実行する。

```bash
set -- ~/dotfiles/claude/.claude
[ "$(readlink -f ~/.claude)" = "$(readlink -f "$1")" ] &&
  rm ~/.claude && mkdir -m 700 ~/.claude &&
  find "$1" -mindepth 1 -maxdepth 1 \
    ! -name CLAUDE.md ! -name statusline-command.sh ! -name statusline.py \
    -exec mv -t ~/.claude {} + &&
  ~/dotfiles/install.sh
```

## GUI 環境向けの手動コマンド

`install.sh` では入れないものは、必要なときだけ手動で実行する。

### Arch

```bash
sudo pacman -S --noconfirm hyprland waybar rofi swaync kanshi ghostty fcitx5-im fcitx5-mozc thunar
```

### Debian / Ubuntu

```bash
sudo apt install -y hyprland waybar rofi swaync kanshi ghostty thunar fcitx5 fcitx5-mozc
```

### Fedora

```bash
sudo dnf install -y hyprland waybar rofi swaync kanshi ghostty thunar fcitx5 fcitx5-mozc
```

## Wi-Fi 優先度のメモ

`kut` に一度接続したあと、必要なら手動で優先度を下げる。

```bash
sudo nmcli connection modify "kut" connection.autoconnect-priority -1
nmcli -f NAME,AUTOCONNECT-PRIORITY connection show  # 確認
```

## 含まれる設定

- **Editor**: Neovim, Vim, Emacs (29+ 推奨)
- **Shell**: Bash, Tmux
- **Terminal**: Ghostty, Foot, WezTerm, Alacritty, Kitty
- **Desktop**: Hyprland, Waybar, wlogout, kanshi, rofi, swaync
- **Agent**: Claude Code, Codex
- **Git**: 基本設定

## キーバインド

### Neovim
- `<leader>ff`: ファイル検索
- `<leader>fg`: 文字列検索
- `<leader>fb`: バッファ一覧
- `Alt+j/k`: 行移動
- `Ctrl+hjkl`: ウィンドウ移動

### システム
- `CapsLock`: Ctrl に変更
