# This port with the 6.18 kernel

Branch `a50-618-daily`: the port as of 27 December 2026 (`bf5cf74`) with the few files our Linux 6.18 kernel needs.
The rest of this repository describes the 4.14 kernel; where the two differ, this file is right for the branch.

The kernel, its patches and its own one-command build:
[a50-kernel-6.18, reproduce/current](https://github.com/tanjilbhuiyan/a50-kernel-6.18/tree/main/reproduce/current).

> **Experimental, SM-A505F only, at your own risk.** Installed and tested on one phone (28 December 2026, kernel 6.18.70).

## What is different here

- `overlay/system/usr/share/repowerd/device-configs/config-a50.xml`: brightness steps for the 6.18 panel driver, needed for
  automatic brightness.
- `overlay/system/etc/tmpfiles.d/a50-media.conf`: shows the memory card in the File Manager.
- `overlay/system/usr/local/bin/a50-container-prepare.sh`: the zram line without `max_comp_streams`, which 6.18 no longer has. With it
  Android sets up no swap at all. The swap itself works on 6.18 (set up by hand); this line is not started on a phone yet.
- `scripts/kernel-6.18/`: the image build below.

## Build the image

x86-64 Linux with Docker, git and curl, about 20 GB free. First build the kernel or have its `boot.img`, then:

```sh
git clone -b a50-618-daily https://github.com/tanjilbhuiyan/a50-ubuntu-touch.git
cd a50-ubuntu-touch
scripts/kernel-6.18/build-image.sh /path/to/boot.img
```

It downloads the pinned inputs (rootfs of 23 December 2026, Halium GSI 1585, two patched packages), checks their hashes and
writes `out/rootfs.img` (6 GB) with `out/rootfs.img.sha256`. The container runs privileged, because it mounts the image and
needs an arm64 emulator; it removes the emulator entry when it ends.

The daily of 26 December is not used on purpose: Lomiri does not start with it
([069](experiments/069-beta-zip.md)).

This is a development image: SSH is on and the password of `root` is `1234`. **Change it after the first start**
(`sudo passwd root`), before you use a Wi-Fi network you do not trust.

## Install on a phone that already runs this port from `/userdata/ubuntu.img`

Back up first. `out/rootfs.img` replaces `/userdata/ubuntu.img`; your home folder is in `/userdata/user-data` and stays. In TWRP:

```sh
adb shell mv /data/ubuntu.img /data/ubuntu-old.img
adb push out/rootfs.img /data/ubuntu.img
adb shell sha256sum /data/ubuntu.img     # must equal out/rootfs.img.sha256
```

To go back, rename the old file again. We copied and renamed the file over SSH in the running system; the TWRP way is the same
file operation but was not tried.

If the phone had an older version of this port, old copies of its `a50-*` unit files in
`/userdata/system-data/etc/systemd/system` hide the new ones. Move them away (not needed after a fresh install).

Then flash `boot.img`, `dt.img` and `dtbo.img` of the kernel **together**, as described in the kernel repository. Do not use
the `dtb.img` that lands in `out/`: it is the 4.14 device tree and 6.18 does not start with it. For the same reason do not
build an installer zip or an update package from this branch; both would flash it.

A first installation from stock Android with this kernel has not been tried.

## Known defects

- Suspend is switched off on the kernel's command line (`systemd.mask=sleep.target`), because the phone does not wake from deep sleep.
- Everything on the kernel side: [parity register](https://github.com/tanjilbhuiyan/a50-kernel-6.18/blob/main/docs/11-parity.md).
