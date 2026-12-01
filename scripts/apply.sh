#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
set -eu
[ "$#" -eq 1 ] || { echo "Usage: $0 /path/to/upstream-disco" >&2; exit 2; }
repo=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
upstream=$1
expected=797b81280a406c9fc6b0b637bc86178846f71171
actual=$(git -C "$upstream" rev-parse HEAD)
[ "$actual" = "$expected" ] || { echo "Expected Disco v3.7.2 at $expected" >&2; exit 1; }
[ -z "$(git -C "$upstream" status --porcelain --untracked-files=no)" ] ||
    { echo "Use a clean upstream checkout." >&2; exit 1; }
patch="$repo/patches/disco-3.7.2-music-assistant.patch"
git -C "$upstream" apply --check --index "$patch"
git -C "$upstream" apply --index "$patch"
