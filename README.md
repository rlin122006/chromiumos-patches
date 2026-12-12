# Chromiumos Patches

## Requirements

* A Linux workstation to build the OS. Ubuntu and Debian releases are well supported. (this project uses a Debian container)
*  ChromiumOS device to flash and test your changes, also known as the DUT. (this project uses qemu-system-x86_64)
* Multi-core x86-64 CPU
* 32 GB RAM
* 200 GB free disk space (NVMe SSD recommended) (this project uses a 400 GB ext4 disk image with podman)

## Getting started

### Source and Toolchain

```sh
git clone git@github.com:rlin122006/chromiumos-patches.git
cd chromiumos-patches/
./container/enter.sh
git clone https://chromium.googlesource.com/chromium/tools/depot_tools.git ../depot_tools
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
umask 022
repo init -u https://chromium.googlesource.com/chromiumos/manifest -b stable
repo sync -j4
cros_sdk --create
```

### Building

```sh
./container/enter.sh
cros build-packages --board=amd64-generic
cros build-image --board=amd64-generic --no-enable-rootfs-verification test
```

### Flags

| Type | What you get |
|------|--------------|
| test | Developer tools plus test packages and incoming SSH |
| dev | Developer tools without the test extras |
| base | The plain image, closest to a normal release |

### Installation in VM

```sh
INSTALL=1 ./scripts/launch-chomiumos.sh # run a copy of this anywhere in the same directory as the test image

# different terminal
ssh -p 2222 -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no root@localhost # ssh password is test0000

# in chromiumos
lsblk # nvme0n1 should be the blank 32G disk
/usr/sbin/chromeos-install --dst /dev/nvme0n1
poweroff
```

### Normal Usage

```sh
./scripts/launch-chomiumos.sh
```

### Applying and Exporting Patches

```sh
# exporting
repo start branch-name .
git branch -vv
git add .
git commit -m "commit message"
./scripts/export.sh # exports commited patches to patches/

# applying
./scripts/apply-chromiumos.sh # applies patches/ to source
xargs -r cros workon --board=amd64-generic start < ../chromiumos-patches/workon.txt
```

## Patching Chromium

### Get Source

```sh
mkdir -p ./chromium
cd ./chromium
fetch --nohooks --no-history chromium
cd src
git fetch --depth=1 origin refs/tags/161.0.8211.0:refs/tags/161.0.8211.0
git checkout 161.0.8211.0
gclient sync -D --no-history
```

### Get Dependencies

```sh
cd ./chromium/src/
sudo ./build/install-build-deps.sh
```

### Build Into ChromiumOS Image

```sh
cd ./chromiumos/
cros_sdk --chrome-root=/home/riley/Projects/cros/chromium -- emerge-amd64-generic chromeos-base/chrome-icu chromeos-base/chromeos-chrome
cros build-packages --board=amd64-generic
cros build-image --board=amd64-generic --no-enable-rootfs-verification test
```

### Applying and Exporting Patches

```sh
# exporting
git switch -c branch
git branch -vv
git add .
git commit -m "commit message"
./scripts/export.sh # exports commited patches to patches/

# applying
./scripts/apply-chromium.sh # applies patches-chromium/ to source
```

## Troubleshooting

### If your user is not in the portage group in the container

```shell
cros_sdk
sed "/^portage:/ s/\$/,$(id -un)/" /etc/group > /tmp/group
sudo cp /tmp/group /etc/group
exit
```
