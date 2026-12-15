# worktrunk (installed by run_once_install-worktrunk.sh)
command -v wt >/dev/null || return
eval "$(wt config shell init zsh)"

alias wts='wt switch' wtl='wt list'

# Repo parent folders to scan: ~/projects and each client folder (a folder with an AGENTS.md overlay).
# Set WT_ROOTS before this file to override.
(( ${+WT_ROOTS} )) || WT_ROOTS=(~/projects ~/projects/*/AGENTS.md(N:h))

_wt_repos() { local d; for d in $^WT_ROOTS/*(N/); [[ -d $d/.git ]] && print -r -- $d; }

# List worktrees of all repos.
wta() { local r; for r in $(_wt_repos); do print "== ${r:t}"; (cd $r && wt list); done; }

# Worktrees (paths below .worktrees/) of all repos, one per line.
_wt_list() { local r; for r in $(_wt_repos); do git -C $r worktree list --porcelain | awk '/^worktree /{print $2}'; done | grep '/\.worktrees/'; }

# Pick a worktree in any repo with fzf, then cd to it.
wtj() {
  local p
  p=$(_wt_list | fzf --preview 'git -C {} status -sb; echo; git -C {} log --oneline -5; echo; git -C {} diff --stat') || return
  cd "$p"
}

# Go to the root of the main checkout. ^ is the default branch; wt alone keeps the current subfolder.
wtm() { wt switch '^' && cd "$(git rev-parse --show-toplevel)"; }

# Pick a worktree with fzf, then review its branch in nvim CodeDiff (the PR "Files changed" view).
# The preview shows the files that changed since the branch left the default branch.
wtd() {
  local p
  p=$(_wt_list | fzf --preview '
      d=$(git -C {} rev-parse --abbrev-ref origin/HEAD 2>/dev/null || echo origin/main)
      b=$(git -C {} merge-base "$d" HEAD 2>/dev/null)
      git -C {} log --oneline -1; echo "since $d"; echo
      [ -n "$b" ] && git -C {} diff --stat "$b"') || return
  review "$p"
}

# Remove merged worktrees and branches in all repos. harness cleanup also archives finished runs.
wtprune() {
  if (( $+commands[harness] )); then harness cleanup "$@"; return; fi
  local r
  for r in $(_wt_repos); do
    print "== ${r:t}"
    git -C $r fetch --prune --quiet
    (cd $r && wt step prune)
  done
}
