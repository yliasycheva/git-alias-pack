#!/usr/bin/env bash
# alias-list.sh - print every alias from a .gitconfig as a two column table.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GITCONFIG="${1:-${SCRIPT_DIR}/../.gitconfig}"

usage() {
    printf 'usage: alias-list.sh [path-to-gitconfig]\n'
}

case "${1:-}" in
    -h|--help)
        usage
        exit 0
        ;;
esac

if [ ! -f "$GITCONFIG" ]; then
    printf 'alias-list: no gitconfig at %s\n' "$GITCONFIG" >&2
    exit 2
fi

printf '%-10s %s\n' "alias" "command"
printf '%-10s %s\n' "-----" "-------"
awk '
    /^\[alias\]/ { inside = 1; next }
    /^\[/ { inside = 0 }
    inside && /^[[:space:]]*[a-z]/ {
        name = $1
        line = $0
        sub(/^[[:space:]]*[a-z]+[[:space:]]*=[[:space:]]*/, "", line)
        printf "%-10s %s\n", name, line
    }
' "$GITCONFIG"
