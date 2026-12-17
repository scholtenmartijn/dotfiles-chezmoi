#!/usr/bin/env zsh
# Test for the theme command and the theme files. osascript is a stub: the test does not change the appearance.
# Run: zsh tests/theme.test.zsh
emulate -L zsh
repo=${0:A:h:h}
tmp=$(mktemp -d)
trap 'rm -rf $tmp' EXIT
print -r -- '#!/bin/sh
echo "$2" >"$OUT"' >$tmp/osascript
print -r -- '#!/bin/sh
echo "${FAKE_OS:-Darwin}"' >$tmp/uname
chmod +x $tmp/*
export OUT=$tmp/out
fail=0
check() { if [[ $2 == $3 ]] { print "ok   $1" } else { print "FAIL $1: got '$2', want '$3'"; fail=1 } }
run() { rm -f $OUT; PATH=$tmp:$PATH sh $repo/dot_local/bin/executable_theme "$@" 2>/dev/null; rc=$?; got=$(cat $OUT 2>/dev/null) }

run; check "no argument toggles" "${got##* to }" "not dark mode"
run dark; check "dark" "${got##* to }" "true"
run light; check "light" "${got##* to }" "false"
run blue; check "unknown value: usage, no change" "$rc$got" "2"
FAKE_OS=Linux run; check "not on Linux" "$rc$got" "1"

# A color that is only in one theme would keep its old value after a switch.
keys_of() { sed -nE 's/^(palette = [0-9]+|[a-z-]+) ?=.*/\1/p' "$repo/dot_config/ghostty/themes/$1" | sort }
check "both themes set the same colors" "$(keys_of 'Solarized Light - Vivid')" "$(keys_of 'Solarized Dark - Vivid')"
exit $fail
