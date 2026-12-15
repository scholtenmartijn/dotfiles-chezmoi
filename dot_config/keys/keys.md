# togisumasu: keybindings

Sharpen your tools. Start or attach to the session with `togi`.

Prefix = `Ctrl+A` in herdr and tmux. Open this sheet: `prefix m`. Built-in key list: `prefix ?`.

## herdr (local) and tmux (SSH): the same keys

| Key | Action |
| --- | --- |
| `prefix \|` / `prefix -` | Split right / split down |
| `prefix h j k l` or `Ctrl+Shift+h j k l` | Focus pane |
| `prefix H J K L` | Resize pane |
| `prefix ;` | Last pane |
| `prefix e` | Close all other panes |
| `prefix z` | Zoom pane |
| `prefix c` | New tab (tmux: window) |
| `prefix ,` / `prefix &` | Rename / close tab |
| `Ctrl+Shift+Left/Right` | Move tab |
| `Ctrl+Shift+[` / `]` | Previous / next workspace (tmux: session) |
| `Ctrl+Shift+Up/Down` | Move workspace in sidebar (herdr) |
| `prefix u` | Go to workspace, tab or agent |
| `prefix b` | Toggle sidebar with agent status (herdr) |
| `prefix Shift+n` | New workspace, asks for a name (herdr) |
| `prefix Shift+w` | Rename workspace (herdr) |
| `prefix Shift+o` | Jump to the agent that sent the last notification (herdr) |
| `prefix g` | lazygit |
| `prefix Shift+d` | Review this worktree's branch vs main in nvim (herdr) |
| `prefix i` | IDE layout: agent left, nvim top right, shell bottom right |
| `prefix o` | Open the current directory in the file manager |
| `prefix [` | Copy mode (`v` select, `y` copy) |
| `prefix d` | Detach (reattach with `togi`) |
| `prefix r` | Reload config |

## Neovim (leader = `Space`)

Press `Space` and wait: which-key shows the rest.

| Key | Action |
| --- | --- |
| `Space dm` | Review this branch vs main, like a PR (codediff) |
| `Space dv` | Open diff view of all changes (codediff) |
| `:CodeDiff pr <n>` | Review GitHub PR number `n` |
| `Space dh` / `Space dH` | History of this file / of the repo |
| `]c` / `[c` | Next / previous hunk |
| `Space gd` | Toggle inline diff overlay (mini.diff) |
| `Space gh` / `Space gs` | Stage hunk / toggle stage file |
| `Space gb` / `Space gB` | Blame line / blame buffer |
| `Space go` | Open file at the commit that changed this line |
| `;h` | Pick changed hunks |
| `;f` / `;r` | Find files / grep |
| `;;` | Resume last picker |
| `\\` | Buffers |
| `;e` | Diagnostics |
| `;g` | lazygit |
| `sf` | File explorer (oil, `h` up, `q` close) |
| `gd` / `gr` / `gI` / `K` | Definition / references / implementation / hover |
| `Space f` | Format file |
| `Space yf` | Copy `path#Lline` (paste it into Claude) |
| `Space cc` (visual) | Copy selection as a markdown code block |
| `Space it` | Add a to-do to the harness inbox |
| `ss` / `sv`, `sh sj sk sl` | Split, move between splits |
| `Tab` / `Shift+Tab` | Next / previous tab |

Files that an agent changes reload by themselves.

## zsh

| Key | Action |
| --- | --- |
| `Ctrl+T` | fzf: insert a file path |
| `Ctrl+R` | fzf: search history |
| `z <dir>` / `zi` | Jump to a frequent directory (zoxide) |
| `fcd` | fzf: go to a project directory |
| `togi` | Start or attach to the togisumasu herdr session |
| `wts [branch]` | `wt switch`: go to a worktree of this repo (`--create` makes one) |
| `wtl` | `wt list`: list the worktrees of this repo |
| `wtj` | fzf: go to a worktree |
| `wtm` | Go to the root of the main checkout (`wt switch ^`) |
| `wtd` | fzf: pick a worktree, review its branch vs main in nvim |
| `wt step diff` | Print the branch diff (delta) in the current worktree |
| `review [dir]` | Review the branch of `dir` in nvim |

## Ghostty

| Key | Action |
| --- | --- |
| `Cmd+T` / `Cmd+N` | New tab / window |
| `Cmd+Shift+,` | Reload config |
| `Cmd+Shift+P` | Command palette |
| Left `Option` | Alt (for herdr, tmux, nvim) |
| `Ctrl+V` | Paste a clipboard screenshot into Claude Code |
| `Ctrl+Shift+V` | Paste text |
