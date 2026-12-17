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
  # (agnoster: folder background, powerlevel10k: folder background or host name),
  # darkened to one common brightness so that gray text is readable on all of them.
  () {
    emulate -L zsh
    zmodload zsh/mathfunc
    local c=${AGNOSTER_DIR_BG:-${POWERLEVEL9K_DIR_BACKGROUND:-$POWERLEVEL9K_CONTEXT_FOREGROUND}}
    [[ $ZSH_THEME == powerlevel10k* ]] && c=${POWERLEVEL9K_DIR_BACKGROUND:-$POWERLEVEL9K_CONTEXT_FOREGROUND}
    # The first 16 colors depend on the terminal theme; these are Adwaita Dark's.
    local -a ansi=(241f31 c01c28 2ec27e f5c211 1e78e4 9841bb 0ab9dc c0bfbc 5e5c64 ed333b 57e389 f8e45c 51a1ff c061cb 4fd2fd f6f5f4)
    local -A names=(black 0 red 1 green 2 yellow 3 blue 4 magenta 5 cyan 6 white 7)
    local -a rgb; local n h; float f
    n=${names[$c]:-$c}
    if [[ $n == <0-15> ]]; then h=$ansi[n+1]
    elif [[ $n == <16-231> ]]; then
      (( n -= 16 )); for h in $(( n / 36 )) $(( n / 6 % 6 )) $(( n % 6 )); do rgb+=$(( h ? 55 + 40 * h : 0 )); done; h=
    elif [[ $n == <232-255> ]]; then rgb=($(( 8 + 10 * (n - 232) ))); rgb=($rgb $rgb $rgb); h=
    elif [[ $n =~ '^#[0-9a-fA-F]{6}$' ]]; then h=${n#\#}
    else h=; fi
    [[ -n $h ]] && rgb=($(( 16#${h[1,2]} )) $(( 16#${h[3,4]} )) $(( 16#${h[5,6]} )))
    c=
    if (( $#rgb == 3 )); then
      f=$(( 0.2126 * (rgb[1] / 255.0) ** 2.2 + 0.7152 * (rgb[2] / 255.0) ** 2.2 + 0.0722 * (rgb[3] / 255.0) ** 2.2 ))
      f=$(( f > 0.105 ? (0.105 / f) ** (1 / 2.2) : 1.0 ))
      printf -v c '#%02x%02x%02x' $(( int(rgb[1] * f) )) $(( int(rgb[2] * f) )) $(( int(rgb[3] * f) ))
    fi
    # In the background: otherwise the pane label can get stuck on "tmux".
    tmux set-option -p -t "$TMUX_PANE" @cd_ready 1 \; set-option -g @host_color "$c" &!
  }

  # "ssh host" typed by hand: show the host name and its OS logo on the tab.
  _tmux_ssh_start() {
    local -a w=(${(z)3}) opts; local host
    [[ $w[1] == ssh ]] || return 0
    shift w
    while (( $#w )); do
      case $w[1] in
        -[plijJFo]) opts+=($w[1] ${(Q)w[2]}); shift w ;;
        -[BbcDEeIkLmOQRSWw]) shift w ;;
        -p<->) opts+=($w[1]) ;;
        -*) ;;
        *) [[ -n $host ]] && return 0; host=${(Q)w[1]} ;; # a remote command follows: leave it
      esac
      (( $#w )) && shift w
    done
    [[ $host =~ '^[A-Za-z0-9_.@:-]+$' ]] || return 0
    _tmux_ssh_on=1
    ~/.local/bin/tmux-osicon ssh $TMUX_PANE $host $opts &> /dev/null &!
  }
  _tmux_ssh_end() {
    (( ${_tmux_ssh_on:-0} )) || return 0
    _tmux_ssh_on=0
    tmux set-option -pu -t "$TMUX_PANE" @ssh \; set-option -pu -t "$TMUX_PANE" @tab_icon
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook preexec _tmux_ssh_start
  add-zsh-hook precmd _tmux_ssh_end
fi
