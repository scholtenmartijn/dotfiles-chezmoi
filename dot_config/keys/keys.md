# togisumasu

Open this sheet: `keys` in a shell, `prefix m` in herdr and tmux, `Space ?` in nvim. Search: `/`, then `n`. Close: `q`.

Prefix = `Ctrl+A`. Start or attach to the session: `togi`.

## Worktrees

| Key | Action |
| --- | --- |
| `wts [branch]` | Switch to a worktree of this repo (`--create` makes one) |
| `wtm` | Go to the root of the main checkout |
| `wtl` / `wta` | List the worktrees of this repo / of all repos |
| `wtj` | Pick a worktree in any repo and go to it |
| `wtd` | Pick a worktree in any repo and review its branch in nvim |
| `review [dir]` | Review the branch of this directory in nvim |
| `wt step diff` | Print the branch diff in the shell |
| `wtprune` | Remove merged worktrees in all repos |
| `prefix Shift+d` | Review the branch of this pane in nvim (herdr) |
| `Space dm` | Review this branch, inside nvim |

## herdr and tmux: panes

| Key | Action |
| --- | --- |
| `prefix \|` / `prefix -` | Split right / down |
| `prefix h j k l` | Focus pane. Also `Ctrl+Shift+h j k l` |
| `prefix H J K L` | Resize pane |
| `prefix ;` | Last pane |
| `prefix z` | Zoom pane |
| `prefix e` | Close all other panes |
| `prefix [` | Copy mode: `v` select, `y` copy |

## herdr and tmux: tabs and workspaces

| Key | Action |
| --- | --- |
| `prefix c` | New tab (tmux: window) |
| `prefix ,` / `prefix &` | Rename / close tab |
| `Ctrl+Shift+Left/Right` | Move tab |
| `prefix u` | Go to a workspace, tab or agent |
| `Ctrl+Shift+[` / `]` | Previous / next workspace (tmux: session) |
| `Ctrl+Shift+Up/Down` | Move workspace in the sidebar (herdr) |
| `prefix Shift+n` / `Shift+w` | New / rename workspace (herdr) |
| `prefix b` | Toggle the sidebar (herdr) |
| `prefix Shift+o` | Go to the agent of the last notification (herdr) |

## herdr and tmux: tools

| Key | Action |
| --- | --- |
| `prefix g` | lazygit |
| `prefix i` | IDE layout: agent left, nvim and shell right |
| `prefix o` | Open this directory in the file manager |
| `prefix d` | Detach. Come back with `togi` |
| `prefix t` | Switch between dark and light (herdr, macOS) |
| `prefix r` | Reload config |
| `prefix ?` | Built-in key list |

## nvim: review and git

Press `Space` and wait: which-key shows the next keys.

| Key | Action |
| --- | --- |
| `Space dm` | Review this branch, like a PR |
| `Space dv` | Diff view of all uncommitted changes |
| `:CodeDiff pr <n>` | Review GitHub PR number `n` |
| `Space dh` / `Space dH` | History of this file / of the repo |
| `]c` / `[c` | Next / previous hunk |
| `;h` | Pick a changed hunk |
| `Space gd` | Toggle the inline diff |
| `Space gh` / `Space gs` | Stage hunk / file (again: unstage) |
| `Space gb` / `Space gB` | Blame line / file |
| `Space go` | Open the file at the commit that changed this line |
| `;g` | lazygit |

## nvim: find

| Key | Action |
| --- | --- |
| `;f` / `;r` | Find files / text |
| `;;` | Last picker again |
| `\\` | Open buffers |
| `sf` | File explorer: `h` up, `q` close |
| `;e` / `Ctrl+J` | List diagnostics / go to the next one |
| `Space ud` | Show or hide diagnostics in the code (hidden at start) |
| `;n` | Notifications |

## nvim: code

| Key | Action |
| --- | --- |
| `gd` / `gD` | Go to definition / declaration |
| `gr` / `gI` / `gy` | References / implementation / type |
| `;c` | Who calls this function |
| `]]` / `[[` | Next / previous use of this word |
| `K` / `gK` | Hover / signature. In insert mode: `Ctrl+K` |
| `Space ca` / `Space cr` | Code action / rename symbol |
| `Space cR` | Rename file |
| `Space cl` | LSP info |
| `Space f` | Format |
| `Space us` | Spell check on or off (off at start) |

## nvim: edit, copy and windows

| Key | Action |
| --- | --- |
| `Space yf` / `Space yp` | Copy relative / absolute path with line, to paste in Claude |
| `Space cc` | Copy the selection as a markdown code block |
| `Space it` | Add a to-do to the harness inbox |
| `ss` / `sv` | Split down / right |
| `sh sj sk sl` | Focus split |
| `te` | New tab |
| `Tab` / `Shift+Tab` | Next / previous tab |
| `Space bd` | Close hidden buffers |

Files that an agent changes reload by themselves.

## Shell

| Key | Action |
| --- | --- |
| `togi` | Start or attach to the herdr session |
| `theme [dark/light]` | Switch between dark and light. No argument: toggle (macOS) |
| `fcd` | Pick a project directory and go to it |
| `z <dir>` / `zi` | Go to a frequent directory / pick one |
| `Ctrl+T` / `Ctrl+R` | Insert a file path / search the history |
| `todo <text>` | Add a to-do to the harness inbox |
| `oc` | opencode |
| `ll` / `la` / `l` | List files: long / hidden / short |
| `..` / `...` | Up one / two directories |

## Aliases: git

| Key | Action |
| --- | --- |
| `gst` / `glog` | Status / log graph |
| `gco` / `gcm` | Checkout / commit with a message |
| `gp` / `gpl` | Push / pull |

## Aliases: kubectl

| Key | Action |
| --- | --- |
| `k` | `kubectl` |
| `kgp` / `kgs` / `kgd` / `kga` | Get pods / services / deployments / all |
| `kl` / `klf` | Logs / follow logs |
| `kdesc` | Describe |
| `kctx` / `kns` | Switch context / namespace |
| `kaf` / `kdf` | Apply / delete a file (changes the cluster) |

## Aliases: terraform, docker and cloud

| Key | Action |
| --- | --- |
| `tf` / `tfi` / `tfp` | `terraform` / init / plan |
| `tfa` / `tfd` | Apply / destroy (changes resources) |
| `dc` / `dex` | `docker compose` / exec interactively |
| `dps` / `dpsa` / `di` | Containers / also stopped ones / images |
| `azl` / `azal` / `azas` | Azure: log in / list accounts / set account |
| `awsp <profile>` | AWS CLI with a profile |

## Ghostty

| Key | Action |
| --- | --- |
| `Ctrl+V` | Paste a clipboard screenshot into Claude Code |
| `Ctrl+Shift+V` | Paste text |
| `Cmd+T` / `Cmd+N` | New tab / window |
| `Cmd+Shift+P` | Command palette |
| `Cmd+Shift+,` | Reload config |
| Left `Option` | Alt, for herdr, tmux and nvim |
