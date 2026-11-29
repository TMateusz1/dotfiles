# AGENTS.md

Instructions for coding agents working in this public dotfiles repository.

## Hard rules

- Never commit secrets, credentials, private infrastructure addresses or sensitive
  paths. Use ignored local overrides or environment variables for private data.
  Inspect the actual diff for sensitive content before any authorized commit.
- Never run Git commands that change repository or working-tree state (including
  add, commit, stash and push) unless the user explicitly requests that specific
  action in the current turn. Leave staging and commits to the user.
- Keep documentation minimal: a short README with setup commands and essential
  caveats. Do not create a docs directory, per-tool guides or change narratives.
  Use brief config comments only when they explain a non-obvious choice.

## Ownership and layout

- Root `mise.toml` and `mise.lock` own repository checks and native mise
  `[dotfiles]` / `[bootstrap.repos]` provisioning: dotfiles, Zsh plugins and
  shell integration. Do not build a custom installer or stow script.
- `mise/config.toml` and `mise/config.macos.toml` are the user's global configs,
  linked under `~/.config/mise/`. They own tool and macOS package installation.
  Expose `global:setup` for installation and `global:update` for upgrades. On
  macOS include packages, Docker CLI plugin links and VS Code extensions. Keep
  both separate from repo bootstrap.
- Name top-level config directories after the tool's lowercase config-directory
  name. Add every managed config to root `[dotfiles]`, using the tool's real path.
- Prefer whole-directory symlinks for read-only config. For tools that write into
  their config directory, link individual owned files and ignore generated state.
- VS Code (`vscode/`) links individual owned files into
  `~/Library/Application Support/Code/User/` on macOS only (`variants` in root
  `[dotfiles]`), keeping machine state local. Track extension IDs in
  `vscode/extensions.txt` and mirror workspace/LSP extensions into
  `remote.SSH.defaultExtensions`; keep SSH hosts in `~/.ssh/config`.

## Config conventions

- Use Catppuccin, defaulting to Mocha, and prefer official theme ports.
- Preserve VS Code's Catppuccin Mocha/Latte, Catppuccin Icons, and 1:1 Neovim
  keybinding parity via `vscode-neovim` (`vscode/init.lua` owns in-editor modal
  motions and `<Space>` leader bindings; `vscode/keybindings.json` owns
  navigation, completion, and non-editor `<Space>` chords, without `whichkey`).
  `vscode/init.lua` reuses plugins and Treesitter parsers from
  `~/.local/share/nvim` without modifying `nvim/`. Prefer native features; add
  extensions for concrete needs.
- Keep keybindings strictly in sync across Neovim (`nvim/`) and VS Code
  (`vscode/init.lua`, `vscode/keybindings.json`): every addition, change or
  removal of a keybinding in one editor must be mirrored in the other and in
  `keybindings.md` in the same change (or documented as a gap in `keybindings.md`
  when no equivalent exists).
- VS Code extensions (`JetBrains.goland-server` for Go, never `golang.go`) and
  Neovim (`mise/config.toml`) manage editor language tooling; mise owns runtimes,
  compilers and repository checks. Keep related snippets consistent across
  Neovim and VS Code.
- Prefer readable native config and maintained, trusted upstream projects. Add
  dependencies only when required by the task.
- Require mise `2026.11.1` or newer via `min_version`.
- Enable `lockfile = true` and `disable_backends = ["asdf", "vfox"]` in repo and
  global mise settings. Keep affected lockfiles current. Link global config and
  lockfiles together so the committed pins apply on the machine.
- Use established formatters and linters in `hk.pkl`. If none exists, verify with
  the real tool when editing; do not invent bespoke validation scripts.
- When adding a tool, verify its config and whether it writes local state, apply
  theming where supported, wire its dotfiles and installation, and update the
  README only when setup instructions or essential caveats change.
