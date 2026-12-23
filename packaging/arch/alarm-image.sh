#!/bin/sh
# Import the official Arch Linux ARM aarch64 root file system as the
# docker image "archlinuxarm", after checking its signature against the
# Arch Linux ARM build key in archlinuxarm-builder.asc
# (68B3537F39A313B3E574D06777193F152BDBE6A6, the key pacman trusts on
# Arch Linux ARM). Run on an aarch64 host from the repository root.
set -eu

url=http://os.archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

curl -fsSL --retry 3 -o "$work/rootfs.tar.gz" "$url"
curl -fsSL --retry 3 -o "$work/rootfs.tar.gz.sig" "$url.sig"
gpg --batch --dearmor <packaging/arch/archlinuxarm-builder.asc >"$work/keyring.gpg"
gpgv --keyring "$work/keyring.gpg" "$work/rootfs.tar.gz.sig" "$work/rootfs.tar.gz"

docker import "$work/rootfs.tar.gz" archlinuxarm
