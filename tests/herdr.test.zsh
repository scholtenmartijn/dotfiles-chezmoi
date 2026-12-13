#!/usr/bin/env zsh
# Test for dot_zshrc.d/herdr.zsh: `togi` opens the togisumasu session, and the fragment needs herdr.
# Run: zsh tests/herdr.test.zsh
emulate -L zsh

here=${0:A:h}
fragment=$here/../dot_zshrc.d/herdr.zsh
tmp=$(mktemp -d)
trap 'rm -rf $tmp' EXIT

# A stub herdr that prints its arguments on one line.
mkdir -p $tmp/bin $tmp/empty
print '#!/bin/sh\necho "$@"' > $tmp/bin/herdr && chmod +x $tmp/bin/herdr

fail=0
check() { # check <name> <expected> <actual>
  if [[ $2 == $3 ]]; then print "ok   $1"; else print "FAIL $1\n  want: $2\n  got:  $3"; fail=1; fi
}

got=$(PATH=$tmp/bin:/usr/bin:/bin zsh -fc "source $fragment; togi")
check "togi opens the togisumasu session" "--session togisumasu" "$got"

got=$(PATH=$tmp/bin:/usr/bin:/bin zsh -fc "source $fragment; togi --remote box")
check "togi passes extra arguments" "--session togisumasu --remote box" "$got"

got=$(PATH=$tmp/empty:/usr/bin:/bin zsh -fc "source $fragment; (( \$+functions[togi] )) && print defined || print absent")
check "no togi without herdr" "absent" "$got"

(( fail == 0 )) && print "all tests passed"
exit $fail
