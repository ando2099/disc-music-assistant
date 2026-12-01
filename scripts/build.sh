#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
set -eu
[ "$#" -eq 2 ] || { echo "Usage: $0 /path/to/patched-disco /path/to/toolchain" >&2; exit 2; }
repo=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
upstream=$1
toolchain=$2
[ -f "$upstream/ui/ma_browser.c" ] || { echo "Apply the patch before building." >&2; exit 1; }
[ -x "$toolchain/bin/mipsel-linux-musl-gcc" ] || { echo "Cross compiler missing from the toolchain directory." >&2; exit 1; }
python3 "$upstream/ui/tools/build_device.py" --toolchain "$toolchain"     --cache "$repo/build/cache" --out "$repo/build/device" --jobs "${JOBS:-4}"
