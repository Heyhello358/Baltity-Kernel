# Build Baltity Kernel with Cubic

This creates a customized Linux Mint Cinnamon ISO. It does not replace or
modify the Linux kernel.

## Requirements

- Official Linux Mint Cinnamon ISO (64-bit PC)
- Cubic on a Linux Mint/Ubuntu-based build machine
- Internet access during customization
- At least 25 GB free disk space recommended

## Build

1. Keep an untouched copy of the official Linux Mint ISO.
2. Open Cubic and create a project named `Baltity-Kernel`.
3. Select the Mint ISO.
4. In Cubic's chroot terminal, run:

   ```bash
   apt-get update
   apt-get install -y curl
   curl -fL https://raw.githubusercontent.com/Heyhello358/Baltity-Kernel/main/build/cubic-setup.sh -o /tmp/baltity-setup.sh
   bash /tmp/baltity-setup.sh
   ```

5. Finish Cubic and generate `baltity-kernel-0.1-cinnamon-amd64.iso`.

## Test

Boot the ISO in VirtualBox before installing it on hardware. Check desktop,
network, sound, graphics and the installer. Writing the ISO with Rufus erases
the selected USB drive.

## Baltity Settings and updater

The ISO includes a Baltity Settings app with Overview, Appearance, Updates
and About pages. The updater checks GitHub Releases for a newer
`baltity-settings.deb` package. It only installs after the user presses the
button and approves the PolicyKit password prompt.

To publish an updater release, push a version tag such as `v0.1.1`. The
GitHub Actions workflow builds and attaches the Debian package. Until the
first tagged release exists, the updater will report that no release is
available.

This updates Baltity's own settings app, not the Linux Mint base system.
Use Linux Mint Update Manager for OS and security updates.

## Notes

This recipe targets Linux Mint Cinnamon on amd64 PCs. It does not guarantee
Chromebook compatibility.
