#!/usr/bin/env bash
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
patches="$here/../patches"
chromiumos="$here/../../chromiumos"

while IFS= read -r dir; do
  cd "$chromiumos/${dir#./}"
  repo start mine .
  git am "$patches/${dir#./}"/*.patch
done < <(cd "$patches" && find . -name '*.patch' -printf '%h\n' | sort -u)