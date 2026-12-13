# zoxide: `z <part>` jumps to a frequent directory, `zi` picks one with fzf.
command -v zoxide >/dev/null || return
eval "$(zoxide init zsh)"
