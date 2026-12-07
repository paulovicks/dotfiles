# dotfiles

## Setup
```bash
## Clone the repository and make bootstrap executable
cd ~
git clone https://github.com/paulovicks/dotfiles.git
chmod +x ~/dotfiles/scripts/bootstrap.sh
```

## Usage
```bash
## Verification test (DRY-RUN)
cd ~/dotfiles && stow -n -v -R ghostty starship zsh

## Apply symlinks and reload the shell
stow -R ghostty starship zsh && reload
```