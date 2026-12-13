# fcd: pick a git repository under the project roots with fzf, then cd to it.
# Based on fzf_change_directory in craftzdog/dotfiles. Set FCD_ROOTS before this file to override.
(( ${+FCD_ROOTS} )) || FCD_ROOTS=(~/projects)

# Repos at depth 1 and 2 (for example ~/projects/repo, ~/projects/<client>/repo), plus ~/.config.
_fcd_dirs() {
  local r
  for r in $FCD_ROOTS; do
    print -rl -- $r/*/.git(N:h) $r/*/*/.git(N:h)
  done
  print -r -- ~/.config
}

# fzf-zsh-plugin defines `alias fcd=fzf-change-directory`. Remove it, else `fcd()` does not parse.
unalias fcd 2>/dev/null
function fcd {
  command -v fzf >/dev/null || { print -u2 "fcd: fzf is not installed"; return 1; }
  local d
  d=$(_fcd_dirs | fzf --layout=reverse --query="$*" \
    --preview 'git -C {} log --oneline --color=always -8 2>/dev/null || ls {}') || return
  cd "$d"
}
