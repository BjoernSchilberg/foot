# Packaging

Builds `foot-memlimits`, foot with the memory-limit patches from this
repository, for Arch Linux (x86_64), Arch Linux ARM (aarch64) and Debian forky, and publishes signed
package repositories on GitHub Pages: <https://bjoernschilberg.github.io/foot/>
(setup instructions are on that page).

`foot-memlimits` provides and replaces `foot`, so the distribution's
`foot` package does not silently take its place on updates. New foot
releases arrive through the upstream sync workflow: merging its pull
request triggers a new package build.

## Versions

`<upstream version>-<release>`, e.g. `1.29.0-20`. The release number
counts the commits since the upstream tag up to the last merge that
changed foot or its packaging (`version.sh`). Changes that only touch
`.github/`, `packaging/site/`, this README or the public key keep the
version: the workflow then republishes the packages of the existing
release, so users get no pointless update.

## Files

| File | Purpose |
| --- | --- |
| `version.sh` | Prints upstream version and release number |
| `arch/PKGBUILD.in` | PKGBUILD template |
| `build-arch.sh` | Builds the Arch package into `dist/` (non-root) |
| `arch/build-as-root.sh` | Installs build dependencies in a fresh Arch container, then runs `build-arch.sh` |
| `arch/alarm-image.sh` | Imports the signed Arch Linux ARM root file system as docker image (aarch64 runner) |
| `arch/archlinuxarm-builder.asc` | Arch Linux ARM build key, to check that root file system |
| `debian/` | Debian packaging, copied to `./debian` by `build-deb.sh` |
| `build-deb.sh` | Builds the Debian package into `dist/` |
| `publish-arch.sh` | Signed pacman repository in `site/arch/x86_64` |
| `publish-debian.sh` | Signed apt repository in `site/debian` |
| `site/index.html` | Landing page with setup instructions |
| `foot-memlimits.asc` | Public signing key |

The workflow is `.github/workflows/packages.yml`. Pull requests only
build the packages; pushes to `master` also create a GitHub release and
deploy the repositories. The private signing key is stored in the
`PACKAGE_SIGNING_KEY` secret.

## Signing key

Fingerprint `F05B8187B7E6E59A5E06606C64CCA63D938CC33E` (ed25519, no
expiry, no passphrase; only used for this repository).

## Limitations

- Packages are built against the current `archlinux:latest`, Arch Linux
  ARM (official root file system, upgraded) and `debian:forky`. Keep the machines up to date; a library soname
  bump in the distribution needs a rebuild (re-run the workflow after a
  new commit).
- The repositories only contain the latest build. Older builds are
  attached to the GitHub releases.
