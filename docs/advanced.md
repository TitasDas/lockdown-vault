# Advanced

## Android & other devices

- **Android (same vault):** install [DroidFS](https://f-droid.org/en/packages/sushi.hardcore.droidfs/) from F-Droid. It opens gocryptfs vaults directly — copy your vault folder (`~/.vault` by default) to the phone and open it with your passphrase. DroidFS can't open a vault served live by a cloud client, so copy the files locally first.
- **One app on Linux/Windows/macOS/Android/iOS (with cloud sync):** [Cryptomator](https://cryptomator.org). Different vault format, but genuinely cross-platform.

## A guests-only account

So friends never touch your real session — make a standard (non-admin) account and keep your home unreadable to it:

```bash
sudo adduser coolfrog          # standard account — never add it to the sudo group
sudo passwd -d coolfrog        # optional: passwordless login
chmod 750 ~                    # other accounts can't read your home
```

Hand guests that account via **Switch User**, never your own session.

## Move an app's data into the vault

To make an app readable only while the vault is unlocked, move its data dir into the vault and symlink it back:

```bash
unlock-vault
cp -a ~/.someapp ~/Private/someapp && rm -rf ~/.someapp
ln -s ~/Private/someapp ~/.someapp
```

Locked, the symlink dangles and the app starts blank; unlock to restore it. Seal the mount point when locked (`chmod 000 ~/Private`) so nothing gets written in the clear while the vault is closed.
