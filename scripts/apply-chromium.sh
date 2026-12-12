#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
base="$(cat "$here/chromium-base.txt")"
cd "$here/../chromium/src"
git fetch --depth=1 origin "refs/tags/$base:refs/tags/$base"
git checkout "refs/tags/$base"
git switch -c mine
git am "$here"/chromium-patches/*.patch
