#!/usr/bin/env zsh
# Tests for dot_zshrc.d/worktrunk.zsh: _wt_repos finds the repos of ~/projects and client folders; wtprune.
# Run: zsh tests/worktrunk.test.zsh
emulate -L zsh
setopt err_return

here=${0:A:h}
fragment=$here/../dot_zshrc.d/worktrunk.zsh
tmp=$(mktemp -d)
trap 'rm -rf $tmp' EXIT

# A stub wt, so the fragment does not return early and its shell init is empty.
mkdir -p $tmp/bin
print '#!/bin/sh' > $tmp/bin/wt && chmod +x $tmp/bin/wt

p=$tmp/home/projects
mkdir -p $p/ai-harness-config/.git $p/journal/.git \
  $p/acme/repo-a/.git $p/acme/repo-b/.git $p/personal/hobby/.git $p/other/thing/.git
print '# overlay' > $p/acme/AGENTS.md

fail=0
check() { # check <name> <expected> <actual>
  if [[ $2 == $3 ]]; then print "ok   $1"; else print "FAIL $1\n  want: $2\n  got:  $3"; fail=1; fi
}

got=$(HOME=$tmp/home PATH=$tmp/bin:$PATH zsh -fc "source $fragment; _wt_repos" | sed "s|$p/||" | sort | tr '\n' ' ')
check "repos of ~/projects and client folders" "acme/repo-a acme/repo-b ai-harness-config journal " "$got"

got=$(HOME=$tmp/home PATH=$tmp/bin:$PATH zsh -fc "WT_ROOTS=($p/personal); source $fragment; _wt_repos" | sed "s|$p/||")
check "a preset WT_ROOTS wins" "personal/hobby" "$got"

# wtj and wtd: a stub fzf picks the first line; a stub review records its argument.
mkdir -p $p/acme/.worktrees/repo-a/feat
cat > $tmp/bin/fzf <<'STUB'
#!/bin/sh
head -1
STUB
print "#!/bin/sh\necho \"\$1\" > $tmp/review.args" > $tmp/bin/review
chmod +x $tmp/bin/fzf $tmp/bin/review
# A stub git that lists one worktree for each repo.
cat > $tmp/bin/git <<STUB
#!/bin/sh
case "\$*" in
  *"worktree list --porcelain"*) echo "worktree $p/acme/.worktrees/repo-a/feat";;
  "rev-parse --show-toplevel") echo "$p/acme/repo-a";;
esac
STUB
chmod +x $tmp/bin/git

got=$(HOME=$tmp/home PATH=$tmp/bin:$PATH zsh -fc "source $fragment; wtj; pwd")
check "wtj goes to the picked worktree" "${p:A}/acme/.worktrees/repo-a/feat" "${got:A}"

HOME=$tmp/home PATH=$tmp/bin:$PATH zsh -fc "source $fragment; wtd" >/dev/null 2>&1
check "wtd passes the picked worktree to review" "$p/acme/.worktrees/repo-a/feat" "$(cat $tmp/review.args 2>/dev/null)"

got=$(HOME=$tmp/home PATH=$tmp/bin:$PATH zsh -fc "source $fragment; alias wts wtl" | tr '\n' ' ')
check "wts and wtl are short for wt switch and wt list" "wts='wt switch' wtl='wt list' " "$got"

# wtm switches to the default branch, then goes to the repo root.
print "#!/bin/sh\necho \"\$*\" > $tmp/wtm-args" > $tmp/bin/wt
got=$(HOME=$tmp/home PATH=$tmp/bin:$PATH zsh -fc "source $fragment; wtm; pwd")
check "wtm switches to the default branch" "switch ^" "$(cat $tmp/wtm-args 2>/dev/null)"
check "wtm goes to the repo root" "${p:A}/acme/repo-a" "${got:A}"

# wtprune calls harness cleanup with its arguments when harness is installed.
mkdir -p $tmp/hbin
print "#!/bin/sh\necho \"harness \$*\" > $tmp/harness-args" > $tmp/hbin/harness && chmod +x $tmp/hbin/harness
HOME=$tmp/home PATH=$tmp/hbin:$tmp/bin:$PATH zsh -fc "source $fragment; wtprune --dry-run" >/dev/null 2>&1
check "wtprune calls harness cleanup" "harness cleanup --dry-run" "$(cat $tmp/harness-args 2>/dev/null)"

# Without harness, wtprune runs wt in each repo.
print "#!/bin/sh\necho \"wt \$*\" >> $tmp/wt-args" > $tmp/bin/wt
HOME=$tmp/home PATH=$tmp/bin:/usr/bin:/bin zsh -fc "source $fragment; wtprune" >/dev/null 2>&1
check "wtprune without harness falls back to wt" "4" "$(grep -c 'step prune' $tmp/wt-args 2>/dev/null)"

(( fail == 0 )) && print "all tests passed"
exit $fail
