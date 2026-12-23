#!/bin/sh
# Print the package version as "<upstream version> <release> <commit>".
#
# The upstream version comes from meson.build. <commit> is the last
# commit on the first-parent (merge) history of HEAD that changed what
# goes into the packages, i.e. anything except the files excluded
# below. The release is the number of commits since the upstream tag up
# to that commit. Changes to CI, the Pages site or the packaging README
# therefore keep the current version, while every change to foot or its
# packaging produces a higher one.
set -eu

cd "$(dirname "$0")/.."

version=$(sed -n "s/^ *version: '\([0-9][0-9.]*\)',$/\1/p" meson.build | head -n 1)
[ -n "$version" ] || { echo "version.sh: no version in meson.build" >&2; exit 1; }

commit=$(git log -1 --first-parent --format=%H "$version..HEAD" -- . \
    ':(exclude).github' \
    ':(exclude)packaging/site' \
    ':(exclude)packaging/README.md' \
    ':(exclude)packaging/foot-memlimits.asc')
# No change since the upstream tag
[ -n "$commit" ] || commit=$(git rev-parse HEAD)

release=$(git rev-list --count "$version..$commit")
[ "$release" -gt 0 ] || release=1

echo "$version $release $commit"
