## tmux

Mouse-friendly tmux: tabs, menus, pane close buttons and a file dialog.

<img width="1642" height="1102" alt="1-main" src="https://github.com/user-attachments/assets/dbd00b73-ee77-4461-9a6e-d620a317f799" />

requirements
- tmux 3.7+ and Nerd Font 3.5+ (both installed by `install-essential.sh`); set the font in your terminal
- [yazi](https://github.com/sxyazi/yazi) and [msedit](https://github.com/microsoft/edit) for the File menu
- optional, for the toolbar buttons: `btop`, `claude`, `codex`

install
```bash
git clone git@github.com:hirobon1690/dotfiles.git ~/dotfiles
bash ~/dotfiles/link-dotfiles.sh
echo 'source ~/dotfiles/tmux/tmux-cd.zsh' >> ~/.zshrc
```

reload
```bash
tmux source-file ~/.tmux.conf
```

The Claude and Codex buttons start without permission prompts (`--dangerously-skip-permissions`, `--yolo`).
