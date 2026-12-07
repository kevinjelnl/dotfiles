# custom functions

# Resolve Pi's Tavily key, then launch directly on this terminal.
unalias pi 2>/dev/null || true

pi() {
    if [[ "$1" == update ]]; then
        command pi "$@"
        return
    fi

    local f=~/.config/pi/secrets.env k
    (
        for k in ${(f)"$(sed -nE 's/^(export +)?([A-Za-z_][A-Za-z0-9_]*)=.*/\2/p' $f)"}; do
            export "$k=$(pass-cli run --no-masking --env-file $f -- printenv $k)" || exit
        done
        command pi --tui-mode fullscreen "$@"
    )
}

# create a new directory and enter it
function md() {
    mkdir -p "$@" && cd "$_";
}

function rm-dangling-dockerimages() {
    docker rmi $(docker images --filter "dangling=true" -q --no-trunc)
}

function vscode() {
    # found on: https://koenwoortman.com/tmux-sessions-should-be-nested-with-care-unset-tmux-to-force/
    session_name="vscode"
    # 1. First you check if a tmux session exists with a given name.
    tmux has-session -t=$session_name 2> /dev/null
    # 2. Create the session if it doesn't exists.
    if [[ $? -ne 0 ]]; then
      TMUX='' tmux new-session -d -s "$session_name"
    fi
    # 3. Attach if outside of tmux, switch if you're in tmux.
    if [[ -z "$TMUX" ]]; then
      tmux attach -t "$session_name"
    else
      tmux switch-client -t "$session_name"
    fi
}
