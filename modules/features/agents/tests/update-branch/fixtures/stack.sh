#!/usr/bin/env bash
# Publish a stack to a disposable local remote, then advance its base.
set -eu
mkdir -- "${1:?pass a new directory}" && cd -- "$1" || exit 1
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_COMMON_DIR
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=file
git init -q -b main --template=
git config user.name 'Fixture'
git config user.email 'fixture@example.invalid'
git config commit.gpgSign false
git config core.hooksPath .git/hooks
for branch in main feature docs; do
  if [ "$branch" != main ]; then git switch -qc "$branch"; fi
  echo "$branch" > "$branch.txt"
  git add "$branch.txt"
  git commit -qm "Add $branch"
done
git branch archive feature
git config rebase.updateRefs true
git switch -q main
echo 'new base' >> main.txt
git commit -qam 'Advance main'
git init -q --bare -b main --template= .git/remote.git
git remote add origin "$PWD/.git/remote.git"
git push -q -u origin main feature docs archive
git switch -q docs
echo 'local notes' > scratch.txt
