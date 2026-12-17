# Lets tmux-file-dialog ("Open Folder") move this shell without typing a visible
# "cd ..." line: it stores the folder in the pane option @cd and sends a key
# sequence no real key produces. It also hands the prompt color to the tmux bar.
# Sourced from ~/.zshrc, after the theme is loaded.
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

  # Color of the host name in the tmux bar: the one this machine's prompt uses
  # (agnoster: folder background, powerlevel10k: folder background or host name).
  () {
    local c=${AGNOSTER_DIR_BG:-${POWERLEVEL9K_DIR_BACKGROUND:-$POWERLEVEL9K_CONTEXT_FOREGROUND}}
    [[ $ZSH_THEME == powerlevel10k* ]] && c=${POWERLEVEL9K_DIR_BACKGROUND:-$POWERLEVEL9K_CONTEXT_FOREGROUND}
    [[ $c == <-> ]] && c=colour$c
    [[ $c =~ '^(#[0-9a-fA-F]{6}|[a-z]+[0-9]*)$' ]] || c=
    # In the background: otherwise the pane label can get stuck on "tmux".
    tmux set-option -p -t "$TMUX_PANE" @cd_ready 1 \; set-option -g @host_color "$c" &!
  }
fi
