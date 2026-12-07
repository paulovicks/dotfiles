# dotfiles

Cross-platform configuration files for **macOS** and **Linux**, managed with **GNU Stow** and styled around the **Tokyo Night** palette across **Ghostty** and **Starship**.

## Features

- **Bootstrapper (`scripts/bootstrap.sh`):** Detects macOS or Linux, ensures Homebrew is installed and loaded into `PATH`, installs dependencies from `Brewfile`, runs a pre-flight Stow conflict check, and symlinks all packages into `$HOME`.
- **Unified Visual Theme (Tokyo Night):** Built-in Tokyo Night theme in Ghostty paired with an extended Tokyo Night Starship prompt featuring Python environment detection (`uv`, `.venv`, `pyproject.toml`), Git status indicators, and command duration tracking.
- **Modular Zsh Configuration:** Fast shell startup with cached `compinit`, cross-platform Homebrew detection (Apple Silicon, Intel macOS, and Linuxbrew), and modular fragments (`aliases.zsh`, `functions.zsh`).
- **Safe Local Overrides:** Untracked `.local` files keep host-specific settings, internal endpoints, and credentials completely out of Git.

---

## Repository Structure

```text
dotfiles/
├── .gitignore                 # Excludes OS metadata, caches, secrets, and *.local overrides
├── .stow-local-ignore         # Prevents Stow from symlinking repo docs, scripts, or Git files
├── Brewfile                   # Cross-platform CLI formulae and macOS-gated casks
├── README.md
├── ghostty/
│   └── .config/
│       └── ghostty/
│           └── config         # Ghostty terminal settings (Tokyo Night, font, cursor)
├── scripts/
│   └── bootstrap.sh           # Idempotent setup and Stow deployment script
├── starship/
│   └── .config/
│       └── starship.toml      # Extended Tokyo Night prompt configuration
└── zsh/
    ├── .zshrc                 # Entry point: history, Homebrew, completions, modules, Starship
    └── .config/
        └── zsh/
            ├── aliases.zsh    # Cross-platform shortcuts with tool availability guards
            └── functions.zsh  # Helper functions (mkcd, extract, venv, bak, ports, restow)
```

## Prerequisites
* Git and curl (pre-installed on most Linux distributions; Xcode Command Line Tools on macOS)
* Nerd Font (e.g., `JetBrainsMono Nerd Font`) installed on the host terminal for prompt glyphs:
  * macOS: Installed automatically via `Brewfile` (`font-jetbrains-mono-nerd-font`)
  * Linux: Install via your distribution package manager or extract into `~/.local/share/fonts` and run `fc-cache -fv`

## Quick Start
1. Clone the repository:
```bash
git clone [https://github.com/paulovicks/dotfiles.git](https://github.com/paulovicks/dotfiles.git) ~/dotfiles
cd ~/dotfiles
```
2. Preview symlink changes (optional dry run):
```bash
stow -n -v ghostty starship zsh
```
3. Run the bootstrap script:
```bash
chmod +x scripts/bootstrap.sh
./scripts/bootstrap.sh
```
4. Reload your shell:
```bash
exec zsh
```

## Managing Packages with GNU Stow
Each top-level tool directory mirrors $HOME. To add, update, or remove symlinks manually:

| Action | Command |
| :--- | :--- |
| Preview changes without modifying $HOME | `stow -n -v <package>` |
| Stow a single package | `stow <package>` |
| Re-stow after adding or renaming files | `stow -R <package> (or restow <package>)` |
| Unlink a package from $HOME | `stow -D <package>` |

**Conflict handling:** GNU Stow will refuse to overwrite existing regular files in $HOME. Back up or remove any pre-existing ~/.zshrc or ~/.config/starship.toml before running ./scripts/bootstrap.sh.

### Machine-Specific Overrides & Secrets
Never commit credentials, tokens, or host-specific configurations to this repository. Use the untracked local override hooks instead (already ignored in `.gitignore` and `.stow-local-ignore`):
* **Zsh overrides:** `~/.zshrc.local` or `~/.config/zsh/local.zsh`
* **Ghostty overrides:** `~/.config/ghostty/local.config`

### Customization
* **CLI Tools & Casks:** Edit `Brewfile` and run `brew bundle --file=~/dotfiles/Brewfile --no-lock`.
* **Prompt Modules:** Edit `starship/.config/starship.toml` (changes apply immediately on the next prompt).
* **Terminal Settings:** Edit `ghostty/.config/ghostty/config` and reload with `Cmd+Shift+,` (macOS) or `Ctrl+Shift+,` (Linux).
