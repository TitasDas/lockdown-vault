# lockdown

One encrypted private folder for any Linux machine. You run one script, then use two commands.

![Lockdown: one script sets it up, then unlock-vault and lock-vault open and seal the folder](docs/lockdown.gif)

The folder at `~/Private` is locked by default. Until you type the passphrase, nothing in it can be read, even from a desktop session that is already logged in. On disk the files sit in `~/.vault` with scrambled names.

I wrote this so I can put the same private folder on any Linux machine in a single run. It wraps [gocryptfs](https://github.com/rfjakob/gocryptfs), which has had a security audit.

## Set it up

1. Download `lockdown-setup.sh` from this repo, or clone the repo.
2. Run it:

   ```bash
   bash lockdown-setup.sh
   ```

3. Choose a passphrase when it asks. It cannot be recovered if you lose it.
4. gocryptfs prints a master key once. Write it down and keep it somewhere safe, because it is the only way back in if you forget the passphrase.

![One-time setup output](docs/setup.png)

The script does these things for you:

- Installs `gocryptfs` if it is missing. It knows `apt`, `dnf`, `pacman` and `zypper`.
- Creates the vault, or keeps the one you already have.
- Installs the `unlock-vault` and `lock-vault` commands. They go in `/usr/local/bin` if you have sudo, and in `~/.local/bin` if you do not.
- Adds a login entry that locks the vault every time you sign in.
- Leaves the vault locked.

To change the defaults, set them on the same line:

```bash
VAULT=~/.vault MOUNT=~/Private IDLE=10m bash lockdown-setup.sh
```

## Daily use

![Daily use: unlock the vault, save a file, lock it again](docs/daily-use.png)

```bash
unlock-vault     # type the passphrase; the vault opens at ~/Private
lock-vault       # seal it again
```

Keep your private files under `~/Private` while it is open. If you forget to lock it, it locks itself after 10 minutes without use.

## Use the same vault on your phone

The vault format is portable. Copy the `~/.vault` folder to an Android phone and open it with [DroidFS](https://github.com/hardcore-sushi/DroidFS).

## More

[docs/advanced.md](docs/advanced.md) covers phone and cross-platform apps. It also covers a guests-only account, and moving an app's data into the vault.

## What it does not hide

gocryptfs encrypts file names and file contents. It does not hide the directory layout or the file sizes.
