# Build Baltity Kernel with Cubic

This first build recipe creates a **customized Linux Mint Cinnamon ISO**. It does
not replace or modify the Linux kernel. The ISO is based on the official Linux
Mint image and adds Baltity wallpapers and a small set of desktop utilities.

## Requirements

- A Linux Mint Cinnamon ISO (use the same release as the Cubic host where possible)
- Cubic installed on a Linux Mint/Ubuntu-based build machine
- Internet access during customization
- At least 25 GB free disk space recommended for the project and temporary files

## Build

1. Verify the downloaded Linux Mint ISO and keep an untouched copy.
2. Open Cubic and create a project directory named `Baltity-Kernel`.
3. Select the official Linux Mint ISO as the project base.
4. When Cubic opens its chroot terminal, run:

   ```bash
   apt-get update
   apt-get install -y curl
   curl -fL https://raw.githubusercontent.com/Heyhello358/Baltity-Kernel/main/build/cubic-setup.sh -o /tmp/baltity-setup.sh
   bash /tmp/baltity-setup.sh
   ```

5. Return to Cubic and complete the remaining screens using its defaults unless
   you know you need a different boot configuration.
6. Generate the ISO and give it a clear name such as
   `baltity-kernel-0.1-cinnamon-amd64.iso`.

## Test before installing

- Boot the ISO in VirtualBox first.
- Check the desktop, wallpaper, Wi-Fi, sound, graphics, and included apps.
- Test the installer in a virtual machine before using it on a physical PC.
- Use Rufus to write the finished ISO to a USB drive. Writing the image erases
  the selected USB drive.

## Important notes

- This recipe targets Linux Mint Cinnamon on amd64 PCs. It is not Chromebook
  firmware support and does not guarantee compatibility with Chromebook hardware.
- The script changes the default Cinnamon wallpaper through system dconf
  settings and installs packages in the ISO image.
- Keep the original Linux Mint ISO and test each build. Do not install an
  untested image on your main computer.
- This is an early prototype. The first release is not a separate distribution
  and does not contain a custom kernel.
