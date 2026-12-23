#!/bin/sh
# Build foot and run its unit tests.
#
# Used by the CI workflow (Arch Linux container) and the upstream sync
# workflow. Can also be run locally from the repository root.
set -eu

builddir=${BUILDDIR:-build-ci}

meson setup "$builddir" \
    --buildtype=release \
    -Ddocs=disabled \
    -Dterminfo=disabled \
    -Dthemes=false \
    -Dtests=true

ninja -C "$builddir"
meson test -C "$builddir" --print-errorlogs
"$builddir/foot" --version
