#!/bin/sh
# Build the Arch Linux package. Run from the repository root as a
# non-root user with the build dependencies installed (makepkg refuses
# to run as root). The package ends up in dist/.
set -eu

root=$(pwd)
set -- $(packaging/version.sh)
version=$1
release=$2

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

sed -e "s/@VERSION@/$version/" -e "s/@RELEASE@/$release/" \
    packaging/arch/PKGBUILD.in >"$work/PKGBUILD"
ln -s "$root" "$work/foot"

# PKGEXT: Arch Linux ARM defaults to .pkg.tar.xz
(cd "$work" && PKGEXT=.pkg.tar.zst makepkg --nodeps --noconfirm --cleanbuild)

mkdir -p dist
mv "$work"/*.pkg.tar.zst dist/
ls -l dist/*.pkg.tar.zst
