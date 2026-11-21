#!/usr/bin/env bash
# Install TPM and the default status bar theme before tmux starts.
set -euo pipefail

if [[ ! -d "$HOME/.tmux/plugins/tpm" ]]; then
  echo "Installing TPM..."
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi

if [[ ! -f "$HOME/.tmux/plugins/tmux-dotbar/dotbar.tmux" ]]; then
  echo "Installing tmux-dotbar..."
  git clone https://github.com/vaaleyard/tmux-dotbar.git "$HOME/.tmux/plugins/tmux-dotbar"
fi
