# togisumasu (研ぎ澄ます, to sharpen one's tools): the named herdr session for daily work.
# `togi` starts the session, or attaches to it when it runs. Detach with prefix+d.
command -v herdr >/dev/null || return
togi() { herdr --session togisumasu "$@"; }
