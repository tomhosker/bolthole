# Secure offline workflow

## Prepare a trusted environment

1. Start from a freshly installed, fully patched operating system and then
   disconnect it from all networks before handling protected data.
2. Obtain VeraCrypt from its publisher on a separate trusted system. Verify the
   download using the publisher's documented signature process before moving it
   into the offline environment. Do not store keys or passphrases in this repo.
3. Run `./install.sh` on an apt-based system to install `rsync`, then install the
   verified VeraCrypt package. Run `./bin/bolthole check`.
4. Create a VeraCrypt volume using VeraCrypt's interface. Choose its algorithm,
   filesystem, and backup strategy for your own threat model. Bolthole never
   creates or records a passphrase.

## Use a volume

```sh
# VeraCrypt prompts interactively; never put the passphrase on the command line.
./bin/bolthole mount /media/removable/archive.hc records

# Preview changes first. A trailing slash means "contents of records".
./bin/bolthole sync "$HOME/records" records

# Apply after reviewing the preview. --delete is optional and destructive.
./bin/bolthole sync "$HOME/records" records --apply

./bin/bolthole unmount records
```

Do not disconnect storage before unmounting. Confirm that the command succeeds,
then use the operating system's safe-eject mechanism. Destroy the temporary
environment according to your operating procedure when finished.

## Recovery and limitations

Keep tested backups on separately encrypted media. A forgotten passphrase or a
damaged volume may be unrecoverable. This workflow protects data at rest; it
does not protect an unlocked volume from malware, a compromised host, physical
observation, or a captured passphrase.
