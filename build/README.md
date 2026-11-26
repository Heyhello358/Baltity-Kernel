# Build Baltity Kernel with Cubic

This creates a customized Linux Mint Cinnamon ISO. It does not replace or
modify the Linux kernel.

## Requirements

- Official Linux Mint Cinnamon ISO (64-bit amd64 PC image)
- Cubic on a Linux Mint/Ubuntu-based build machine
- Internet access inside the Cubic environment
- At least 25 GB free disk space recommended

## Build

1. Download an official Linux Mint Cinnamon ISO and keep the original unchanged.
2. Open Cubic and create a project named `Baltity-Kernel`.
3. Select the downloaded Mint ISO as the project base.
4. In Cubic's chroot terminal, run:

   ```bash
   apt-get update
   apt-get install -y curl
   curl --fail --location --retry 3 https://raw.githubusercontent.com/Heyhello358/Baltity-Kernel/main/build/cubic-setup.sh -o /tmp/baltity-setup.sh
   bash /tmp/baltity-setup.sh
   ```

5. Wait for the script to finish with **Baltity customization installed successfully**.
6. Finish Cubic's remaining screens and generate an ISO named
   `baltity-kernel-0.1-amd64.iso`.

If the script stops, do not generate the ISO yet. Read the first error in
Cubic's terminal; the script intentionally stops rather than silently
creating a partly customized image.

## Test before installing

1. Open VirtualBox and create a Linux (Ubuntu 64-bit) virtual machine.
2. Give it at least 4 GB RAM and 2 CPU cores if available.
3. Attach the generated Baltity ISO as the virtual optical disc and start it.
4. Check that the live desktop loads, the wallpaper appears, Baltity Settings
   opens, Wi-Fi/networking works, and the Linux Mint installer launches.
5. If the installer offers to erase a disk, do not proceed on your real PC
   until the virtual-machine test is successful.

The Cubic output must retain Linux Mint's original boot and installer files.
Do not replace the original ISO's boot configuration manually. Writing the
tested ISO to a USB with Rufus erases the selected USB drive.

## Baltity Settings and updater

The ISO includes Baltity Settings with Overview, Appearance, Updates and About
pages. The launcher and executable are installed at the same path so the
desktop menu entry can open the app.

The updater checks GitHub Releases for a newer `baltity-settings.deb`
package. It only installs after the user presses Install update and approves
the system password prompt. Until the first tagged release exists, the updater
will report that no release is available.

This updates Baltity's own settings app, not the Linux Mint base system. Use
Linux Mint Update Manager for operating-system and security updates.

## Compatibility

This recipe targets Linux Mint Cinnamon on amd64 PCs. It is not yet verified
on physical hardware and does not guarantee Chromebook compatibility.
