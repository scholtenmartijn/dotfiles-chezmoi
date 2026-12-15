#!/usr/bin/env zsh
# Tests for dot_config/keys/keys.md: each shell helper, alias and described nvim key is in the cheatsheet.
# Not herdr and tmux keys: the sheet groups those (`prefix h j k l`).
# Run: zsh tests/keys.test.zsh [sheet]
emulate -L zsh

root=${0:A:h}/..
sheet=${1:-$root/dot_config/keys/keys.md}
nvim=$root/dot_config/nvim/lua/martijn

# The text of each `code span` in the sheet.
spans=(${(f)"$(grep -oE '`[^`]+`' $sheet | tr -d '`')"})

# Helpers without a leading _, and aliases. grep, pbcopy and pbpaste only replace a standard command.
helpers=(${(f)"$(grep -hoE '^(function )?[a-z][a-z0-9-]*(\(\)| \{)' $root/dot_zshrc.d/*.zsh | sed -E 's/^function //; s/(\(\)| \{)$//')"})
# Not named aliases: that is a special zsh parameter.
shell_aliases=(${(f)"$(grep -hE '^ *alias ' $root/dot_zshrc.tmpl $root/dot_zshrc.d/*.zsh | grep -oE ' [a-zA-Z.]+=' | tr -d ' =' | grep -vxE 'grep|pbcopy|pbpaste')"})

# nvim keys with a desc, written as in the sheet: <leader>x is "Space x", <c-k> is "Ctrl+K".
nvim_keys=(${(f)"$(perl -0777 -ne '
  s/^\s*--.*$//mg;
  my @k = /\{\s*"((?:[^"\\]|\\.)+)",\s*(?:function|Snacks|vim\.|"<cmd>)/g;
  for (split /^(?=keymap\.set)/m) { push @k, $1 if /desc = / && /^keymap\.set\("\w", "([^"]+)"/; }
  for (@k) { s/\\\\/\\/g; s/<leader>/Space /i; s/<c-(\w)>/"Ctrl+" . uc $1/ie; print "$_\n"; }
' $nvim/config/keymaps.lua $nvim/plugins/keymaps.lua)"})

fail=0
check() { # check <what> <name>...
  local what=$1 n; local -a missing; shift
  (( $# )) || { print "FAIL $what: found none in the config, so the search is broken"; fail=1; return; }
  for n in "$@"; do
    # A span can have arguments after the name: `wts [branch]`.
    (( ${spans[(Ie)$n]} )) || [[ -n ${(M)spans:#${(b)n} *} ]] || missing+=("$n")
  done
  if (( $#missing )); then print -r -- "FAIL $what not in the sheet: ${(j:, :)missing}"; fail=1
  else print "ok   all $# $what are in the sheet"; fi
}

check "shell helpers" $helpers
check "aliases" $shell_aliases
check "nvim keys" $nvim_keys

(( fail == 0 )) && print "all tests passed"
exit $fail
