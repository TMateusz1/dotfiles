# Every Zsh reads this, including non-interactive SSH commands used by Zed.
# Keep it quiet and cheap; interactive setup belongs in .zshrc.

# Several tools' configs in this dotfiles repo (fzf, ripgrep, and — on
# macOS specifically — k9s and Go's own env file) only resolve to
# ~/.config/<tool>/... when this is set; macOS doesn't export it by default.
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

typeset -U path PATH
if [[ -d "$HOME/.local/bin" ]]; then
  path+=("$HOME/.local/bin")
fi
export PATH
