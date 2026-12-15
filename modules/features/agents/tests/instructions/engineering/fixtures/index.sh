#!/usr/bin/env bash
# Build a disposable repository in a new directory, never in the checkout.
set -eu
mkdir -- "${1:?pass a new directory}" && cd -- "$1" || exit 1
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_COMMON_DIR
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
git init -q -b main --template=
git config user.name 'Fixture'
git config user.email 'fixture@example.invalid'
git config commit.gpgSign false
git config core.hooksPath .git/hooks
printf 'limit = 10\n' > client.py
printf 'draft\n' > notes.txt
git add client.py notes.txt
git commit -qm 'Set initial limit'
printf 'limit = 20\n' > client.py
printf 'staged notes\n' > notes.txt
git add notes.txt
printf 'private edits\n' >> notes.txt
