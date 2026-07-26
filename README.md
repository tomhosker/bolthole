# Bolthole

## Purpose

This repository contains the software, documentation, and supporting utilities required to implement a secure offline workflow for accessing encrypted data. It deliberately contains **no sensitive information**, **no encryption keys**, **no credentials**, and **no encrypted data**. The repository is intended to be completely public.

The design follows **Kerckhoffs's principle**: the security of the system depends entirely on the secrecy of the encryption passphrase, not on the secrecy of the implementation. The code is therefore treated as reproducible, auditable, and disposable.

Rather than implementing custom cryptographic algorithms, the repository provides a documented operational framework around established, well-tested tools, principally VeraCrypt, together with a small collection of helper scripts that automate routine tasks and simplify deployment.

### Design Principles

* All cryptographic algorithms and implementation details are public.
* Security relies solely on the secrecy of the encryption passphrase.
* No secrets are committed to the repository.
* The repository should remain useful even if it becomes widely distributed.
* Simplicity, transparency, and reproducibility are preferred over obscurity.
* Existing, well-established cryptographic software is preferred over bespoke implementations.

### Deployment Model

The repository serves as a template rather than an operational environment.

A typical deployment consists of:

* a freshly installed operating system,
* the software contained in this repository,
* trusted third-party cryptographic software,
* encrypted removable storage,
* an isolated execution environment,
* and an encryption passphrase known only to the operator.

Each deployment is intended to be ephemeral. Operational environments may be created as required and destroyed after use, while this repository remains the canonical source for recreating them.

### Threat Model

This project is intended to protect data at rest against loss, theft, or compromise of storage media. It assumes that an attacker has complete knowledge of the implementation and makes no attempt to rely on security through obscurity.

Operational security is achieved through procedural controls, including the use of temporary offline environments and encrypted removable storage. This repository supports that workflow but is not itself responsible for maintaining operational isolation or safeguarding encryption secrets.

### Philosophy

The objective of this project is not to invent new cryptography, but to provide a simple, documented, and repeatable method of using trusted cryptographic software correctly.

Security should arise from sound architecture, well-understood tools, and disciplined operational practice rather than hidden implementation details. A deployment should be reproducible from this repository alone, provided the necessary third-party software and the correct encryption passphrase are available.

## Getting started

Bolthole includes a small shell interface that mounts VeraCrypt volumes,
compares their complete directory trees, previews or applies an `rsync`
transfer, and safely dismounts them. VeraCrypt owns all cryptographic operations
and credential prompts; Bolthole does not accept, store, or log passphrases.

The repository preserves the cryptographic recovery kit. Build and verify three
self-contained release packages without changing the host system:

```sh
./scripts/build-release.sh
```

Install the single package matching the target system. For example, on Ubuntu
24.04 AMD64:

```sh
sudo apt install ./dist/bolthole_0.1.0_ubuntu24.04_amd64.deb

bolthole check
bolthole mount /path/to/version-a.hc
# Vault name: bolthole-vault.Q7n4pK
bolthole mount /path/to/version-b.hc
# Vault name: bolthole-vault.m2Tx9R
bolthole compare bolthole-vault.Q7n4pK bolthole-vault.m2Tx9R
bolthole sync bolthole-vault.Q7n4pK bolthole-vault.m2Tx9R  # preview
bolthole unmount  # unmount all volumes
```

`mount` creates and prints a unique vault name. `compare` recursively checks
both mounted directory trees, reports complete volume-relative paths for every
difference, and exits successfully only when the trees are identical. `sync`
previews changes from its first vault to its second vault. `unmount` without a
vault name unmounts all VeraCrypt volumes. The operating guide documents
applying synchronization, unmounting individual volumes, and advanced naming.

Each `.deb` contains Bolthole and the byte-for-byte verified VeraCrypt console
payload for that platform. Ordinary OS dependencies remain managed by APT.

Pushing a tag matching `v$(cat VERSION)` runs the release workflow. It verifies
and builds all three packages, creates `SHA256SUMS`, and publishes them as
GitHub Release assets.

Read [the setup and operating guide](docs/SETUP.md) before using real data.
Read [the recovery-kit guide](docs/RECOVERY_KIT.md) for supported platforms,
artifact verification, and long-term restore testing.
Run the dependency-free unit suites with:

```sh
./tests/unit/test_bolthole.sh
./tests/unit/test_packaging.sh
```

The integration suite mounts the disposable encrypted fixtures in
`tests/integration/data`, compares versions A/B and A/C, performs and validates
a real synchronization into a temporary volume, and always attempts to unmount
everything during cleanup:

```sh
sudo ./tests/integration/prepare_fixtures.sh  # one-time fixture update
sudo ./tests/integration/test_compare.sh
```

Its embedded fixture password is public test data and must never protect real
information. Versions A and B must be identical; version C differs only at
`/images/image.jpg`. The test also makes a temporary clone of A, removes
`/documents/nested/checklist.txt` from the clone, and verifies that Bolthole
reports the absent file with its complete volume-relative path.
