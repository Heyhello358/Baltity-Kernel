#!/usr/bin/env bash
# Baltity Kernel - Linux Mint Cinnamon customization for Cubic.
set -Eeuo pipefail

log() { printf '\n[Baltity] %s\n' "$*"; }
fail() { printf '\n[Baltity] ERROR: %s\n' "$*" >&2; exit 1; }
trap 'fail "Setup stopped at line $LINENO. Check the message above and Cubic terminal output."' ERR

[[ "$EUID" -eq 0 ]] || fail "Run this script inside Cubic's root chroot terminal."
[[ -f /etc/linuxmint/info ]] || fail "The selected ISO does not appear to be Linux Mint."
[[ "$(dpkg --print-architecture)" == "amd64" ]] || fail "Only 64-bit amd64 Linux Mint images are supported."

BASE="https://raw.githubusercontent.com/Heyhello358/Baltity-Kernel/main"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

log "Refreshing package lists..."
apt-get update

log "Installing required desktop and settings dependencies..."
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  ca-certificates curl python3 python3-gi gir1.2-gtk-3.0 \
  policykit-1 dconf-cli dconf-service

log "Installing optional desktop utilities when available..."
for package in fastfetch htop gparted timeshift vlc; do
  if apt-cache show "$package" >/dev/null 2>&1; then
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$package" || \
      log "Skipping optional package '$package' because installation failed."
  else
    log "Skipping '$package': not available in this Mint release's repositories."
  fi
done

download() {
  local path="$1" destination="$2"
  curl --fail --location --show-error --silent \
    --retry 3 --retry-all-errors --connect-timeout 15 \
    "$BASE/$path" --output "$destination"
  [[ -s "$destination" ]] || fail "Downloaded file is empty: $path"
}

log "Downloading Baltity wallpapers and settings..."
install -d -m 0755 /usr/share/backgrounds/baltity \
  /usr/share/baltity-settings /usr/share/applications /usr/bin

download "wallpapers/baltity%20kernel.png" "$TMP_DIR/baltity-kernel.png"
download "wallpapers/baltity%20wall.png" "$TMP_DIR/baltity-wall.png"
download "settings/baltity-settings.py" "$TMP_DIR/baltity-settings.py"
download "settings/baltity-settings.desktop" "$TMP_DIR/baltity-settings.desktop"

python3 - "$TMP_DIR/baltity-kernel.png" "$TMP_DIR/baltity-wall.png" <<'PY'
import pathlib, sys
signature = b"\x89PNG\r\n\x1a\n"
for name in sys.argv[1:]:
    data = pathlib.Path(name).read_bytes()
    if not data.startswith(signature):
        raise SystemExit(f"Invalid PNG wallpaper: {name}")
PY

python3 -m py_compile "$TMP_DIR/baltity-settings.py"
install -m 0644 "$TMP_DIR/baltity-kernel.png" /usr/share/backgrounds/baltity/baltity-kernel.png
install -m 0644 "$TMP_DIR/baltity-wall.png" /usr/share/backgrounds/baltity/baltity-wall.png
install -m 0644 "$TMP_DIR/baltity-settings.py" /usr/share/baltity-settings/baltity-settings.py
install -m 0644 "$TMP_DIR/baltity-settings.desktop" /usr/share/applications/baltity-settings.desktop

# The desktop launcher uses /usr/bin/baltity-settings, so install it at that exact path.
cat > /usr/bin/baltity-settings <<'EOF'
#!/bin/sh
exec /usr/bin/python3 /usr/share/baltity-settings/baltity-settings.py "$@"
EOF
chmod 0755 /usr/bin/baltity-settings

cat > /etc/baltity-release <<'EOF'
NAME="Baltity Kernel"
VERSION="0.1.0"
EOF

cat > /usr/bin/baltity-about <<'EOF'
#!/usr/bin/env bash
echo "Baltity Kernel 0.1.0"
echo "A custom Linux Mint Cinnamon desktop experience."
echo "Project: https://github.com/Heyhello358/Baltity-Kernel"
EOF
chmod 0755 /usr/bin/baltity-about

log "Applying the Baltity desktop defaults..."
install -d -m 0755 /etc/dconf/profile /etc/dconf/db/local.d
if [[ ! -f /etc/dconf/profile/user ]]; then
  printf 'user-db:user\nsystem-db:local\n' > /etc/dconf/profile/user
elif ! grep -q '^system-db:local$' /etc/dconf/profile/user; then
  printf '\nsystem-db:local\n' >> /etc/dconf/profile/user
fi

cat > /etc/dconf/db/local.d/00-baltity <<'EOF'
[org/cinnamon/desktop/background]
picture-uri='file:///usr/share/backgrounds/baltity/baltity-kernel.png'
picture-uri-dark='file:///usr/share/backgrounds/baltity/baltity-kernel.png'
picture-options='zoom'

[org/cinnamon/desktop/interface]
gtk-theme='Mint-Y-Dark-Green'
icon-theme='Mint-Y'

[org/cinnamon/theme]
name='Mint-Y-Dark-Green'
EOF
dconf update

log "Checking installed files..."
test -x /usr/bin/baltity-settings
test -s /usr/share/baltity-settings/baltity-settings.py
test -s /usr/share/applications/baltity-settings.desktop
grep -q '^Exec=/usr/bin/baltity-settings$' /usr/share/applications/baltity-settings.desktop

apt-get clean
rm -rf /var/lib/apt/lists/*

log "Baltity customization installed successfully."
log "Finish Cubic, generate the ISO, then boot-test it in a virtual machine before using it on hardware."
