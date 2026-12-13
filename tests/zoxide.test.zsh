#!/usr/bin/env zsh
# Test for dot_zshrc.d/zoxide.zsh: it loads the zoxide init only when zoxide is installed.
# Run: zsh tests/zoxide.test.zsh
emulate -L zsh

here=${0:A:h}
fragment=$here/../dot_zshrc.d/zoxide.zsh
tmp=$(mktemp -d)
trap 'rm -rf $tmp' EXIT

# A stub zoxide whose init defines a marker function.
mkdir -p $tmp/bin $tmp/empty
print '#!/bin/sh\necho "z() { echo stub-z; }"' > $tmp/bin/zoxide && chmod +x $tmp/bin/zoxide

fail=0
check() { # check <name> <expected> <actual>
  if [[ $2 == $3 ]]; then print "ok   $1"; else print "FAIL $1\n  want: $2\n  got:  $3"; fail=1; fi
}

got=$(PATH=$tmp/bin:/usr/bin:/bin zsh -fc "source $fragment; z")
check "init runs when zoxide is installed" "stub-z" "$got"

got=$(PATH=$tmp/empty:/usr/bin:/bin zsh -fc "source $fragment; (( \$+functions[z] )) && print defined || print absent")
check "no init without zoxide" "absent" "$got"

(( fail == 0 )) && print "all tests passed"
exit $fail
