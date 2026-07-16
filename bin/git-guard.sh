#!/usr/bin/env bash
# git-guard.sh - refuse a plain --force push on protected branches.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${GIT_GUARD_CONFIG:-${SCRIPT_DIR}/../config/aliases.yml}"
DEFAULT_PROTECTED="main release"

usage() {
    cat <<'EOF'
usage: git-guard.sh [--config FILE] [--print-branches] -- <git push args>

Exit codes:
  0  push allowed
  1  push blocked
  2  bad usage or unreadable config
EOF
}

config_path() {
    printf '%s\n' "$CONFIG_FILE"
}

protected_list() {
    if [ ! -f "$(config_path)" ]; then
        printf '%s\n' "$DEFAULT_PROTECTED"
        return 0
    fi
    awk '
        /^guard:/ { flag = 1; next }
        /^[a-z]/ { flag = 0 }
        flag && /^[[:space:]]*-[[:space:]]/ {
            sub(/^[[:space:]]*-[[:space:]]*/, "")
            printf "%s ", $0
        }
    ' "$(config_path)"
    printf '\n'
}

is_protected() {
    local branch="$1" item
    for item in $(protected_list); do
        if [ "$item" = "$branch" ]; then
            return 0
        fi
    done
    return 1
}

has_plain_force() {
    local arg
    for arg in "$@"; do
        case "$arg" in
            --force|-f) return 0 ;;
            --force-with-lease|--force-with-lease=*) return 1 ;;
        esac
    done
    return 1
}

current_branch() {
    git rev-parse --abbrev-ref HEAD 2>/dev/null || printf 'unknown\n'
}

main() {
    local -a push_args=()
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --config)
                if [ "$#" -lt 2 ]; then
                    usage >&2
                    return 2
                fi
                CONFIG_FILE="$2"
                shift 2
                ;;
            --print-branches)
                protected_list
                return 0
                ;;
            -h|--help)
                usage
                return 0
                ;;
            --)
                shift
                push_args=("$@")
                break
                ;;
            *)
                push_args+=("$1")
                shift
                ;;
        esac
    done

    local branch
    branch="$(current_branch)"
    if [ "${#push_args[@]}" -gt 0 ] && has_plain_force "${push_args[@]}"; then
        if is_protected "$branch"; then
            printf 'git-guard: refusing --force on protected branch %s\n' "$branch" >&2
            printf 'git-guard: fetch first, then use --force-with-lease or a new branch\n' >&2
            return 1
        fi
        printf 'git-guard: warning: --force on unprotected branch %s\n' "$branch" >&2
    fi
    return 0
}

main "$@"
