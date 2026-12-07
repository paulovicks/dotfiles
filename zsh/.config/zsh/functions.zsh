## Cross-platform helper functions

## Create a directory and immediately enter it
mkcd() {
  [[ -z "$1" ]] && { echo "Usage: mkcd <directory>" >&2; return 1; }
  mkdir -p "$1" && cd "$1" || return 1
}

## Extract common archive formats without memorizing tar/unzip flags
extract() {
  if [[ ! -f "$1" ]]; then
    echo "extract: '$1' is not a valid file" >&2
    return 1
  fi

  case "$1" in
    *.tar.bz2|*.tbz2) tar xjf "$1" ;;
    *.tar.gz|*.tgz)   tar xzf "$1" ;;
    *.tar.xz|*.txz)   tar xJf "$1" ;;
    *.tar.zst)        tar --zstd -xf "$1" ;;
    *.tar)            tar xf "$1" ;;
    *.bz2)            bunzip2 "$1" ;;
    *.gz)             gunzip "$1" ;;
    *.zip)            unzip "$1" ;;
    *.7z)             7z x "$1" ;;
    *)                echo "extract: unsupported archive format '$1'" >&2; return 1 ;;
  esac
}

## Activate the nearest Python .venv walking up from $PWD
venv() {
  local dir="$PWD"
  while [[ "$dir" != "/" ]]; do
    if [[ -f "$dir/.venv/bin/activate" ]]; then
      source "$dir/.venv/bin/activate"
      echo "Activated: $dir/.venv"
      return 0
    fi
    dir="${dir:h}"
  done
  echo "No .venv found in current or parent directories" >&2
  return 1
}

## Create a timestamped backup copy of a file before editing
bak() {
  [[ ! -e "$1" ]] && { echo "Usage: bak <file>" >&2; return 1; }
  cp -a "$1" "${1}.bak.$(date +%Y%m%d-%H%M%S)"
}

## Show listening TCP/UDP ports cleanly across macOS and Linux
ports() {
  case "$(uname -s)" in
    Darwin)
      sudo lsof -iTCP -sTCP:LISTEN -n -P
      ;;
    Linux)
      if command -v ss >/dev/null 2>&1; then
        ss -tulnp
      else
        netstat -tulnp
      fi
      ;;
  esac
}

## Run dotfiles health check from anywhere
doctor() {
  local dotfiles_dir="${DOTFILES_DIR:-$HOME/dotfiles}"
  local verify_script="${dotfiles_dir}/scripts/verify.sh"
  if [[ ! -x "${verify_script}" ]]; then
    echo "Verification script not executable or missing at ${verify_script}" >&2
    return 1
  fi
  "$verify_script"
}

## Re-stow dotfiles cleanly from anywhere
restow() {
  local dotfiles_dir="${DOTFILES_DIR:-$HOME/dotfiles}"
  if [[ ! -d "${dotfiles_dir}" ]]; then
    echo "Dotfiles directory not found at ${dotfiles_dir}" >&2
    return 1
  fi
  (
    cd "${dotfiles_dir}" || return 1
    stow -R "$@"
  )
}