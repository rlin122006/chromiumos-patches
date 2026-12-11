#!/usr/bin/env bash
set -euo pipefail
root="$HOME/Projects/cros"
mountpoint -q "$root" || { echo "$root is not mounted" >&2; exit 1; }
mkdir -p "$root"/{chromiumos,home}

sudo podman build -t cros-host \
  --build-arg USER_NAME="$USER" --build-arg HOST_UID="$(id -u)" \
  --build-arg HOST_GID="$(id -g)" --build-arg ROOT="$root" \
  "$(dirname "$0")"

exec sudo podman run --rm -it --privileged --network host --pids-limit=-1 \
  --hostname cros-build --add-host cros-build:127.0.0.1 \
  -v /dev:/dev -v "$root:$root:exec,dev,suid" \
  -w "$root/chromiumos" cros-host bash