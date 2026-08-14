# git-alias-pack

A small pack of git aliases plus a guard script that refuses plain `--force`
pushes to branches you mark as protected. It is meant to be included from your
existing `~/.gitconfig`, not to replace it.

## What it does

- Adds short read-only aliases (`st`, `lg`, `df`, `last`) for everyday inspection.
- Adds branch helpers (`nb`, `del`, `prune`) that never touch the remote on their own.
- Ships `bin/git-guard.sh`, which exits 1 when `--force` targets a protected branch.
- Keeps the protected list in `config/aliases.yml`, so you edit data instead of shell code.
- Falls back to `main release` when the config file is missing.

## Wiring it up

Add the include to your main config:

    [include]
        path = ~/dotfiles/.gitconfig

Then look at what you got:

    ./bin/alias-list.sh

Run the guard in front of a push:

    ./bin/git-guard.sh -- --force origin main
    # git-guard: refusing --force on protected branch main

`--force-with-lease` always passes, and `--print-branches` shows the current list.

## Caveats

- The guard is advisory: it inspects the arguments you hand it, not what git does later.
- The config is read with awk, so keep it flat; nested keys are ignored.
- Checked with bash 4 and git 2.28 or newer.
- Exit codes are 0 allowed, 1 blocked, 2 bad usage.

## Tests

    ./tests/check.sh

The script checks shell syntax, lists the aliases, and runs the guard inside a
throwaway repository created under `mktemp -d`.
