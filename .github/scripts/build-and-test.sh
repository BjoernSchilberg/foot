#!/bin/sh
# Build foot and run its tests.
#
# Used by the CI workflow (Arch Linux container) and the upstream sync
# workflow. Can also be run locally from the repository root.
#
# Most of foot's unit tests are UNITTEST blocks in the source files
# (see macros.h). They are compiled as constructors only in debug
# builds (_DEBUG) and run whenever a binary starts. So this builds
# with buildtype=debugoptimized (which also enables assertions) and
# starts foot and footclient once, in addition to "meson test".
set -eu

builddir=${BUILDDIR:-build-ci}

meson setup "$builddir" \
    --buildtype=debugoptimized \
    -Ddocs=disabled \
    -Dterminfo=disabled \
    -Dthemes=false \
    -Dtests=true

ninja -C "$builddir"
meson test -C "$builddir" --print-errorlogs

# Starting the binaries runs the embedded unit tests
"$builddir/foot" --version
"$builddir/footclient" --version
