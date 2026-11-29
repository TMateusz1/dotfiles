# dotfiles

Personal shell, editor and CLI configuration, managed with
[mise](https://mise.jdx.dev) and themed with Catppuccin Mocha.

From this repository, with mise 2026.11.1 or newer installed:

```sh
mise run bootstrap:all
mise run global:setup
```

- Root `mise.toml` provisions dotfile symlinks, Zsh plugins and mise completion.
- `mise/config*.toml` installs global tools. On macOS, setup also installs
  Homebrew formulae (Colima, Docker, Buildx, Compose), apps and fonts, links
  Docker CLI plugins, and syncs VS Code extensions. The native formula provider
  requires Apple Silicon. Lima is installed as Colima's dependency.
- Neovim is part of both: bootstrap links its config, and setup (or the first
  launch, which also fetches lazy.nvim) restores plugins from
  `nvim/lazy-lock.json` and builds Treesitter parsers.
- VS Code (`vscode/`) is provisioned on macOS only: `vscode-neovim` reuses the
  plugins and Treesitter parsers restored by `global:nvim-setup`, Remote-SSH
  reads hosts from `~/.ssh/config` and auto-installs workspace extensions on
  Linux remotes, and `JetBrains.goland-server` preview builds stay current via
  `mise run global:update` (keep `golang.go` uninstalled).
- Zellij starts locked by default so every `Ctrl+<letter>` key reaches Neovim
  and Zsh directly. Use `Ctrl+g` to unlock Zellij modes; `Alt` and `Ctrl+Shift`
  shortcuts stay active everywhere, and `Ctrl+arrows` cross Neovim splits and
  Zsh panes seamlessly.
- Start the container runtime when needed: `colima start`.

Use `mise run global:update` to upgrade global tools and macOS packages,
refresh Docker plugin links, and update tool pins and lockfiles for review.

Preview symlinks with `mise run bootstrap:dry-run`; inspect provisioning with
`mise run bootstrap:status`. Install repo checks with `mise install --locked`,
then run `mise exec -- hk run check --all`.

Keep secrets and SSH hosts (`~/.ssh/config`) in local untracked files.
See [AGENTS.md](AGENTS.md) for repository conventions.
