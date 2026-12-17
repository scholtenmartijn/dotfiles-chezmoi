# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Key Principle

**Never change the live system.** Do not run `chezmoi apply`, `chezmoi init`, `chezmoi update`, or an install script. Show the command, explain what it does, then wait for the user.

Git follows the handoff mode of `~/projects/AGENTS.md`: a task branch, a one-line commit, a push of the task branch, and a draft pull request. You can run the tests in `tests/`.

## What This Repo Is

Chezmoi-managed dotfiles for a Platform/DevOps engineer. Changes here are applied to the live system via chezmoi. The repo is bootstrapped on new machines with:

```bash
chezmoi init --apply mrcontainer/dotfiles-chezmoi
```

## Chezmoi Workflow

Apply changes after editing files in this repo:
```bash
chezmoi apply
```

Preview what would change without applying:
```bash
chezmoi diff
chezmoi apply --dry-run --verbose
```

Pull and apply latest from remote:
```bash
chezmoi update
```

Reset chezmoi state for testing (destructive — confirm with user before suggesting):
```bash
rm -rf ~/.local/share/chezmoi ~/.config/chezmoi
chezmoi init --apply .
```

## File Naming Conventions (Chezmoi)

| Prefix/Suffix | Meaning |
|---|---|
| `dot_` | Becomes `.` (e.g., `dot_zshrc` → `~/.zshrc`) |
| `.tmpl` | Go template — processed by chezmoi before applying |
| `run_once_` | Script run exactly once per machine |
| `run_once_before_` | Run once, before other files are applied |

## Template Variables

Chezmoi templates use `{{ .chezmoi.os }}` for platform detection:
- `"linux"` — Ubuntu/Pop!_OS/WSL, CachyOS
- `"darwin"` — macOS

Linux distro: `{{ .chezmoi.osRelease.id }}` → `"ubuntu"`, `"pop"`, `"cachyos"` (or `"arch"`)

Arch-family detection (CachyOS has `ID=cachyos ID_LIKE=arch`; plain Arch has no `ID_LIKE`, hence `index`):
```
{{ if or (eq .chezmoi.osRelease.id "arch") (eq (index .chezmoi.osRelease "idLike" | default "") "arch") }}
```
Install scripts branch three ways inside the `linux` block: ubuntu/pop (apt), arch (`pacman -S --needed --noconfirm`), then darwin (brew). The base script runs `pacman -Syu` first; later scripts rely on that fresh database and must not call `pacman -Sy` themselves (partial upgrade).

Git identity (`.name`, `.email`, `.signingkey`) comes from `[data]` in `.chezmoi.toml.tmpl`: it is read from an existing global git config at `chezmoi init` time and only prompted (`promptStringOnce`) when missing. `dot_gitconfig.tmpl` enables GPG signing only when `.signingkey` is set.

## Architecture

```
.
├── run_once_before_install-base.sh.tmpl   # Base packages (apt/pacman/brew)
├── run_once_install-ohmyzsh.sh.tmpl       # Oh-My-Zsh + Powerlevel10k
├── run_once_install-devtools.sh.tmpl      # kubectl, docker, az, aws, claude-code
├── run_once_install-neovim.sh.tmpl        # Neovim + build from source
├── run_once_install-opencode.sh.tmpl      # opencode AI agent (--no-modify-path)
├── run_once_install-worktrunk.sh.tmpl     # worktrunk `wt` (brew/pacman/cargo; no shell install)
├── run_once_install-terminal.sh.tmpl      # Ghostty, herdr, lazygit, zoxide, glow, bat
├── dot_local/bin/                         # keys (cheatsheet), theme (dark/light), ide (layout), herdr-move-workspace
├── dot_zshrc.tmpl                         # Zsh config (templated; sources ~/.zshrc.d/*.zsh)
├── dot_zshrc.d/                           # Modular zsh fragments (one file per tool)
│   ├── opencode.zsh                       # opencode PATH + alias
│   ├── harness.zsh                        # `todo <text>`: harness todo (inbox capture)
│   ├── worktrunk.zsh                      # wt shell init + wts/wtl/wta/wtj/wtm/wtd/wtprune helpers (roots: ~/projects + client folders)
│   ├── zoxide.zsh                         # zoxide init (`z`, `zi`)
│   ├── herdr.zsh                          # `togi`: the togisumasu herdr session
│   ├── lazygit.zsh                        # LG_CONFIG_FILE: ~/.config/lazygit on macOS too
│   └── fzf-nav.zsh                        # `fcd`: fzf over the repos below FCD_ROOTS
├── tests/                                 # zsh tests for the fragments (ignored by chezmoi)
├── dot_p10k.zsh                           # Powerlevel10k prompt config
├── dot_gitconfig.tmpl                     # Git config (templated for credential helper)
├── dot_claude/themes/                     # Claude Code theme (select with /theme; settings.json is not managed)
└── dot_config/
    ├── ghostty/                           # Terminal: config.ghostty.tmpl, themes/ dark and light (palette source for all tools)
    ├── herdr/config.toml                  # Local agent workspace manager, prefix Ctrl+A
    ├── tmux/tmux.conf                     # tmux for SSH: same keys and theme as herdr
    ├── keys/                              # Key cheatsheet (prefix m) and its glow style. Update it with each key change; tests/keys.test.zsh checks it.
    ├── lazygit/config.yml                 # lazygit with delta pager
    ├── worktrunk/config.toml              # wt worktree path (not .tmpl: {{ }} is wt syntax)
    ├── hypr/                              # Hyprland (Linux only, native Lua config; CachyOS + Noctalia)
    │   ├── hyprland.lua                   # Entry point, requires config/*.lua in order
    │   └── config/binds.lua               # Keybindings: mirrors dot_aerospace.toml with SUPER instead of Alt
    └── nvim/                              # Based on craftzdog/dotfiles. Viewer for agent diffs + markdown editor
        ├── init.lua                       # Loads martijn.config.* then martijn.plugins
        ├── after/lsp/*.lua
        └── lua/martijn/
            ├── config/                    # options (leader = Space), keymaps, autocmds (auto reload), harness
            ├── plugins/init.lua           # Plugin list (vim.pack, Neovim >= 0.12)
            ├── plugins/*.lua              # ui, editor, lsp, treesitter, util, keymaps
            └── utils/                     # icons, lualine, tabline, lazygit, editor helpers
```

## Data flags

- `nvim` (`promptBoolOnce`, default `true`): `false` skips `~/.config/nvim` through `.chezmoiignore`. Use it on a
  machine that keeps its own Neovim config.

## Tests

Run `zsh tests/<name>.test.zsh` for each file in `tests/`. Add a test when you change a shell fragment.

## run_once Script Pattern

All install scripts follow this idempotent pattern:

```bash
#!/bin/bash
set -e

if command -v <tool> &> /dev/null; then
    echo "✓ <tool> already installed"
    exit 0
fi

# Installation logic
```

Scripts must be idempotent — they run once per machine based on content hash.

## Conventional Commits

Use conventional commit format: `feat:`, `fix:`, `chore:`, etc.

## User Context

- Platform/DevOps engineer; primary languages: Go, Python, YAML
- Targets: Ubuntu (Pop!_OS + WSL) and macOS M2
- Manages OpenShift/Kubernetes, Azure, Terraform
- Wants to understand changes before executing them
