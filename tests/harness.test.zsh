#!/usr/bin/env zsh
# Tests for the harness todo capture: the zsh `todo` alias and the Neovim prompt module.
# Run: zsh tests/harness.test.zsh
emulate -L zsh

here=${0:A:h}
fragment=$here/../dot_zshrc.d/harness.zsh
nvimdir=$here/../dot_config/nvim
tmp=$(mktemp -d)
trap 'rm -rf $tmp' EXIT

# A stub harness that records its arguments, one per line.
mkdir -p $tmp/bin
cat > $tmp/bin/harness <<EOF
#!/bin/sh
for a in "\$@"; do printf '%s\n' "\$a"; done > $tmp/args
echo "inbox acme: 1 open"
EOF
chmod +x $tmp/bin/harness

fail=0
check() { # check <name> <expected> <actual>
  if [[ $2 == $3 ]]; then print "ok   $1"; else print "FAIL $1\n  want: $2\n  got:  $3"; fail=1; fi
}

# A script, not -c: zsh expands an alias only on a line after the line that defines it.
print "source $fragment\ntodo call Bob about quota? *now*" > $tmp/s1.zsh
PATH=$tmp/bin:$PATH zsh -f $tmp/s1.zsh >/dev/null 2>&1
check "todo passes glob characters as text" "todo call Bob about quota? *now*" "$(tr '\n' ' ' < $tmp/args | sed 's/ $//')"

rm -f $tmp/args
print "source $fragment\ntodo" > $tmp/s2.zsh
PATH=$tmp/bin:$PATH zsh -f $tmp/s2.zsh >/dev/null 2>&1
check "todo without text still calls harness (it prints the usage error)" "todo" "$(cat $tmp/args 2>/dev/null)"

if (( $+commands[nvim] )); then
  rm -f $tmp/args
  PATH=$tmp/bin:$PATH nvim --headless -u NONE --cmd "set rtp+=$nvimdir" \
    -c "lua require('martijn.config.harness').todo('fix the \"flaky\" test')" -c "qa!" >/dev/null 2>&1
  check "nvim todo calls harness with one text argument" "todo|fix the \"flaky\" test" "$(paste -sd'|' $tmp/args 2>/dev/null)"

  rm -f $tmp/args
  PATH=$tmp/bin:$PATH nvim --headless -u NONE --cmd "set rtp+=$nvimdir" \
    -c "lua require('martijn.config.harness').todo('   ')" -c "qa!" >/dev/null 2>&1
  check "nvim todo ignores empty text" "absent" "$([[ -e $tmp/args ]] && print present || print absent)"
else
  print "skip nvim tests: nvim not installed"
fi

(( fail == 0 )) && print "all tests passed"
exit $fail
