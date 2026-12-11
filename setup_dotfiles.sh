#!/bin/sh

# Dotfiles Setup Script
# This script creates symlinks for development tools configuration

echo "🔧 Setting up dotfiles..."

# Git configuration
echo "📝 Setting up Git configuration..."
DOTFILES_DIR=$(realpath $(dirname ${0}))
ln -sfn ${DOTFILES_DIR}/.gitconfig ~/.gitconfig
ln -sfn ${DOTFILES_DIR}/.gitignore ~/.gitignore
ln -sfn ${DOTFILES_DIR}/.ignore ~/.ignore
if [ ! -f ~/.gitconfig.local ]; then
  echo "  ⚠️  Note: Copy .gitconfig.local.sample to ~/.gitconfig.local for personal git settings"
fi

# Claude settings
echo "🔧 Setting up Claude Code configuration..."
echo "📁 Creating Claude settings symlinks..."
mkdir -p ~/.claude
ln -sfn ${DOTFILES_DIR}/.claude/commands ~/.claude/commands
ln -sfn ${DOTFILES_DIR}/.claude/CLAUDE.md ~/.claude/CLAUDE.md
ln -sfn ${DOTFILES_DIR}/.claude/settings.json ~/.claude/settings.json
ln -sfn ${DOTFILES_DIR}/.claude/statusline.sh ~/.claude/statusline.sh
ln -sfn ${DOTFILES_DIR}/.claude/agents ~/.claude/agents
ln -sfn ${DOTFILES_DIR}/.claude/skills ~/.claude/skills

# Neovim config (init.lua + lua/ ツリー全体)
echo "📁 Creating Neovim config symlink..."
mkdir -p ~/.config
# 既存が実ディレクトリだと ln -sfn が中にリンクを作ってしまうため退避する
if [ -d ~/.config/nvim ] && [ ! -L ~/.config/nvim ]; then
  mv ~/.config/nvim ~/.config/nvim.bak.$(date +%Y%m%d-%H%M%S)
fi
ln -sfn ${DOTFILES_DIR}/.config/nvim ~/.config/nvim

# Snapzy config (link the directory so app saves preserve dotfiles management)
echo "📁 Creating Snapzy config symlink..."
if [ -d ~/.config/snapzy ] && [ ! -L ~/.config/snapzy ]; then
  mv ~/.config/snapzy ~/.config/snapzy.bak.$(date +%Y%m%d-%H%M%S)
fi
ln -sfn "${DOTFILES_DIR}/.config/snapzy" ~/.config/snapzy

# Ghostty config
echo "📁 Creating Ghostty config symlink..."
mkdir -p ~/.config/ghostty
ln -sfn ${DOTFILES_DIR}/.config/ghostty/config ~/.config/ghostty/config

# Rex config
echo "📁 Creating Rex config symlink..."
mkdir -p ~/.config/rex
ln -sfn "${DOTFILES_DIR}/.config/rex/init.lua" ~/.config/rex/init.lua

# WezTerm config
echo "📁 Creating WezTerm config symlink..."
mkdir -p ~/.config/wezterm
ln -sfn ${DOTFILES_DIR}/.config/wezterm/wezterm.lua ~/.config/wezterm/wezterm.lua

# cmux config
echo "📁 Creating cmux config symlink..."
mkdir -p ~/.config/cmux
ln -sfn ${DOTFILES_DIR}/.config/cmux/cmux.json ~/.config/cmux/cmux.json

# lazygit config (macOS は XDG ではなく Application Support を読む)
echo "📁 Creating lazygit config symlink..."
mkdir -p ~/Library/Application\ Support/lazygit
ln -sfn ${DOTFILES_DIR}/.config/lazygit/config.yml ~/Library/Application\ Support/lazygit/config.yml

# Starship config
echo "📁 Creating Starship config symlink..."
mkdir -p ~/.config
ln -sfn ${DOTFILES_DIR}/.config/starship.toml ~/.config/starship.toml

# mise config
echo "📁 Creating mise config symlink..."
mkdir -p ~/.config/mise
ln -sfn ${DOTFILES_DIR}/.config/mise/config.toml ~/.config/mise/config.toml

# Zsh functions
echo "📁 Creating Zsh functions symlink..."
mkdir -p ~/.config/zsh/functions
ln -sfn ${DOTFILES_DIR}/.config/zsh/functions/ghq.zsh ~/.config/zsh/functions/ghq.zsh
ln -sfn ${DOTFILES_DIR}/.config/zsh/functions/yazi.zsh ~/.config/zsh/functions/yazi.zsh

# Cursor config
echo "📁 Creating Cursor config symlinks..."
mkdir -p ~/Library/Application\ Support/Cursor/User
ln -sfn ${DOTFILES_DIR}/.config/cursor/settings.json ~/Library/Application\ Support/Cursor/User/settings.json
ln -sfn ${DOTFILES_DIR}/.config/cursor/keybindings.json ~/Library/Application\ Support/Cursor/User/keybindings.json

# Zed config
echo "📁 Creating Zed config symlinks..."
mkdir -p ~/.config/zed
ln -sfn ${DOTFILES_DIR}/.config/zed/settings.json ~/.config/zed/settings.json
ln -sfn ${DOTFILES_DIR}/.config/zed/keymap.json ~/.config/zed/keymap.json

# Lefthook (git hooks)
if command -v lefthook >/dev/null 2>&1; then
  echo "🪝 Installing lefthook git hooks..."
  (cd "${DOTFILES_DIR}" && lefthook install)
else
  echo "  ⚠️  lefthook not found; skipping hook install (run 'brew bundle' first)"
fi

# Claude MCP setup
echo "🔌 Setting up Claude MCP servers..."
"$(dirname "${0}")/setup_claude_mcp.sh"

# Codex setup
"$(dirname "${0}")/setup_codex.sh"

echo "✅ Dotfiles setup completed!"
echo ""
echo "📝 Next steps:"
echo "  1. Copy .gitconfig.local.sample to ~/.gitconfig.local for personal git settings"
echo "  2. Copy .zsh_secrets.example to ~/.zsh_secrets for private environment variables"
echo "  3. Restart Claude Code and your shell to apply the new settings"
