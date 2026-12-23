#!/bin/sh
# Build the Debian package. Run from the repository root with the build
# dependencies installed (see packaging/debian/control). Builds in
# place: copies packaging/debian to ./debian and writes the changelog.
# The package ends up in dist/.
set -eu

suite=${SUITE:-forky}

if [ -e debian ]; then
    echo "build-deb.sh: ./debian already exists; run in a clean checkout" >&2
    exit 1
fi

set -- $(packaging/version.sh)
version=$1
release=$2

cp -r packaging/debian debian
cat >debian/changelog <<EOF
foot-memlimits ($version-$release) $suite; urgency=medium

  * Build of $(git rev-parse --short HEAD) from https://github.com/BjoernSchilberg/foot

 -- Bjoern Schilberg <BjoernSchilberg@users.noreply.github.com>  $(date -R)
EOF

dpkg-buildpackage -b -us -uc

mkdir -p dist
mv ../foot-memlimits_"$version-$release"_*.deb dist/
rm -f ../foot-memlimits_"$version-$release"_*.buildinfo \
      ../foot-memlimits_"$version-$release"_*.changes
ls -l dist/*.deb
