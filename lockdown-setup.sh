#!/bin/bash
# lockdown-setup.sh -- portable "quick lockdown" installer (Linux, any distro)
#
# Reproduces the encrypted-vault setup on any Linux machine in one run, using
# gocryptfs (audited; and the same vault format the DroidFS app opens on Android).
# Afterwards:
#    unlock-vault  -> prompts passphrase, opens the vault (auto-locks when idle)
#    lock-vault    -> seals it (unmount + chmod 000); nothing readable without the passphrase
#
# USAGE:  bash lockdown-setup.sh
#   Optional overrides:  VAULT=~/.vault  MOUNT=~/Private  IDLE=10m  bash lockdown-setup.sh
#
# Copy this single file to any Linux box (USB / cloud) and run it.

set -uo pipefail
VAULT="${VAULT:-$HOME/.vault}"
MOUNT="${MOUNT:-$HOME/Private}"
IDLE="${IDLE:-10m}"
say(){ printf '\n>> %s\n' "$*"; }
die(){ printf '\n!! %s\n' "$*" >&2; exit 1; }

# 1. Ensure gocryptfs is installed (detect the distro package manager)
if ! command -v gocryptfs >/dev/null 2>&1; then
  say "Installing gocryptfs..."
  if   command -v apt    >/dev/null 2>&1; then sudo apt install -y gocryptfs
  elif command -v dnf    >/dev/null 2>&1; then sudo dnf install -y gocryptfs
  elif command -v pacman >/dev/null 2>&1; then sudo pacman -S --noconfirm gocryptfs
  elif command -v zypper >/dev/null 2>&1; then sudo zypper install -y gocryptfs
  else die "Couldn't detect your package manager. Install 'gocryptfs' manually, then re-run."; fi
fi
command -v gocryptfs >/dev/null 2>&1 || die "gocryptfs still not found."

# 2. Where to install the commands: system-wide if we have sudo, else user-local
if command -v sudo >/dev/null 2>&1 && sudo -v 2>/dev/null; then
  BIN=/usr/local/bin; SUDO=sudo
else
  BIN="$HOME/.local/bin"; SUDO=""; mkdir -p "$BIN"
  case ":$PATH:" in *":$BIN:"*) ;; *) echo "NOTE: add $BIN to your PATH (e.g. in ~/.bashrc).";; esac
fi

# 3. Create + initialise the vault (skipped if it already exists)
mkdir -p "$VAULT" "$MOUNT"
if [ ! -f "$VAULT/gocryptfs.conf" ]; then
  say "Creating the vault -- choose a strong passphrase (NOT recoverable if lost):"
  gocryptfs -init "$VAULT" || die "Vault init failed."
else
  say "Vault already exists at $VAULT -- keeping it."
fi

# 4. Install the unlock-vault / lock-vault commands (absolute paths baked in)
say "Installing unlock-vault / lock-vault into $BIN ..."
$SUDO tee "$BIN/unlock-vault" >/dev/null <<EOF
#!/bin/sh
chmod 700 "$MOUNT" 2>/dev/null
gocryptfs -idle $IDLE "$VAULT" "$MOUNT" && echo "Vault OPEN at $MOUNT (auto-locks after $IDLE idle)"
EOF
$SUDO tee "$BIN/lock-vault" >/dev/null <<EOF
#!/bin/sh
fusermount -u "$MOUNT" 2>/dev/null || fusermount3 -u "$MOUNT" 2>/dev/null
if mountpoint -q "$MOUNT"; then echo "Vault still OPEN (in use) - close it and retry"
else chmod 000 "$MOUNT" 2>/dev/null; echo "Vault LOCKED"; fi
EOF
$SUDO chmod +x "$BIN/unlock-vault" "$BIN/lock-vault"

# 5. Re-seal automatically at login (desktop autostart)
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/lock-vault.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Lock Vault
Exec=$BIN/lock-vault
X-GNOME-Autostart-enabled=true
NoDisplay=true
EOF

# 6. Seal now -- locked by default
"$BIN/lock-vault" 2>/dev/null || true

cat <<DONE

============================================================
 LOCKDOWN READY.
   unlock-vault   -> open the vault at $MOUNT  (put private files in there)
   lock-vault     -> seal it   (locked by default; auto-locks after $IDLE idle)
 Encrypted data lives in: $VAULT
 PORTABLE: copy that $VAULT folder to an Android phone and open it with DroidFS.
============================================================
DONE
