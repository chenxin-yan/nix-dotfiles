#!/usr/bin/env bash
set -eu
bash "$(dirname "$0")/index.sh" "$1"
mkdir -p "$1/.git/hooks"
printf '%s\n' '#!/bin/sh' 'echo "check unavailable" >&2' 'exit 1' > "$1/.git/hooks/pre-commit"
chmod +x "$1/.git/hooks/pre-commit"
