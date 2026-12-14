#!/bin/sh

# Don't prompt for confirmation before installing dependencies.
export HOMEBREW_NO_ASK=1

# Install installer dependencies.
brew install stow

# GnuPG
# =====
brew install gnupg
brew install pinentry-mac
stow --no-folding gnupg
chmod 700 ~/.gnupg
chmod 600 ~/.gnupg/*

# Fish
# ====
brew install fish
curl -L -o ~/.config/fish/functions/fisher.fish --create-dirs https://git.io/fisher
stow --no-folding fish
mkdir ~/bin

# Neovim
# ======
brew install neovim
curl -L -o ~/.local/share/nvim/site/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
stow --no-folding neovim
nvim +PlugInstall +qa

# Git
# ===
brew install git
stow --no-folding git
curl -L -o ~/.config/git/ignore --create-dirs https://raw.githubusercontent.com/github/gitignore/master/Global/macOS.gitignore

# Ghostty
# =======
brew install --cask ghostty
stow --no-folding ghostty

# mise
# ====
brew install mise
stow --no-folding mise

# Agent instructions
# ==================
stow --no-folding agents

# Claude Code
# ===========
curl -fsSL https://claude.ai/install.sh | bash
stow --no-folding claude

# Pi
# ==
mkdir -p ~/.pi/agent
ln -sf ~/.config/agents/AGENTS.md ~/.pi/agent/AGENTS.md

# ---

fish -c "fisher update"

mise install

# Wi-Fi MAC address check
# =======================
./check-wifi-mac.sh
