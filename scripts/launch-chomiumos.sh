#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

DISK=chromiumos.qcow2
VARS=chromiumos-vars.fd
FW="$(dirname "$(dirname "$(readlink -f "$(command -v qemu-system-x86_64)")")")/share/qemu"

[[ -f $DISK ]] || qemu-img create -f qcow2 "$DISK" 32G
[[ -f $VARS ]] || { cp "$FW/edk2-i386-vars.fd" "$VARS"; chmod u+w "$VARS"; }

args=(
    # modern chipset model
    -machine q35,accel=kvm

    # 4 virtual cores, 8gb of ram
    -cpu host -smp 4 -m 8G

    # UEFI
    -drive if=pflash,format=raw,readonly=on,file="$FW/edk2-x86_64-code.fd"
    -drive if=pflash,format=raw,file="$VARS"

    # NVME drive emulation
    -drive if=none,id=disk0,file="$DISK",format=qcow2,cache=none,aio=native,discard=unmap
    -device nvme,drive=disk0,serial=flex0,bootindex=1

    # display: virgl on Wayland via GTK
    -device virtio-vga-gl,xres=1920,yres=1080
    -display gtk,gl=on,show-cursor=on

    # absolute pointer so the mouse doesn't get grabbed
    -device qemu-xhci -device usb-tablet

    # NAT via user-mode networking
    -netdev user,id=net0,hostfwd=tcp:127.0.0.1:2222-:22
    -device virtio-net-pci,netdev=net0

    # audio through PipeWire
    -audiodev pipewire,id=snd0
    -device intel-hda -device hda-duplex,audiodev=snd0
)

# installer image attached only when INSTALL=1
if [[ ${INSTALL:-0} == 1 ]]; then
  installer=(chromiumos_test_image.bin)
  args+=(
    -drive if=none,id=inst,file="${installer[0]}",format=raw
    -device ide-hd,drive=inst,bootindex=0
  )
fi

exec qemu-system-x86_64 "${args[@]}"
