# Secure offline workflow

## Prepare a trusted environment

1. Start from a freshly installed, fully patched operating system and then
   disconnect it from all networks before handling protected data.
2. Verify the archived VeraCrypt signing-key fingerprint as described in
   [the recovery-kit guide](RECOVERY_KIT.md). Do not store keys or passphrases
   in this repo.
3. Run `./scripts/build-release.sh`. It verifies the archived VeraCrypt
   packages and builds one self-contained `.deb` for each supported target
   without installing anything. Install the package matching the target with
   `sudo apt install ./dist/PACKAGE.deb`, then run `bolthole check`.
4. Create a VeraCrypt volume using VeraCrypt's interface. Choose its algorithm,
   filesystem, and backup strategy for your own threat model. Bolthole never
   creates or records a passphrase.

## Use a volume

```sh
# VeraCrypt prompts interactively; never put the passphrase on the command line.
bolthole mount /media/removable/archive.hc --vault-name records

# Mount the destination volume separately.
bolthole mount /media/removable/archive-backup.hc --vault-name records-backup

# Preview changes from records to records-backup.
bolthole sync records records-backup

# Apply after reviewing the preview. --delete is optional and destructive.
bolthole sync records records-backup --apply

bolthole unmount --vault-name records
bolthole unmount --vault-name records-backup
```

To unmount every mounted VeraCrypt volume and remove all empty Bolthole vault
directories:

```sh
bolthole unmount
```

When `--vault-name` is omitted from `mount`, Bolthole atomically creates and
prints a unique name such as `bolthole-vault.Q7n4pK`. Use the printed name with
subsequent commands. For predictable automation, pass the same explicit name to
each command:

```sh
bolthole mount /media/removable/archive.hc --vault-name records
bolthole mount /media/removable/archive-backup.hc --vault-name records-backup
bolthole sync records records-backup
bolthole unmount --vault-name records
bolthole unmount --vault-name records-backup
```

Compare two mounted versions recursively:

```sh
bolthole compare version-a version-b
```

The command exits zero when they are identical and exits one after listing
differing paths when they are not.

After a successful unmount, Bolthole removes the corresponding mount directory.
It never removes the encrypted volume.

Do not disconnect storage before unmounting. Confirm that the command succeeds,
then use the operating system's safe-eject mechanism. Destroy the temporary
environment according to your operating procedure when finished.

## Recovery and limitations

Keep tested backups on separately encrypted media. A forgotten passphrase or a
damaged volume may be unrecoverable. This workflow protects data at rest; it
does not protect an unlocked volume from malware, a compromised host, physical
observation, or a captured passphrase.
