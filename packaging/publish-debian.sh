#!/bin/sh
# Create the signed apt repository in site/debian from dist/*.deb.
# Needs apt-ftparchive (apt-utils) and the signing key in gpg;
# SIGNING_FPR is its fingerprint.
set -eu
: "${SIGNING_FPR:?SIGNING_FPR must be set}"

suite=${SUITE:-forky}
out=site/debian
pool=pool/main/f/foot-memlimits
bin=dists/$suite/main/binary-amd64

mkdir -p "$out/$pool" "$out/$bin"
cp dist/*.deb "$out/$pool/"

cd "$out"
apt-ftparchive packages pool >"$bin/Packages"
gzip -9 --keep --force "$bin/Packages"

cd "dists/$suite"
apt-ftparchive \
    -o APT::FTPArchive::Release::Origin=foot-memlimits \
    -o APT::FTPArchive::Release::Label=foot-memlimits \
    -o APT::FTPArchive::Release::Suite="$suite" \
    -o APT::FTPArchive::Release::Codename="$suite" \
    -o APT::FTPArchive::Release::Architectures=amd64 \
    -o APT::FTPArchive::Release::Components=main \
    release . >Release

gpg --batch --yes --local-user "$SIGNING_FPR" --clearsign --output InRelease Release
gpg --batch --yes --local-user "$SIGNING_FPR" --armor --detach-sign --output Release.gpg Release

ls -l . main/binary-amd64
