#!/usr/bin/env bash
#
# Health check for Stow symlinks, Ghostty, Starship, and Zsh configuration.
#

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "${SCRIPT_DIR}/.." && pwd)}"

PASS_COUNT=0
WARN_COUNT=0
FAIL_COUNT=0

pass() {
  PASS_COUNT=$((PASS_COUNT + 1))
  printf "\033[1;32m[PASS]\033[0m %s\n" "$*"
}

warn() {
  WARN_COUNT=$((WARN_COUNT + 1))
  printf "\033[1;33m[WARN]\033[0m %s\n" "$*"
}

fail() {
  FAIL_COUNT=$((FAIL_COUNT + 1))
  printf "\033[1;31m[FAIL]\033[0m %s\n" "$*" >&2
}

has_cmd() {
  command -v "${1}" >/dev/null 2>&1
}

# Check that a target path is a symlink pointing inside DOTFILES_DIR
check_stow_link() {
  local target="${1}"
  local label="${2}"

  if [[ -L "${target}" ]]; then
    local resolved
    resolved="$(cd -P "$(dirname "${target}")" 2>/dev/null && readlink "${target}" 2>/dev/null)"
    # Resolve relative symlinks cleanly
    local abs_target
    if [[ "${resolved}" == /* ]]; then
      abs_target="${resolved}"
    else
      abs_target="$(cd "$(dirname "${target}")" && cd "$(dirname "${resolved}")" && pwd)/$(basename "${resolved}")"
    fi

    if [[ ! -e "${abs_target}" ]]; then
      fail "${label} is a broken symlink -> ${resolved}"
    elif [[ "${abs_target}" == "${DOTFILES_DIR}"/* ]]; then
      pass "${label} symlinked to dotfiles -> ${abs_target}"
    else
      warn "${label} is a symlink outside dotfiles -> ${abs_target}"
    fi
  elif [[ -e "${target}" ]]; then
    fail "${label} exists as a regular file/dir (blocking Stow) -> ${target}"
  else
    fail "${label} is missing -> ${target}"
  fi
}

echo "=== Dotfiles Health Check ==="
echo "Repository: ${DOTFILES_DIR}"
echo "Target HOME: ${HOME}"
echo ""

# 1. Core Tools
echo "--- Tools ---"
for tool in brew stow starship zsh; do
  if has_cmd "${tool}"; then
    pass "Command available: ${tool}"
  else
    fail "Missing command: ${tool}"
  fi
done

if has_cmd ghostty; then
  pass "Command available: ghostty"
elif [[ -d "/Applications/Ghostty.app" ]]; then
  pass "Ghostty.app found in /Applications"
else
  warn "Ghostty CLI/app not detected on this host"
fi

# 2. Stow Symlinks
echo ""
echo "--- Symlinks ---"
check_stow_link "${HOME}/.zshrc" ".zshrc"
check_stow_link "${HOME}/.config/zsh/aliases.zsh" "aliases.zsh"
check_stow_link "${HOME}/.config/zsh/functions.zsh" "functions.zsh"
check_stow_link "${HOME}/.config/starship.toml" "starship.toml"
check_stow_link "${HOME}/.config/ghostty/config" "ghostty/config"

# Run Stow dry-run if stow is available
if has_cmd stow; then
  pkgs=()
  for p in ghostty starship zsh; do
    [[ -d "$DOTFILES_DIR/${p}" ]] && pkgs+=("${p}")
  done
  if [[ ${#pkgs[@]} -gt 0 ]]; then
    if stow --dir="${DOTFILES_DIR}" --target="${HOME}" --no "${pkgs[@]}" >/dev/null 2>&1; then
      pass "Stow dry-run reported zero conflicts (${pkgs[*]})"
    else
      fail "Stow dry-run reported conflicts (${pkgs[*]})"
    fi
  fi
fi

# 3. Starship & Ghostty Config Checks
echo ""
echo "--- Configuration ---"
if [[ -f "${HOME}/.config/starship.toml" ]]; then
  if grep -qE '^\s*\[python\]' "${HOME}/.config/starship.toml"; then
    pass "Starship config includes [python] module"
  else
    warn "Starship config missing [python] section"
  fi
  if grep -qE '^\s*\[cmd_duration\]' "${HOME}/.config/starship.toml"; then
    pass "Starship config includes [cmd_duration] module"
  else
    warn "Starship config missing [cmd_duration] section"
  fi
fi

if [[ -f "${HOME}/.config/ghostty/config" ]]; then
  if grep -qE '^\s*theme\s*=\s*Tokyo Night\b' "${HOME}/.config/ghostty/config"; then
    pass "Ghostty config uses Tokyo Night theme"
  else
    warn "Ghostty config does not set 'theme = Tokyo Night'"
  fi
fi

if [[ "$(uname -s)" == "Darwin" && -f "${HOME}/Library/Application Support/com.mitchellh.ghostty/config" ]]; then
  warn "macOS Application Support Ghostty config exists and may shadow ~/.config/ghostty/config"
fi

# 4. Zsh Initialization & Local Override Hooks
echo ""
echo "--- Shell & Local Overrides ---"
if has_cmd zsh; then
  if zsh -i -c '[[ -o interactive ]] && typeset -f mkcd >/dev/null && command -v starship >/dev/null' 2>/dev/null; then
    pass "Interactive Zsh loads custom functions (mkcd) and sees starship"
  else
    fail "Interactive Zsh failed to load functions or starship"
  fi
fi

for local_hook in "${HOME}/.zshrc.local" "${HOME}/.config/zsh/local.zsh" "${HOME}/.config/ghostty/local.config"; do
  if [[ -e "$local_hook" ]]; then
    pass "Local override present: ${local_hook}"
  else
    warn "Optional local override not yet created: ${local_hook}"
  fi
done

# 5. Summary
echo ""
echo "=== Summary: ${PASS_COUNT} passed, ${WARN_COUNT} warnings, ${FAIL_COUNT} failed ==="

if [[ "${FAIL_COUNT}" -gt 0 ]]; then
  exit 1
fi
exit 0
