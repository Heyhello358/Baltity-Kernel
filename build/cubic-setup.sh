#!/usr/bin/env bash
# Baltity Kernel - Linux Mint Cinnamon customization
set -Eeuo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run this inside Cubic's root chroot terminal." >&2
  exit 1
fi
if [[ ! -f /etc/linuxmint/info ]]; then
  echo "This does not look like a Linux Mint base image." >&2
  exit 1
fi

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  fastfetch htop gparted timeshift vlc curl ca-certificates \
  python3 python3-gi gir1.2-gtk-3.0 policykit-1

BASE="https://raw.githubusercontent.com/Heyhello358/Baltity-Kernel/main"
install -d -m 0755 /usr/share/backgrounds/baltity /usr/share/baltity-settings /usr/share/applications /usr/local/bin
curl -fL "$BASE/wallpapers/baltity%20kernel.png" -o "/usr/share/backgrounds/baltity/baltity-kernel.png"
curl -fL "$BASE/wallpapers/baltity%20wall.png" -o "/usr/share/backgrounds/baltity/baltity-wall.png"
curl -fL "$BASE/settings/baltity-settings.py" -o /usr/share/baltity-settings/baltity-settings.py
curl -fL "$BASE/settings/baltity-settings.desktop" -o /usr/share/applications/baltity-settings.desktop
cat > /usr/local/bin/baltity-settings <<'EOF'
#!/bin/sh
exec /usr/bin/python3 /usr/share/baltity-settings/baltity-settings.py "$@"
EOF
chmod 0755 /usr/local/bin/baltity-settings
chmod 0644 /usr/share/backgrounds/baltity/*.png /usr/share/baltity-settings/baltity-settings.py /usr/share/applications/baltity-settings.desktop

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

cat > /etc/baltity-release <<'EOF'
NAME="Baltity Kernel"
VERSION="0.1.0"
EOF
cat > /usr/local/bin/baltity-about <<'EOF'
#!/usr/bin/env bash
echo "Baltity Kernel 0.1.0"
echo "A custom Linux Mint Cinnamon desktop experience."
echo "Project: https://github.com/Heyhello358/Baltity-Kernel"
EOF
chmod 0755 /usr/local/bin/baltity-about

echo "[Baltity] Settings app, wallpapers and green desktop theme installed."
echo "[Baltity] Finish Cubic, generate the ISO, then test it in VirtualBox."
