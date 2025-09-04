# ~/.bashrc — Azure WebSSH friendly

# Only for interactive shells
[[ $- != *i* ]] && return

# ----- Colors & prompt -----
if command -v tput >/dev/null 2>&1 && [ "$(tput colors 2>/dev/null)" -ge 8 ]; then
  bold=$(tput bold); reset=$(tput sgr0)
  red=$(tput setaf 1); green=$(tput setaf 2); yellow=$(tput setaf 3)
  blue=$(tput setaf 4); magenta=$(tput setaf 5); cyan=$(tput setaf 6)
else
  bold=""; reset=""; red=""; green=""; yellow=""; blue=""; magenta=""; cyan=""
fi

PROMPT_DIRTRIM=3   # shorten long paths like /a/b/.../z

parse_git_branch() {
  command -v git >/dev/null 2>&1 || return
  local b
  b=$(git rev-parse --abbrev-ref HEAD 2>/dev/null) || return
  printf " (%s)" "$b"
}

__prompt() {
  local exitc=$?
  local status
  if [ $exitc -eq 0 ]; then status="${green}✓${reset}"; else status="${red}✗$exitc${reset}"; fi
  PS1="${status} ${cyan}\t${reset} ${bold}${blue}\u${reset}@${magenta}\h${reset}:${yellow}\w${reset}${green}\$(parse_git_branch)${reset}\n$ "
}
PROMPT_COMMAND="history -a; __prompt"

# ----- Colors for common commands -----
if ls --color=auto . >/dev/null 2>&1; then alias ls='ls --color=auto'; fi
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias grep='grep --color=auto'; alias egrep='egrep --color=auto'; alias fgrep='fgrep --color=auto'

# ----- Handy aliases -----
alias ..='cd ..'; alias ...='cd ../..'; alias ....='cd ../../..'
alias df='df -h'
alias du='du -h -d 1 2>/dev/null || du -h'
alias free='free -h'
alias c='clear'; alias h='history'
command -v kubectl >/dev/null 2>&1 && alias k='kubectl'
command -v az >/dev/null 2>&1 && alias azl='az login --use-device-code'

# ----- Useful functions -----
mkcd(){ mkdir -p -- "$1" && cd -- "$1"; }
extract(){  # extract file.xxx
  local f="$1"; [ -f "$f" ] || { echo "extract: file not found"; return 1; }
  case "$f" in
    *.tar.bz2) tar xjf "$f" ;;
    *.tar.gz)  tar xzf "$f" ;;
    *.tar.xz)  tar xJf "$f" ;;
    *.tbz2)    tar xjf "$f" ;;
    *.tgz)     tar xzf "$f" ;;
    *.tar)     tar xf "$f" ;;
    *.bz2)     bunzip2 "$f" ;;
    *.gz)      gunzip "$f" ;;
    *.zip)     unzip "$f" ;;
    *.7z)      7z x "$f" ;;
    *) echo "extract: unknown file type: $f" ;;
  esac
}

# ----- History tweaks -----
export HISTSIZE=10000
export HISTFILESIZE=200000
export HISTCONTROL=ignoredups:erasedups
export HISTTIMEFORMAT='%F %T '
shopt -s histappend

# ----- Pager & completion -----
export LESS='-R'   # keep colors in less
[ -f /etc/bash_completion ] && . /etc/bash_completion
[ -f /usr/share/bash-completion/bash_completion ] && . /usr/share/bash-completion/bash_completion

# ----- Editor -----
export EDITOR=vim   # change to nano if you prefer: export EDITOR=nano
