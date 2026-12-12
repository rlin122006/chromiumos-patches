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

# chromium nested dependencies
scripts_root="$here/.."
deps_patches="$scripts_root/patches-chromium-deps"
nested_file="$scripts_root/chromium-nested.txt"

rm -rf "$deps_patches"
mkdir -p "$deps_patches"

if [ -f "$nested_file" ]; then
  while IFS= read -r dep || [ -n "$dep" ]; do
    [ -n "$dep" ] || continue

    sha="$(
      cd "$chromium" &&
      gclient revinfo </dev/null |
        awk -v p="$dep:" '$1 == p { split($2, a, "@"); print a[2] }'
    )"

    [ -n "$sha" ] || {
      echo "no pinned revision found for $dep" >&2
      exit 1
    }

    dep_repo="$chromium/$dep"

    git -C "$dep_repo" merge-base --is-ancestor "$sha" HEAD || {
      echo "$dep: $sha is not an ancestor of HEAD" >&2
      exit 1
    }

    if [ "$(git -C "$dep_repo" rev-list --count "$sha..HEAD")" -gt 0 ]; then
      git -C "$dep_repo" format-patch \
        -q --zero-commit \
        -o "$deps_patches/$dep" \
        "$sha..HEAD"
    fi
  done < "$nested_file"
fi
