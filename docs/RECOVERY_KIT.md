# Recovery kit

This repository archives the exact VeraCrypt 1.26.29 console packages used by
Bolthole, rather than relying on them remaining downloadable in the future.
`scripts/build-release.sh` verifies the archive and builds a self-contained
Bolthole-and-VeraCrypt `.deb` for every supported target. It never installs
software or requires root.

When a bundle is installed, APT may still download ordinary OS dependencies
such as `rsync` or FUSE from
the configured distribution repositories. For a completely air-gapped restore,
retain a tested installation image and package media for each supported OS in
addition to this repository.

## Supported targets

| Operating system | Debian architecture | Archived package |
| --- | --- | --- |
| Ubuntu 24.04 LTS | `amd64` | Ubuntu 24.04 AMD64 console package |
| Ubuntu 24.04 LTS | `arm64` | Ubuntu 24.04 ARM64 console package |
| Debian/Raspberry Pi OS 13 | `arm64` | Debian 13 ARM64 console package |

Raspberry Pi OS 32-bit is not in the initial matrix because VeraCrypt 1.26.29
does not currently publish a Debian 13 `armhf` package. Do not install an ARM64
package on a 32-bit OS.

The corresponding release filenames are:

```text
bolthole_0.1.0_ubuntu24.04_amd64.deb
bolthole_0.1.0_ubuntu24.04_arm64.deb
bolthole_0.1.0_debian13_arm64.deb
```

Each bundle retains the upstream VeraCrypt maintainer scripts and dependencies,
declares that it provides and replaces `veracrypt-console`, and includes the
VeraCrypt licence. The build tests confirm that its VeraCrypt executable is
byte-for-byte identical to the signed archived package.

## Publishing a release

Create and push a tag matching the version in `VERSION`:

```sh
git tag -a v0.1.0 -m "Bolthole 0.1.0"
git push origin v0.1.0
```

The GitHub Actions workflow verifies and builds every bundle, creates a SHA-256
manifest, and publishes the files on the repository's Releases page.

## Trust and preservation

The archive contains upstream packages, detached signatures, the corresponding
source release, the signed upstream SHA-256 manifest, the public signing key,
and the licence included in the source distribution. `scripts/verify-vendor.sh`
checks every signature and checksum before installation.

The expected VeraCrypt signing-key fingerprint is:

```text
5069 A233 D55A 0EEB 174A 5FC3 821A CD02 680D 16DE
```

The repository cannot make that fingerprint trustworthy by repeating it. Before
depending on this kit, the operator must compare it with an independently
obtained fingerprint. A successful signature proves only that the artifacts
were signed by the key archived here.

At least annually, install the kit on each retained target platform and mount a
disposable test volume. Record the date, hardware, OS image, package versions,
and test result outside the encrypted volume.
