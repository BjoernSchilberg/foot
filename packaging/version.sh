#!/bin/sh
# Print the package version as "<upstream version> <release>".
#
# The upstream version comes from meson.build. The release is the
# number of commits since the matching upstream tag, so every change
# merged into master gets a higher release number.
set -eu

cd "$(dirname "$0")/.."

version=$(sed -n "s/^ *version: '\([0-9][0-9.]*\)',$/\1/p" meson.build | head -n 1)
[ -n "$version" ] || { echo "version.sh: no version in meson.build" >&2; exit 1; }

release=$(git rev-list --count "$version..HEAD")
[ "$release" -gt 0 ] || release=1

echo "$version $release"
