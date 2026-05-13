# shellcheck shell=bash
# Sourced fragment: point readline at the copy of .inputrc in this checkout.

_inputrc_defaults_root() {
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd
}

if [ -f "$(_inputrc_defaults_root)/.inputrc" ]; then
    export INPUTRC="$(_inputrc_defaults_root)/.inputrc"
fi

unset -f _inputrc_defaults_root
