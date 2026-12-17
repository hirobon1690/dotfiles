# Lets tmux-file-dialog ("Open Folder") move this shell without typing a visible
# "cd ..." line: it stores the folder in the pane option @cd and sends a key
# sequence no real key produces. Sourced from ~/.zshrc.
if [[ -n $TMUX && -n $TMUX_PANE && -o interactive ]]; then
  _tmux_cd() {
    local dir f
    dir=$(tmux show-options -pqv -t "$TMUX_PANE" @cd) && tmux set-option -pu -t "$TMUX_PANE" @cd
    [[ -n $dir ]] && builtin cd -- "$dir" || return 0
    for f in $precmd_functions; do (( $+functions[$f] )) && $f; done
    zle reset-prompt
  }
  zle -N _tmux_cd
  bindkey '\e[5099~' _tmux_cd
  bindkey -M viins '\e[5099~' _tmux_cd 2>/dev/null
  bindkey -M vicmd '\e[5099~' _tmux_cd 2>/dev/null
  # In the background: otherwise the pane label can get stuck on "tmux".
  tmux set-option -p -t "$TMUX_PANE" @cd_ready 1 &!
fi
