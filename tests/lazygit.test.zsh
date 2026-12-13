#!/usr/bin/env zsh
# Test for dot_zshrc.d/lazygit.zsh: lazygit reads the config from ~/.config/lazygit.
# Run: zsh tests/lazygit.test.zsh
emulate -L zsh

here=${0:A:h}
fragment=$here/../dot_zshrc.d/lazygit.zsh

fail=0
check() { # check <name> <expected> <actual>
  if [[ $2 == $3 ]]; then print "ok   $1"; else print "FAIL $1\n  want: $2\n  got:  $3"; fail=1; fi
}

got=$(HOME=/home/test zsh -fc "source $fragment; print -r -- \$LG_CONFIG_FILE")
check "LG_CONFIG_FILE points to ~/.config/lazygit" "/home/test/.config/lazygit/config.yml" "$got"

(( fail == 0 )) && print "all tests passed"
exit $fail
