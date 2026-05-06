#!/usr/bin/env bash
# Install the managed .inputrc and wire it into the current shell.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MARKER="# managed by inputrc-defaults"
TARGET="${HOME}/.inputrc"
BASHRC="${HOME}/.bashrc"
dry_run=0

log() {
    printf '[inputrc-defaults] %s\n' "$*"
}

usage() {
    cat <<'EOF'
usage: install.sh [--dry-run] [--target PATH]

  --dry-run      print planned actions without touching the filesystem
  --target PATH  install the rc file somewhere other than ~/.inputrc
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --dry-run)
            dry_run=1
            ;;
        --target)
            shift
            if [ "$#" -eq 0 ]; then
                printf 'missing value for --target\n' >&2
                exit 2
            fi
            TARGET="$1"
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            printf 'unknown argument: %s\n' "$1" >&2
            usage >&2
            exit 2
            ;;
    esac
    shift
done

run() {
    if [ "$dry_run" -eq 1 ]; then
        printf 'would run: %s\n' "$*"
    else
        "$@"
    fi
}

install_rc() {
    local source_file="${REPO_DIR}/.inputrc"
    if [ ! -f "$source_file" ]; then
        printf 'missing %s\n' "$source_file" >&2
        exit 1
    fi
    if [ -f "$TARGET" ] && ! grep -q "$MARKER" "$TARGET"; then
        run cp -- "$TARGET" "${TARGET}.bak"
        log "backed up existing rc to ${TARGET}.bak"
    fi
    run mkdir -p -- "$(dirname -- "$TARGET")"
    run cp -- "$source_file" "$TARGET"
    log "installed ${TARGET}"
}

wire_bashrc() {
    if [ -f "$BASHRC" ] && grep -q "$MARKER" "$BASHRC"; then
        log "bashrc already wired"
        return 0
    fi
    if [ "$dry_run" -eq 1 ]; then
        printf 'would append marker block to %s\n' "$BASHRC"
        return 0
    fi
    printf '\n%s\nexport INPUTRC=%q\n' "$MARKER" "$TARGET" >> "$BASHRC"
    log "wired ${BASHRC}"
}

install_rc
wire_bashrc
log "done"
