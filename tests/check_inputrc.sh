#!/usr/bin/env bash
# Validate the readline fragment and the JSON profile catalogue.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
INPUTRC="${REPO_DIR}/.inputrc"
PROFILES="${REPO_DIR}/config/profiles.json"

failures=0

fail() {
    printf 'not ok - %s\n' "$*" >&2
    failures=$((failures + 1))
}

ok() {
    printf 'ok - %s\n' "$*"
}

check_files() {
    local path
    for path in "$INPUTRC" "$PROFILES"; do
        if [ -f "$path" ]; then
            ok "found ${path#"$REPO_DIR"/}"
        else
            fail "missing ${path#"$REPO_DIR"/}"
        fi
    done
}

binding_commands() {
    sed -n 's/^"[^"]*":[[:space:]]*\([a-z-]*\)$/\1/p' "$INPUTRC"
}

check_duplicates() {
    local dupes
    dupes="$(grep -oE '^"[^"]+"' "$INPUTRC" | sort | uniq -d || true)"
    if [ -z "$dupes" ]; then
        ok "key sequences are unique"
    else
        fail "duplicate key sequences: $(printf '%s ' $dupes)"
    fi
}

check_commands() {
    local known=" history-search-backward history-search-forward reverse-search-history forward-search-history beginning-of-line end-of-line unix-word-rubout copy-region-as-kill transpose-chars re-read-init-file "
    local cmd
    local bad=0
    while IFS= read -r cmd; do
        if [ -z "$cmd" ]; then
            continue
        fi
        case "$known" in
            *" $cmd "*) ;;
            *)
                fail "unknown readline command: $cmd"
                bad=1
                ;;
        esac
    done < <(binding_commands)
    if [ "$bad" -eq 0 ]; then
        ok "all bound commands are known names"
    fi
}

check_modes() {
    if grep -q '^set editing-mode ' "$INPUTRC"; then
        ok "editing mode is declared"
    else
        fail "editing mode is not declared"
    fi
}

check_profiles() {
    if python3 - "$PROFILES" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)

profiles = data["profiles"]
assert len(profiles) >= 2, "need at least two profiles"
for profile in profiles:
    assert profile["name"], "profile needs a name"
    assert profile["bindings"], "profile needs bindings"
PY
    then
        ok "profile catalogue parses"
    else
        fail "profile catalogue is invalid"
    fi
}

check_files
check_duplicates
check_commands
check_modes
check_profiles

if [ "$failures" -ne 0 ]; then
    printf '%d check(s) failed\n' "$failures" >&2
    exit 1
fi

printf 'all checks passed\n'
