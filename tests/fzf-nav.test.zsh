#!/usr/bin/env zsh
# Test for dot_zshrc.d/fzf-nav.zsh: _fcd_dirs lists the repos at depth 1 and 2, and fcd goes to the pick.
# Run: zsh tests/fzf-nav.test.zsh
emulate -L zsh

here=${0:A:h}
fragment=$here/../dot_zshrc.d/fzf-nav.zsh
tmp=$(mktemp -d)
trap 'rm -rf $tmp' EXIT

p=$tmp/home/projects
mkdir -p $p/journal/.git $p/acme/repo-a/.git $p/acme/.worktrees/repo-a/feat/.git $p/notes $tmp/home/.config

# A stub fzf that picks the line that contains its query.
mkdir -p $tmp/bin
cat > $tmp/bin/fzf <<'STUB'
#!/bin/sh
q=""; for a in "$@"; do case $a in --query=*) q=${a#--query=};; esac; done
grep -- "$q" | head -1
STUB
chmod +x $tmp/bin/fzf

fail=0
check() { # check <name> <expected> <actual>
  if [[ $2 == $3 ]]; then print "ok   $1"; else print "FAIL $1\n  want: $2\n  got:  $3"; fail=1; fi
}

got=$(HOME=$tmp/home zsh -fc "source $fragment; _fcd_dirs" | sed "s|$tmp/home/||" | sort | tr '\n' ' ')
check "repos at depth 1 and 2 plus ~/.config" ".config projects/acme/repo-a projects/journal " "$got"

got=$(HOME=$tmp/home PATH=$tmp/bin:$PATH zsh -fc "source $fragment; fcd repo-a; pwd")
check "fcd goes to the picked repo" "${p:A}/acme/repo-a" "${got:A}"

got=$(HOME=$tmp/home zsh -fc "FCD_ROOTS=($p/acme); source $fragment; _fcd_dirs" | head -1)
check "a preset FCD_ROOTS wins" "$p/acme/repo-a" "$got"

got=$(HOME=$tmp/home PATH=$tmp/bin:$PATH zsh -fc "alias fcd=fzf-change-directory; source $fragment; fcd repo-a; pwd" 2>&1)
check "fcd works when fzf-zsh-plugin set an fcd alias" "${p:A}/acme/repo-a" "${got:A}"

(( fail == 0 )) && print "all tests passed"
exit $fail
