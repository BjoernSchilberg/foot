#!/bin/sh
# Build the Arch package in a fresh Arch Linux (x86_64) or Arch Linux ARM
# (aarch64) container. Runs as root from the repository root: installs
# the build dependencies, then runs packaging/build-arch.sh as an
# unprivileged user, since makepkg refuses to run as root. If HOST_UID
# is set, the checkout is handed back to that user afterwards.
set -eu

if [ "$(uname -m)" = aarch64 ]; then
    # Fresh Arch Linux ARM root file system: set up the keyring, remove
    # the kernel and firmware (useless in a container, and upgrading them
    # would run mkinitcpio), skip the free space check and turn off
    # pacman's download sandbox, which Landlock cannot apply in a
    # container (as in the official archlinux image).
    pacman-key --init
    pacman-key --populate archlinuxarm
    kernel=$(pacman -Qq | grep -E '^linux-(aarch64|firmware)' || true)
    [ -z "$kernel" ] || pacman -Rdd --noconfirm $kernel
    sed -i 's/^CheckSpace/#CheckSpace/' /etc/pacman.conf
    grep -q '^DisableSandbox' /etc/pacman.conf ||
        sed -i '/^\[options\]/a DisableSandbox' /etc/pacman.conf
fi

pacman -Syu --noconfirm --needed \
    base-devel git meson ninja scdoc tllist wayland-protocols \
    fcft fontconfig libutf8proc libxkbcommon ncurses pixman wayland

useradd -m builder
chown -R builder .
su builder -c "git config --global --add safe.directory '$PWD' && cd '$PWD' && packaging/build-arch.sh"

if [ -n "${HOST_UID:-}" ]; then
    chown -R "$HOST_UID" .
fi
