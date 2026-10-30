# lockdown

Quick privacy lockdown for any Linux box: one encrypted vault, two commands.

```bash
bash lockdown-setup.sh     # one-time setup (asks for a passphrase)
unlock-vault               # open the vault at ~/Private
lock-vault                 # seal it — unreadable without the passphrase
```

I wrote this so I can drop the same encrypted "private folder" onto any Linux machine in a single run. It wraps [gocryptfs](https://github.com/rfjakob/gocryptfs) (audited): the vault is **locked by default**, auto-locks after 10 minutes idle, and nothing inside is readable without the passphrase — even inside an already-unlocked desktop session.

The vault format is portable — the same vault opens on Android with [DroidFS](https://github.com/hardcore-sushi/DroidFS).

## Setup

```bash
bash lockdown-setup.sh
# customise: VAULT=~/.vault MOUNT=~/Private IDLE=10m bash lockdown-setup.sh
```

It installs `gocryptfs` (apt/dnf/pacman/zypper), creates the vault, installs the `unlock-vault` / `lock-vault` commands, re-seals on login, and leaves it locked.

## Daily use

```bash
unlock-vault                 # type passphrase; vault appears at ~/Private
# ... read/write private files under ~/Private ...
lock-vault                   # seal it (or just wait — it auto-locks when idle)
```

## More

Phone + cross-platform apps, a guests-only account, and moving an app's data into the vault: see [docs/advanced.md](docs/advanced.md).

## Caveat

gocryptfs encrypts file **names and contents**, but not the directory layout or file sizes.
