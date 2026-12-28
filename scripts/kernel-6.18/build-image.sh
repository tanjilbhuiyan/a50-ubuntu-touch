#!/bin/bash
# Build the Ubuntu Touch image (out/rootfs.img) for the A50 with a 6.18 kernel, in a container. No phone access.
#   scripts/kernel-6.18/build-image.sh BOOT.IMG
# BOOT.IMG comes from https://github.com/tanjilbhuiyan/a50-kernel-6.18 (reproduce/current). Needs docker, x86-64, about 20 GB.
# The container runs privileged: it mounts the image and registers an arm64 emulator, which it removes again at the end.
set -euo pipefail
HERE=$(cd "$(dirname "$0")/../.." && pwd)
ROOTFS=rootfs-f9c29f233b79510d3e4e7080951ad118a38af4a0d8eb8a230b7e6312671fec43.tar.xz   # daily of 23 December 2026, v532
if [ "${1:-}" != --inside ]; then
    [ -f "${1:-}" ] || { echo "usage: $0 BOOT.IMG" >&2; exit 2; }
    [ ! -e "$HERE/out/rootfs.img" ] || { echo "E: $HERE/out/rootfs.img exists, move it away first" >&2; exit 1; }
    mkdir -p "$HERE/out"
    "$HERE/scripts/release/fetch-release-inputs.sh" inputs-20261223
    "$HERE/scripts/release/build-device-tarball.sh" --boot "$(realpath "$1")" --out "$HERE/out"
    docker build -t a50-ut-build "$HERE/scripts/kernel-6.18"
    exec docker run --rm --privileged -v /dev:/dev -v "$HERE:$HERE" -e OWNER="$(id -u):$(id -g)" a50-ut-build \
        bash "$HERE/scripts/kernel-6.18/build-image.sh" --inside
fi
M=/proc/sys/fs/binfmt_misc
mountpoint -q $M || mount -t binfmt_misc binfmt_misc $M
mine=
trap '[ -z "$mine" ] || echo -1 > $M/a50-arm64; chown -R "$OWNER" "$HERE/out" "$HERE/dl"' EXIT
if [ ! -e $M/a50-arm64 ]; then
    printf '%s' ':a50-arm64:M::\x7fELF\x02\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\xb7\x00:\xff\xff\xff\xff\xff\xff\xff\x00\xff\xff\xff\xff\xff\xff\xff\xff\xfe\xff\xff\xff:/usr/bin/qemu-aarch64-static:FC' > $M/register
    mine=1
fi
cd "$HERE"
git config --global --add safe.directory "$HERE"
BUILD_NUMBER=${BUILD_NUMBER:-100} bash scripts/release/build-rootfs-image.sh --device-tarball "$HERE/out/device_a50.tar.xz" \
    --package-bundle "$HERE/dl/validated-packages" --out "$HERE/out" --cache "$HERE/dl" --size 6G --devel \
    --rootfs-url "https://github.com/sadatdaniel/a50-ubuntu-touch/releases/download/inputs-20261223/$ROOTFS" \
    --rootfs-sha256 "$(grep " $ROOTFS\$" "$HERE/dl/release-inputs-20261223/SHA256SUMS" | cut -d' ' -f1)"
e2fsck -fn out/rootfs.img
(cd out && sha256sum rootfs.img | tee rootfs.img.sha256)
