# Order: env -> history -> options -> completion -> keybinds -> plugins
#   -> aliases -> functions -> tool init (zoxide needs compinit, fzf must
#   come after `bindkey -v`, and zsh-syntax-highlighting must be sourced last).
# Cargo env is sourced from ~/.zshenv.

# env

# Machine-local values that must not be committed (device addresses,
# tokens). Keep it untracked.
[[ -r "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/local.zsh" ]] &&
  source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/local.zsh"

export EDITOR="nvim"
export VISUAL="$EDITOR"
export PAGER="less"
export LESS="-R"

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship/starship.toml"
export ICONS="$HOME/.local/share/icons"
export WALLPAPERS="$HOME/.local/share/wallpapers"

export GOPATH="$HOME/.go"
export CMAKE_GENERATOR=Ninja
export CMAKE_EXPORT_COMPILE_COMMANDS=ON

export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"

export LS_COLORS="ow=01;37:di=01;37:ex=01;32:*.png=01;33:*.svg=01;33:*.jpeg=01;33:*.jpg=01;33"

# pfetch
export PF_INFO="ascii title os kernel shell wm uptime pkgs memory"
export PF_COL1=6   # title
export PF_COL2=9   # info data
export PF_COL3=4   # info names

# fzf: Ctrl-R history (Tab = multi-select, Ctrl-R again = toggle sort,
# ? = toggle full-command preview), Ctrl-T files, Alt-C cd
export FZF_DEFAULT_OPTS="--height=40% --layout=reverse --border"
export FZF_CTRL_R_OPTS="--preview 'echo {2..}' --preview-window=down:3:wrap:hidden --bind '?:toggle-preview'"

# PATH -- typeset -U keeps it free of duplicates across re-sources
typeset -U path PATH
path=(
  "$HOME/.local/bin"
  "$HOME/.opam/default/bin"
  "$HOME/.local/share/nvim/mason/bin"
  "$HOME/.altera_lite/25.1std/quartus/bin"
  $path
)

# history

HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000

setopt SHARE_HISTORY        # implies incremental append
setopt EXTENDED_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

# shell options

setopt EXTENDED_GLOB
setopt NO_CASE_GLOB
setopt NUMERIC_GLOB_SORT
setopt INTERACTIVE_COMMENTS
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT
DIRSTACKSIZE=20

unsetopt BEEP
unsetopt FLOW_CONTROL

# completion

zmodload zsh/complist
autoload -U compinit && compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"

setopt ALWAYS_TO_END
setopt COMPLETE_IN_WORD
setopt GLOB_COMPLETE
# show the match list on the first Tab instead of only inserting the common
# prefix (LIST_AMBIGUOUS is on by default and suppresses that list)
unsetopt LIST_AMBIGUOUS

zstyle ':completion:*' verbose yes
zstyle ':completion:*' extra-verbose yes
zstyle ':completion:*' group-name ''
zstyle ':completion:*' menu select
zstyle ':completion:*' list-separator '--'
zstyle ':completion:*:options' description yes
zstyle ':completion:*:options' auto-description '%d'
zstyle ':completion:*:descriptions' format '%F{cyan}%B-- %d --%b%f'
zstyle ':completion:*:messages'     format '%F{yellow}-- %d --%f'
zstyle ':completion:*:warnings'     format '%F{red}-- no match: %d --%f'
zstyle ':completion:*:corrections'  format '%F{yellow}-- %d (errors: %e) --%f'

zstyle ':completion:*' completer _complete _match _approximate
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*:approximate:*' max-errors 'reply=($((($#PREFIX+$#SUFFIX)/3>3?3:($#PREFIX+$#SUFFIX)/3))numeric)'

# ordering and colors
zstyle ':completion:*:*:-command-:*:*' group-order aliases builtins functions commands
zstyle ':completion:*' list-dirs-first true
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}

# per-command tweaks
zstyle ':completion:*:*:kill:*' force-list always
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;34=0=01'
zstyle ':completion:*:processes'       command 'ps -u $USER -o pid,user,comm -w'
zstyle ':completion:*:processes-names' command 'ps -u $USER -o comm='
zstyle ':completion:*:(ssh|scp|sftp):*' group-order users hosts
zstyle ':completion:*:(rm|cp|mv|kill|diff):*' ignore-line other
zstyle ':completion:*' special-dirs true
zstyle ':completion:*:cd:*' ignore-parents parent pwd

# cache the slow ones (pacman & co)
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/zcompcache"

# keybinds
# `zle -al`

bindkey -v
KEYTIMEOUT=1

typeset -g -A key
key[Home]="${terminfo[khome]}"
key[End]="${terminfo[kend]}"
key[Insert]="${terminfo[kich1]}"
key[Backspace]="${terminfo[kbs]}"
key[Delete]="${terminfo[kdch1]}"
key[Up]="${terminfo[kcuu1]}"
key[Down]="${terminfo[kcud1]}"
key[Left]="${terminfo[kcub1]}"
key[Right]="${terminfo[kcuf1]}"
key[PageUp]="${terminfo[kpp]}"
key[PageDown]="${terminfo[knp]}"
key[Shift-Tab]="${terminfo[kcbt]}"

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

[[ -n "${key[Home]}"      ]] && bindkey -- "${key[Home]}"       beginning-of-line
[[ -n "${key[End]}"       ]] && bindkey -- "${key[End]}"        end-of-line
[[ -n "${key[Insert]}"    ]] && bindkey -- "${key[Insert]}"     overwrite-mode
[[ -n "${key[Backspace]}" ]] && bindkey -- "${key[Backspace]}"  backward-delete-char
[[ -n "${key[Delete]}"    ]] && bindkey -- "${key[Delete]}"     delete-char
[[ -n "${key[Up]}"        ]] && bindkey -- "${key[Up]}"         up-line-or-beginning-search
[[ -n "${key[Down]}"      ]] && bindkey -- "${key[Down]}"       down-line-or-beginning-search
[[ -n "${key[Left]}"      ]] && bindkey -- "${key[Left]}"       backward-char
[[ -n "${key[Right]}"     ]] && bindkey -- "${key[Right]}"      forward-char
[[ -n "${key[PageUp]}"    ]] && bindkey -- "${key[PageUp]}"     beginning-of-buffer-or-history
[[ -n "${key[PageDown]}"  ]] && bindkey -- "${key[PageDown]}"   end-of-buffer-or-history
[[ -n "${key[Shift-Tab]}" ]] && bindkey -- "${key[Shift-Tab]}"  reverse-menu-complete

bindkey "^[[3~"    delete-char
bindkey "^[[3;5~"  delete-word
bindkey "^[[1;5C"  forward-word
bindkey "^[[1;5D"  backward-word
bindkey '^H'       backward-kill-word
bindkey '^Xh'      _complete_help
# ^R is bound by fzf in tool init

# inside the completion menu
bindkey -M menuselect '^[[Z' reverse-menu-complete
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char
bindkey -M menuselect '^[' send-break

# Make sure the terminal is in application mode when zle is active.
# Only then are the values from $terminfo valid.
if (( ${+terminfo[smkx]} && ${+terminfo[rmkx]} )); then
  autoload -Uz add-zle-hook-widget
  function zle_application_mode_start { echoti smkx }
  function zle_application_mode_stop { echoti rmkx }
  add-zle-hook-widget -Uz zle-line-init zle_application_mode_start
  add-zle-hook-widget -Uz zle-line-finish zle_application_mode_stop
fi

# plugins

[[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] &&
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#4a4a4a'

# aliases

alias ls='ls --color=auto -F'
alias la='ls -a'
alias tree='tree -F'
alias diff='diff --color=auto'
alias grep='grep --color=auto'
alias ip='ip -c=auto'

alias n='nvim'
alias nv='nvim'
alias nvi='nvim'
alias py='python3'
alias cls='clear'
alias tmp='cd /tmp'
alias zen='zen-browser'
alias ..='cd ..'
alias asciiquarium='asciiquarium -t -s'
alias wf-recorder="$HOME/.local/bin/rec.sh"
alias shift_srt='python3 ~/projects/shift_srt.py'
alias k="kubectl"
alias sk="sudo kubectl"
alias lg='lazygit'
# cd/cdi come from `zoxide init --cmd cd` below

# functions

mkcd() {
  mkdir -p "$1" && cd "$1"
}

mvcd() {
  mv "$1" "$2" && cd "$2"
}

opti() {
  echo 'pour opti, cpupower pour set la freq cpu et tlp power-saver/perf'
}

mountafs() {
  echo "Warning: you may need a new ticket: kinit -f LOGIN@CRI.EPITA.FR"
  cd || return
  mkdir -p afs
  echo sshfs -o reconnect xavier.login@ssh.cri.epita.fr:/afs/cri.epita.fr/user/y/ya/login/u/ afs
}

umountafs() {
  cd || return
  umount afs
}

airpods() {
  local mac=${AIRPODS_MAC:?set AIRPODS_MAC in ~/.config/zsh/local.zsh}
  case $1 in
    on)     echo "Connecting AirPods...";    bluetoothctl connect "$mac" ;;
    off)    echo "Disconnecting AirPods..."; bluetoothctl disconnect "$mac" ;;
    forget) echo "Forgetting AirPods...";    bluetoothctl remove "$mac" ;;
    *)      echo "Usage: airpods [on|off|forget]" ;;
  esac
}

# $1 = number of empty commits, rest = message
fakeCommit() {
  local commits="$1"
  shift
  for i in $(seq 1 "$commits"); do
    git commit --allow-empty -m "$* ($i)"
  done
}

# collapse runs of identical input lines into "line (xN)" once the run
# reaches $1 repetitions; shorter runs are printed as-is
pack() {
  local threshold=$1
  local prev=""
  local count=0

  _pack_flush() {
    if [[ $count -ge $threshold ]]; then
      echo "$prev (x$count)"
    else
      for ((i = 0; i < count; i++)); do
        echo "$prev"
      done
    fi
  }

  while IFS= read -r line; do
    if [[ "$line" == "$prev" ]]; then
      ((count++))
    else
      _pack_flush
      prev="$line"
      count=1
    fi
  done
  _pack_flush

  unfunction _pack_flush
}

# tool init

eval "$(starship init zsh)"
eval "$(zoxide init zsh --cmd cd)"
source <(fzf --zsh)

# syntax highlighting must be sourced last
[[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.plugin.zsh ]] &&
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.plugin.zsh
ZSH_HIGHLIGHT_STYLES[arg0]='fg=#b294bb'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#b294bb,underline'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=#b294bb,underline'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#b294bb'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#b5bd68'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#b5bd68'
