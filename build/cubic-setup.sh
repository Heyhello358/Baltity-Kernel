#!/usr/bin/env bash
# Baltity Kernel - Linux Mint Cinnamon customization
# Run this script as root inside Cubic's chroot terminal.
set -Eeuo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run as root inside Cubic (the Cubic terminal is already root)." >&2
  exit 1
fi

if [[ ! -f /etc/linuxmint/info ]]; then
  echo "This does not look like a Linux Mint base image. Stopping." >&2
  exit 1
fi

echo "[Baltity] Updating package lists..."
apt-get update

echo "[Baltity] Installing useful desktop utilities..."
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  fastfetch htop gparted timeshift vlc curl ca-certificates

echo "[Baltity] Installing Baltity wallpapers..."
install -d -m 0755 /usr/share/backgrounds/baltity
BASE="https://raw.githubusercontent.com/Heyhello358/Baltity-Kernel/main/wallpapers"
curl -fL "$BASE/baltity%20kernel.png" -o "/usr/share/backgrounds/baltity/baltity-kernel.png"
curl -fL "$BASE/baltity%20wall.png" -o "/usr/share/backgrounds/baltity/baltity-wall.png"
chmod 0644 /usr/share/backgrounds/baltity/*.png

echo "[Baltity] Setting the Cinnamon default wallpaper..."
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
EOF

dconf update

echo "Baltity Kernel 0.1 (Linux Mint Cinnamon base)" > /etc/baltity-release
cat > /usr/local/bin/baltity-about <<'EOF'
#!/usr/bin/env bash
cat <<'INFO'
Baltity Kernel 0.1
A custom Linux Mint Cinnamon desktop experience.
Base: Linux Mint
Project: https://github.com/Heyhello358/Baltity-Kernel
INFO
EOF
chmod 0755 /usr/local/bin/baltity-about

echo
echo "[Baltity] Setup complete."
echo "Next: finish Cubic, generate the ISO, then test it in a virtual machine."
