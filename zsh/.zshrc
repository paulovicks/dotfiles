## Cross-platform ZSH configuration for macOS and Linux

## History & Core Shell Behavior
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
mkdir -p "${HISTFILE}"
HISTSIZE=100000
SAVEHIST=100000

setopt EXTENDED_HISTORY         # Record timestamps and duration
setopt HIST_EXPIRE_DUPS_FIRST   # Expire duplicate entries frist when trimming
setopt HIST_IGNORE_DUPS         # Skip consecutive duplicate commands
setopt HIST_IGNORE_SPACE        # Omit commands starting with a space
setopt HIST_VERIFY              # Show expanded history before executing
setopt SHARE_HISTORY            # Share history across concurrent sessions
setopt AUTO_CD                  # Type a directory path directory to cd into it
setopt INTERACTIVE_COMMENTS     # Allow # comments in interactive prompts

## Homebrew Initialization (macOS & Linux)
## Check common locations so Apple Silicon, Intel macOS and Linuxbrew all work
for brew_bin in \
  "/opt/homebrew/bin/brew" \
  "/usr/local/bin/brew" \
  "$HOME/.linuxbrew/bin/brew"
do
  if [[ -x "${brew_bin}" ]]; then
    eval "$("${brew_bin}" shellenv)"
    break
  fi
done
unset brew_bin

## Completion System
autoload -Uz compinit
## Reuse dump file if less than 24 hours old; otherwise rebuild cleanly
zcompdump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/.zcompdump-${ZSH_VERSION}"
mkdir -p "${zcompdump:h}"
if [[ -n "${zcompdump}"(#qN.mh-24 )]; then
  compinit -C -d "${zcompdump}"
else
  compinit -d "${zcompdump}"
fi
zmodload -i zsh/complist
_comp_options+=(globdots)       # Include hidden dotfiles in completion

## OS-Specific Adjustments
case "$(uname -s)" in
  Darwin)
    export EDITOR="${EDITOR:-nano}"
    ;;
  Linux)
    export EDITOR="${EDITOR:-vi}"
    ;;
esac

## Modular Fragments
zsh_config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"
for module in "${zsh_config_dir}"/*.zsh(N); do
  source "${module}"
done
unset zsh_config_dir module

## Local Overrides (Untracked / Machine-Specific)
## Load optional local overrides in order of specificity
for local_file in "${HOME}/.zshrc.local" "${zsh_config_dir}/local.zsh"; do
  [[ -r "${local_file}" ]] && source "${local_file}"
done
unset local_file

## Starship Prompt
## Initialize last so PATH, completions, and environment variables are ready
if [[ -o interactive ]] && command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi
