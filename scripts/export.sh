#!/usr/bin/env bash
set -euo pipefail
# chromiumos
here="$(cd "$(dirname "$0")" && pwd)"
patches="$here/../patches"
chromiumos="$here/../../chromiumos"
export OUT="$patches"
rm -rf "$OUT"
mkdir -p "$OUT"
cd "$chromiumos"
repo forall -c 'up=$(git rev-parse --abbrev-ref "@{upstream}" 2>/dev/null) || exit 0
[ "$(git rev-list --count "$up..HEAD")" -gt 0 ] || exit 0
git format-patch -q --zero-commit -o "$OUT/$REPO_PATH" "$up..HEAD"'
repo manifest -o "$here/../manifest.xml"
cros workon --board=amd64-generic list > "$here/../workon.txt"

# chromium
chromium="$here/../../chromium"
base="$(cat "$here/../chromium-base.txt")"
rm -rf "$here/../patches-chromium"
mkdir -p "$here/../patches-chromium"
git -C "$chromium/src" format-patch \
    -q --zero-commit \
    -o "$here/../patches-chromium" \
    "$base..HEAD"
cp "$chromium/.gclient" "$here/../gclient.txt"
cp "$chromium/src/out_amd64-generic/Release/args.gn" \
    "$here/chromium-args.gn" 2>/dev/null || true