## Cross-platform aliases with graceful fallbacks

## Navigation
alias ..='cd ..'
alias ...='cd ../..'

## File Listing & Safety
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --group-directories-first --icons=auto'
  alias ll='eza -lh --group-directories-first --icons=auto --git'
  alias la='eza -lah --group-directories-first --icons=auto --git'
  alias lt='eza --tree --level=2 --icons=auto'
else
  case "$(uname -s)" in
    Darwin) alias ls='ls -G' ;;
    Linux)  alias ls='ls --color=auto' ;;
  esac
  alias ll='ls -lh'
  alias la='ls -lah'
fi

alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -i'
alias mkdir='mkdir -pv'

## Search & Viewing
alias grep='grep --color=auto'
command -v bat >/dev/null 2>&1 && alias cat='bat --paging=never'
# Debian/Ubuntu packages bat as batcat
command -v batcat >/dev/null 2>&1 && alias bat='batcat' && alias cat='batcat --paging=never'

## Git Shortcuts
alias g='git'
alias gs='git status -sb'
alias ga='git add'
alias gc='git commit'
alias gco='git checkout'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate -n 20'
alias gp='git pull --rebase --autostash'

## Containers (Podman / Docker)
## Both application SHOULD NOT be running on the same host
## except for specific use-cases. If both are needed
## update the Podman variables 'dps=podman...' to 'pps=podman...'
if command -v podman >/dev/null 2>&1; then
  alias dps='podman ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
  alias dpa='podman ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Image}}"'
elif command -v docker >/dev/null 2>&1; then
  alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
  alias dpa='docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Image}}"'
fi

## Python / uv
if command -v uv >/dev/null 2>&1; then
  alias uvr='uv run'
  alias uvs='uv sync'
  alias uva='uv add'
fi

## OS-Specific Utilities
case "$(uname -s)" in
  Darwin)
    alias flushdns='sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder'
    alias showfiles='defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder'
    alias hidefiles='defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder'
    alias brewup='brew update && brew upgrade && brew cleanup'
    ;;
  Linux)
    alias open='xdg-open'
    if command -v systemctl >/dev/null 2>&1; then
      alias sc='sudo systemctl'
      alias scu='systemctl --user'
      alias jc='sudo journalctl -xeu'
    fi
    ;;
esac

## Dotfiles & Shell Management
alias reload='exec zsh'
alias path='printf "%s\n" $path'
