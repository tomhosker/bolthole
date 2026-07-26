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

Bolthole includes a small shell interface that mounts a VeraCrypt volume,
previews or applies an `rsync` transfer, and safely dismounts it. VeraCrypt owns
all cryptographic operations and credential prompts; Bolthole does not accept,
store, or log passphrases.

The repository preserves the cryptographic recovery kit. Build and verify the
release without changing the host system:

```sh
./scripts/build-release.sh
```

The script prints the appropriate installation command for supported hosts. For
example, on Ubuntu 24.04 AMD64:

```sh
sudo apt install \
  ./vendor/veracrypt/1.26.29/packages/veracrypt-console-1.26.29-Ubuntu-24.04-amd64.deb \
  ./dist/bolthole_0.1.0_all.deb

bolthole check
bolthole mount /path/to/volume.hc vault
bolthole sync /path/to/source vault       # preview only
bolthole sync /path/to/source vault --apply
bolthole unmount vault
```

To build only the architecture-independent Bolthole package without verifying
the recovery kit, run
`./scripts/build-package.sh`. It creates `dist/bolthole_0.1.0_all.deb`; the
VeraCrypt package must be installed in the same APT transaction.

Read [the setup and operating guide](docs/SETUP.md) before using real data.
Read [the recovery-kit guide](docs/RECOVERY_KIT.md) for supported platforms,
artifact verification, and long-term restore testing.
Run the dependency-free test suite with `./tests/test_bolthole.sh`.
