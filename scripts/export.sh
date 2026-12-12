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
repo forall -c 'if [ "$(git rev-list --count "$REPO_LREV..HEAD")" -gt 0 ]; then
  git format-patch -q --zero-commit -o "$OUT/$REPO_PATH" "$REPO_LREV..HEAD"
fi'
repo manifest -o "$here/../manifest.xml"
cros workon --board=amd64-generic list > "$here/../workon.txt"

# chromium
chromium="$here/../chromium"
base="$(cat "$here/chromium-base.txt")"
rm -rf "$here/chromium-patches"; mkdir -p "$here/chromium-patches"
git -C "$chromium/src" format-patch -q --zero-commit -o "$here/chromium-patches" "refs/tags/$base..HEAD"
cp "$chromium/.gclient" "$here/gclient.txt"
cp "$chromium/src/out_amd64-generic/Release/args.gn" "$here/chromium-args.gn" 2>/dev/null || true
