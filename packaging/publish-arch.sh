#!/bin/sh
# Create the signed pacman repository in site/arch/x86_64 from
# dist/*.pkg.tar.zst. Needs pacman's repo-add and the signing key in
# gpg; SIGNING_FPR is its fingerprint.
set -eu
: "${SIGNING_FPR:?SIGNING_FPR must be set}"

out=site/arch/x86_64
mkdir -p "$out"
cp dist/*.pkg.tar.zst "$out/"

for pkg in "$out"/*.pkg.tar.zst; do
    gpg --batch --yes --local-user "$SIGNING_FPR" --detach-sign --no-armor "$pkg"
done

repo-add --sign --key "$SIGNING_FPR" "$out/foot-memlimits.db.tar.gz" "$out"/*.pkg.tar.zst

# repo-add creates symlinks (foot-memlimits.db -> foot-memlimits.db.tar.gz);
# replace them with copies so that the static web host serves them as files.
for link in "$out"/*; do
    if [ -L "$link" ]; then
        cp --remove-destination "$(readlink -f "$link")" "$link"
    fi
done

ls -l "$out"
