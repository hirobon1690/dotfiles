## tmux

Mouse-friendly tmux: tabs, menus, pane close buttons and a file dialog.

requirements
- tmux 3.7+ and Nerd Font 3.5+ (both installed by `install-essential.sh`)
- [yazi](https://github.com/sxyazi/yazi) and [msedit](https://github.com/microsoft/edit) for the File menu
- optional, for the toolbar buttons: `btop`, `claude`, `codex`

install
```bash
git clone https://github.com/hirobon1690/dotfiles.git ~/dotfiles
bash ~/dotfiles/link-dotfiles.sh
echo 'source ~/dotfiles/tmux/tmux-cd.zsh' >> ~/.zshrc
```

reload
```bash
tmux source-file ~/.tmux.conf
```

The Claude and Codex buttons start without permission prompts (`--dangerously-skip-permissions`, `--yolo`).
