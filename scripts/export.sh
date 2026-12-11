#!/usr/bin/env bash
set -euo pipefail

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
