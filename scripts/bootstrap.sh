#!/usr/bin/env bash
#
# Installs Homebrew, GNU Stow, and Starship (if missing), then stows packages.
#

set -e

## Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "${SCRIPT_DIR}/.." && pwd)}"
BREWFILE="${DOTFILES_DIR}/Brewfile"

# Top-level directories in DOTFILES_DIR to stow into $HOME
PACKAGES=(
  ghostty
  starship
  zsh
)

## Helper Functions
# Logging
info() { printf "\033[1;34m[INFO]\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[WARN]\033[0m %s\n" "$*"; }
err()  { printf "\033[1;31m[ERR ]\033[0m %s\n" "$*" >&2; }

need_cmd() {
  command -v "${1}" >/dev/null 2>&1
}

# OS Detection
detect_os() {
  case "$(uname -s)" in
    Darwin) echo "macos" ;;
    Linux)  echo "linux" ;;
    *)
      err "Unsupported operating system: $(uname -s)"
      exit 1
      ;;
  esac
}

# Homebrew Setup
ensure_homebrew() {
  local os="${1}"

  # Load brew into current script PATH if already installed
  for brew_candidate in \
    "/opt/homebrew/bin/brew" \
    "/usr/local/bin/brew" \
    "/home/linuxbrew/.linuxbrew/bin/brew" \
    "${HOME}/.linuxbrew/bin/brew"
  do
    if [[ -x "${brew_candidate}" ]]; then
      eval "$("${brew_candidate}" shellenv)"
      info "Homebrew available at ${brew_candidate}"
      return 0
    fi
  done

  info "Homebrew not found; installing..."
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  if [[ "${os}" == "macos" ]]; then
    if [[ -x "/opt/homebrew/bin/brew" ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x "/usr/local/bin/brew" ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  else
    # Linuxbrew install prerequisites on Debian/Ubuntu or RHEL/Fedora if needed
    if need_cmd apt-get && ! need_cmd gcc; then
      info "Installing Linux build essentials for Homebrew..."
      sudo apt-get update -qq && sudo apt-get install -y -qq build-essential procps curl file git
    elif need_cmd dnf && ! need_cmd gcc; then
      info "Installing Linux development tools for Homebrew..."
      sudo dnf groupinstall -y "Development Tools" && sudo dnf install -y procps-ng curl file git
    fi

    if [[ -x "/home/linuxbrew/.linuxbrew/bin/brew" ]]; then
      eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
    elif [[ -x "${HOME}/.linuxbrew/bin/brew" ]]; then
      eval "$("${HOME}/.linuxbrew/.linuxbrew/bin/brew" shellenv)"
    fi
  fi

  if ! need_cmd brew; then
    err "Homebrew installation succeeded, but 'brew' is still not in PATH."
    exit 1
  fi
}

## Brewfile Bundle Installation
install_brewfile() {
  if [[ ! -f "${BREWFILE}" ]]; then
    warn "Brewfile not found at ${BREWFILE}; skipping brew bundle."
    return 0
  fi

  info "Installing packages from ${BREWFILE}..."
  brew bundle --file="${BREWFILE}" --no-lock
}

# Stow Dotfiles Packages
stow_packages() {
  if [[ ! -d "${DOTFILES_DIR}" ]]; then
    err "Dotfiles directory does not exist: ${DOTFILES_DIR}"
    exit 1
  fi

  if ! need_cmd stow; then
    err "'stow' is not available in PATH after Brewfile installation."
    exit 1
  fi

  local valid_packages=()
  for pkg in "${PACKAGES[@]}"; do
    if [[ -d "${DOTFILES_DIR}/${pkg}" ]]; then
      valid_packages+=("${pkg}")
    else
      warn "Skipping missing package directory: ${DOTFILES_DIR}/${pkg}"
    fi
  done

  if [[ ${#valid_packages[@]} -eq 0 ]]; then
    warn "No valid packages found to stow."
    return 0
  fi

  info "Running Stow dry-run check..."
  if ! stow --dir="${DOTFILES_DIR}" --target="${HOME}" --no --verbose=1 "${valid_packages[@]}"; then
    err "Stow conflict detected. Resolve existing non-symlink target files before re-running."
    exit 1
  fi

  info "Stowing packages into $HOME..."
  stow --dir="${DOTFILES_DIR}" --target="${HOME}" --restow --verbose=1 "${valid_packages[@]}"
}

## Main
main() {
  local os
  os="$(detect_os)"
  info "Bootstrapping dotfiles on ${os} from ${DOTFILES_DIR}"

  ensure_homebrew "$os"
  install_brewfile
  stow_packages

  info "Bootstrap complete."
}

main "$@"
