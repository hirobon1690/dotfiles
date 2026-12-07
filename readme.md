## dotfiles

### 設定ファイルの同期

各マシンで一度だけ、`~/dotfiles` にクローンしてリンクを作成します。

```bash
git clone https://github.com/hirobon1690/dotfiles.git ~/dotfiles
bash ~/dotfiles/link-dotfiles.sh
```

すでにクローン済みの場合は、下記の更新後にリンク作成だけ実行します。
対象は `.tmux.conf`、`.xremap.yml`、Terminator の設定です。Terminator は `${XDG_CONFIG_HOME:-$HOME/.config}/terminator/config` を使います。
既存ファイルは `~/.dotfiles-backup.*` に退避します。Ghostty は各マシンで管理します。

設定を更新するときは各マシンで次を実行します。起動中のアプリによっては設定の再読み込みや再起動が必要です。

```bash
git -C ~/dotfiles pull
```

essential
```bash
wget -qO- https://raw.githubusercontent.com/hirobon1690/dotfiles/refs/heads/main/install-essential.sh | bash
```

docker
```bash
wget -qO- https://raw.githubusercontent.com/hirobon1690/dotfiles/refs/heads/main/install-docker.sh | bash
```
