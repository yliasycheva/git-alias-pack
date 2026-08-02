#!/usr/bin/env bash
# Smoke checks for the alias pack. Runs offline, writes only to a temp dir.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0
FAIL=0

ok() {
    PASS=$((PASS + 1))
    printf 'ok   %s\n' "$1"
}

bad() {
    FAIL=$((FAIL + 1))
    printf 'FAIL %s\n' "$1"
}

assert_eq() {
    if [ "$2" = "$3" ]; then
        ok "$1"
    else
        bad "$1 (want '$2', got '$3')"
    fi
}

check_syntax() {
    local file
    for file in "$ROOT"/bin/*.sh "$ROOT"/tests/*.sh; do
        if bash -n "$file"; then
            ok "syntax ${file#"$ROOT"/}"
        else
            bad "syntax ${file#"$ROOT"/}"
        fi
    done
}

check_aliases() {
    local listing
    listing="$("$ROOT"/bin/alias-list.sh)"
    case "$listing" in
        *"st "*) ok "alias st is listed" ;;
        *) bad "alias st is listed" ;;
    esac
    case "$listing" in
        *"pf "*force-with-lease*) ok "alias pf uses lease" ;;
        *) bad "alias pf uses lease" ;;
    esac
    case "$listing" in
        *"--force "*|*" -f "*) bad "no plain force alias" ;;
        *) ok "no plain force alias" ;;
    esac
}

check_guard() {
    local dir code
    dir="$(mktemp -d)"
    git -C "$dir" init -q -b main
    code=0
    ( cd "$dir" && "$ROOT"/bin/git-guard.sh -- --force origin main ) || code=$?
    assert_eq "guard blocks force on main" "1" "$code"
    code=0
    ( cd "$dir" && "$ROOT"/bin/git-guard.sh -- --force-with-lease origin main ) || code=$?
    assert_eq "guard allows lease push" "0" "$code"
    rm -rf "$dir"
}

check_syntax
check_aliases
check_guard

printf '%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
