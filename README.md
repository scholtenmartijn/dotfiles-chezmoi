# Dotfiles (Chezmoi)

> **Warning**
> This is a personal development environment configuration. Use at your own risk. These dotfiles will install software and modify system configurations. Review the scripts before running on your machine.

Personal dotfiles managed with [chezmoi](https://www.chezmoi.io/).

## Why: togisumasu

**研ぎ澄ます (togisumasu)** is Japanese for "to sharpen, to hone to a fine edge". A craftsman sharpens their
tools before the work and between the work, because sharp tools make good work easy and dull tools make every
cut a fight. The sharpening never ends: it is part of the craft.

My way of working changed. AI agents write most of the code now. My work is to give direction, read the
diffs, and correct the course. These dotfiles sharpen my tools for that work:

- **One place to work.** Ghostty runs herdr, and herdr runs the agents side by side, one workspace for each
  task. The sidebar shows which agent works, which one waits for me, and which one is done.
- **Review first.** Neovim is a tool to read diffs, not a full IDE. `wtd`, `Space dm` and `Ctrl+A Shift+D`
  show a branch like the "Files changed" view of a pull request, on my machine.
- **The same keys everywhere.** herdr locally and tmux over SSH use the same prefix (`Ctrl+A`) and keys. One
  cheatsheet (`Ctrl+A m`) shows all of them.
- **Calm and readable.** One theme (Solarized Vivid, dark or light), clear borders between panes, and no noise.

Each change is small and goes in through a pull request. When something feels dull in daily work, I sharpen
it here. The start is inspired by [craftzdog/dotfiles](https://github.com/craftzdog/dotfiles).

Start the session with `togi`.

## Quick Install (From Scratch)

Bootstrap a new machine with a single command:

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply mrcontainer/dotfiles-chezmoi
```

After installation, set zsh as default and restart your session:
```bash
chsh -s $(which zsh)
```

## Machine with its own Neovim config

`chezmoi init` asks "Manage the Neovim config with chezmoi". Answer `false` on a machine that keeps its own
`~/.config/nvim`. chezmoi then skips that folder. To change the answer later, run `chezmoi init --prompt`.

## Worktree helpers

`wta`, `wtj` and `wtprune` (`dot_zshrc.d/worktrunk.zsh`) scan `~/projects` and each client folder: a folder
below `~/projects` with an `AGENTS.md` overlay. Set `WT_ROOTS` before the fragment loads to override.
When `harness` (ai-harness-config) is installed, `wtprune` runs `harness cleanup` with its arguments, for
example `wtprune --dry-run`. That also archives the finished harness runs. Test: `zsh tests/worktrunk.test.zsh`.

## Inbox capture (harness)

`todo <text>` (`dot_zshrc.d/harness.zsh`) and `<leader>it` in Neovim (`martijn/config/harness.lua`) add one line to the
inbox of the current client with `harness todo`. The `harness` binary comes from ai-harness-config
(`install.sh`). Test: `zsh tests/harness.test.zsh`.

## Testing / Reset Chezmoi

To reset chezmoi and start fresh (useful for testing):

```bash
# Remove chezmoi state and source directory
rm -rf ~/.local/share/chezmoi ~/.config/chezmoi

# Remove applied dotfiles (optional - be careful!)
rm -rf ~/.zshrc ~/.p10k.zsh ~/.gitconfig ~/.config/nvim ~/.config/ghostty ~/.config/herdr ~/.config/tmux

# Re-initialize from local repo (from your dotfiles-chezmoi directory)
chezmoi init --apply .

# Or re-initialize from remote
chezmoi init --apply mrcontainer/dotfiles-chezmoi
```

To see what chezmoi would change without applying:
```bash
chezmoi diff
```

To run a dry-run of the apply:
```bash
chezmoi apply --dry-run --verbose
```

## Prerequisites

Before bootstrapping, ensure you have the following set up:

### 1. Git Configuration
```bash
# Install git
sudo apt install git     # Ubuntu/Pop!_OS
sudo pacman -S git       # CachyOS/Arch
brew install git         # macOS

# Configure identity
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

If git is already configured, chezmoi reuses `user.name`, `user.email` and `user.signingkey`
from the existing global config during `chezmoi init` and does not prompt. On a machine
without a git identity it asks for them once and stores them in `~/.config/chezmoi/chezmoi.toml`
(change them later with `chezmoi edit-config`, not `git config --global`, since `~/.gitconfig` is managed).

### 2. GPG Key (for signed commits)

GPG is installed automatically via the base packages script (`gnupg` + `pinentry-mac` on macOS).

```bash
# Generate key (use RSA 4096, your GitHub email)
gpg --full-generate-key

# Get key ID (long hex after "sec rsa4096/")
gpg --list-secret-keys --keyid-format=long

# Export public key — add this to GitHub → Settings → SSH and GPG keys
gpg --armor --export <key-id>

# Configure git signing
git config --global user.signingkey <key-id>
git config --global commit.gpgsign true
```

**macOS only** — configure pinentry-mac so GPG can prompt for your passphrase:
```bash
echo "pinentry-program $(which pinentry-mac)" >> ~/.gnupg/gpg-agent.conf
gpgconf --kill gpg-agent
```

### 3. MesloLGS NF Font
Required for Powerlevel10k in other terminals (Ghostty ships its own Nerd Font symbols). Installed automatically by the Neovim script (download from [powerlevel10k-media](https://github.com/romkatv/powerlevel10k-media) on Ubuntu, `ttf-meslo-nerd` via pacman on CachyOS/Arch, `font-meslo-lg-nerd-font` cask on macOS).

### 4. Install Chezmoi
```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin  # Ubuntu/Pop!_OS
sudo pacman -S chezmoi                                    # CachyOS/Arch
brew install chezmoi                                      # macOS
```

## Quick Start

Bootstrap a new machine with a single command:

```bash
chezmoi init --apply <repo-url>
```

This will:
1. Clone this repository
2. Install base system packages (apt on Ubuntu/Pop!_OS, pacman on CachyOS/Arch, brew on macOS)
3. Install and configure Oh-My-Zsh with Powerlevel10k
4. Install development tools (kubectl, docker, azure-cli, aws-cli, claude-code)
5. Install and configure Neovim with LSP, treesitter, and plugins
6. Install Ghostty, herdr, lazygit, zoxide, glow and bat (`run_once_install-terminal.sh.tmpl`)
7. Install AeroSpace tiling window manager (macOS)
8. Install Karabiner-Elements key remapping (macOS)
9. Apply all dotfiles (including the Hyprland config on Linux)

To use an already-cloned working copy as the source instead of letting chezmoi clone into
`~/.local/share/chezmoi`:

```bash
ln -s ~/Projects/dotfiles-chezmoi ~/.local/share/chezmoi
chezmoi init        # renders ~/.config/chezmoi/chezmoi.toml, no clone
chezmoi diff
chezmoi apply -v
```

## Post-Install Steps

After the initial setup, run the following to set zsh as your default shell:

```bash
chsh -s $(which zsh)
```

Then **log out and log back in** (or reboot) for the change to take effect.

## What's Included

### Terminal
- **Ghostty** - Terminal, JetBrains Mono with Solarized Dark - Vivid
- **herdr** - Local workspace manager for agents (panes, tabs, workspaces, agent status sidebar), prefix `Ctrl+A`
- **tmux** - For SSH and remote hosts, same keys and theme as herdr
- **Key cheatsheet** - all shortcuts on one page: `keys` in a shell, `prefix m` in herdr and tmux, `Space ?` in nvim
- **lazygit + delta** - Side-by-side diffs, Solarized dark colors
- **zoxide** (`z`, `zi`) and **`fcd`** (fzf over the repos in `~/projects`)
- **Oh-My-Zsh** with Powerlevel10k theme
- Plugins: git, kubectl, kubectx, docker, terraform, aws, azure, zsh-autosuggestions, zsh-syntax-highlighting
- Useful aliases for kubectl, terraform, docker, git, and more

### Theme
**Solarized Vivid**, dark and light, in every tool. The dark palette is by [craftzdog](https://github.com/craftzdog)
(Takuya Matsuyama). The source of both palettes is `dot_config/ghostty/themes/`.
- Ghostty follows the macOS appearance. `theme` or `Ctrl+A t` switches it; `theme dark` and `theme light` set it.
- herdr, tmux, the prompt, lazygit, delta and Claude Code use the colors of the terminal by name or number, so they
  follow Ghostty. The diff backgrounds are the numbers 22 to 88 in the palettes.
- Neovim reads the background of the terminal and selects its own dark or light colors.
- Hyprland has the dark values in its own config. On Linux, Ghostty is always dark.
- Claude Code: run `/theme` and select "Solarized Vivid". chezmoi does not manage `~/.claude/settings.json`.

### Development Tools
- **Neovim** - Primary editor with full IDE features
- **kubectl** - Kubernetes CLI
- **kubectx/kubens** - Kubernetes context/namespace switcher
- **Docker** - Container runtime
- **Azure CLI** - Azure cloud management
- **AWS CLI** - AWS cloud management
- **Claude Code** - AI coding assistant

### macOS Desktop (darwin only)
- **AeroSpace** - Tiling window manager (i3-like)
- **Karabiner-Elements** - Key remapping (Linux-style Ctrl shortcuts)

### Linux Desktop (CachyOS)
- **Hyprland** - Wayland compositor config (native Lua, CachyOS + Noctalia); keybindings mirror AeroSpace with Super instead of Alt. Config only, Hyprland itself comes with the CachyOS install.

### Neovim Features
Based on [craftzdog/dotfiles](https://github.com/craftzdog/dotfiles). Neovim here is a viewer for agent diffs and an
editor for markdown, not a full IDE.
- **Plugin Manager**: built-in `vim.pack` (Neovim 0.12 or later)
- **Theme**: [solarized-osaka.nvim](https://github.com/craftzdog/solarized-osaka.nvim), `vivid` style
- **Diff review**: codediff.nvim, mini.diff overlay, gitsigns, snacks hunk picker
- **Auto reload**: files that an agent changes reload by themselves
- **Markdown**: render-markdown.nvim, wrap and spell check
- **Pickers**: snacks.nvim; **File Explorer**: oil.nvim; **Key hints**: which-key
- **LSP** (navigation and diagnostics): Go, Python, YAML, Terraform, Lua, Bash, Markdown
- **Formatting**: conform.nvim, manual only (`<leader>f`)

### Key Aliases
```bash
v       -> nvim
k       -> kubectl
kgp     -> kubectl get pods
kctx    -> kubectx
kns     -> kubens
tf      -> terraform
dc      -> docker compose
```

## Keybindings

All keys for herdr, tmux, Neovim, zsh and Ghostty are in [`dot_config/keys/keys.md`](dot_config/keys/keys.md).
Open it with `prefix m` in herdr or tmux, or run `keys`.

## Customization

### Karabiner-Elements (macOS Key Remapping)

Provides Linux-style keyboard shortcuts on macOS. The rules match the left and the right Ctrl key (and the left and the right Cmd key for SIGINT).

| Shortcut | Action |
|----------|--------|
| `Ctrl+C` | Copy (everywhere) |
| `Ctrl+V` | Paste (not in terminals: there Ctrl+V goes to the app, so Claude Code can paste a screenshot) |
| `Ctrl+Shift+V` | Paste text in terminals |
| `Ctrl+X` | Cut (everywhere) |
| `Ctrl+Space` | Spotlight / search |
| `Cmd+C` | SIGINT in terminals (stop process) |
| `Ctrl+Z/A/S/F/T/W` | Undo / select all / save / find / new tab / close tab (not in terminals) |

#### Kinesis Advantage 360 Pro (ZMK)

Both Ctrl keys stay Ctrl: do not swap Ctrl and Cmd in System Settings → Keyboard → Modifier Keys. Karabiner ignores that setting for the devices that it modifies, and a swap would send Cmd+A in place of the herdr prefix `Ctrl+A`. The Win keys send Cmd.

The Adv360 reports itself as a keyboard and a pointing device (ZMK mouse keys). Karabiner does not modify pointing devices by default, so `karabiner.json` has a `devices` entry (vendor `7504`, product `24926`) with `"ignore": false`. You can also turn it on in Karabiner-Elements → Devices → "Modify events".

The Karabiner virtual keyboard is ISO (it matches the built-in MacBook keyboard). macOS swaps the backtick key on ISO, so the ANSI Adv360 types `§` instead of `` ` ``. The Adv360 device entry maps `grave_accent_and_tilde` to `non_us_backslash` to correct this.

#### Required macOS Setting

Disable the default Ctrl+Space input source shortcut, otherwise macOS intercepts it before Karabiner:

```
System Settings → Keyboard → Keyboard Shortcuts → Input Sources
→ Uncheck "Select the previous input source" (^Space)
```

#### Post-Install

Grant accessibility permissions when prompted:
```
System Settings → Privacy & Security → Accessibility → Enable Karabiner components
```

### AeroSpace (macOS Tiling Window Manager)

i3-inspired tiling window manager. Starts at login automatically.

| Key | Action |
|-----|--------|
| `Alt+H/J/K/L` | Focus window (vim-style) |
| `Alt+Shift+H/J/K/L` | Move window |
| `Alt+1-0` | Switch workspace 1–10 |
| `Alt+Shift+1-0` | Move window to workspace |
| `Alt+F` | Fullscreen |
| `Alt+/` | Toggle tiles layout |
| `Alt+,` | Toggle accordion layout |
| `Alt+-` / `Alt+=` | Resize smaller / larger |
| `Alt+Tab` | Switch to previous workspace |
| `Alt+Shift+Tab` | Move workspace to next monitor |
| `Alt+Shift+;` | Enter service mode |

**Service mode** (`Alt+Shift+;`):
| Key | Action |
|-----|--------|
| `Esc` | Reload config & exit |
| `R` | Flatten workspace tree |
| `F` | Toggle floating/tiling |
| `Backspace` | Close all windows but current |

Workspaces 1–5 are pinned to the main monitor, 6–10 to secondary.

### Powerlevel10k
Run `p10k configure` to customize the prompt.

### Git Config
Edit `~/.gitconfig` to set your email and GPG signing key.

## Directory Structure

```
.
├── .chezmoi.toml.tmpl           # Chezmoi configuration
├── .chezmoiignore               # Files to ignore
├── run_once_before_install-base.sh.tmpl
├── run_once_install-ohmyzsh.sh.tmpl
├── run_once_install-devtools.sh.tmpl
├── run_once_install-neovim.sh.tmpl
├── run_once_install-karabiner.sh.tmpl
├── run_once_install-aerospace.sh.tmpl
├── run_once_install-opencode.sh.tmpl
├── run_once_install-terminal.sh.tmpl  # Ghostty, herdr, lazygit, zoxide, glow, bat
├── dot_local/bin/               # keys, ide, herdr-move-workspace
├── dot_zshrc.tmpl               # Zsh configuration (sources ~/.zshrc.d/*.zsh)
├── dot_zshrc.d/                 # Modular zsh fragments (one file per tool)
│   ├── opencode.zsh
│   ├── zoxide.zsh
│   └── fzf-nav.zsh              # fcd
├── dot_p10k.zsh                 # Powerlevel10k config
├── dot_gitconfig.tmpl           # Git configuration
├── dot_aerospace.toml           # AeroSpace tiling WM config
├── dot_claude/themes/           # Claude Code theme
└── dot_config/
    ├── ghostty/                     # Terminal config and the Solarized Dark - Vivid theme
    ├── herdr/config.toml            # Agent workspace manager (prefix Ctrl+A)
    ├── tmux/tmux.conf               # tmux for SSH, same keys as herdr
    ├── keys/keys.md                 # Key cheatsheet (prefix m)
    ├── lazygit/config.yml           # lazygit with delta
    ├── karabiner/
    │   └── karabiner.json           # Key remapping (Linux-style shortcuts)
    └── nvim/
        ├── init.lua
        ├── after/lsp/lua_ls.lua
        └── lua/martijn/
            ├── config/              # options, keymaps, autocmds, harness
            ├── plugins/             # vim.pack list and setup (ui, editor, lsp, treesitter, keymaps)
            └── utils/               # lualine, tabline, lazygit, editor helpers
```

## Supported Platforms

- Ubuntu / Pop!_OS
- WSL (Ubuntu-based)
- macOS (Apple Silicon / Intel)

## Updating

Pull the latest changes and apply:
```bash
chezmoi update
```

Or manually:
```bash
chezmoi git pull
chezmoi apply
```
