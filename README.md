# Baltity Kernel

**A custom Linux Mint Cinnamon desktop experience.**

Baltity Kernel is an experimental remix of Linux Mint Cinnamon with its own
wallpapers, a green-accented settings app, and a curated set of desktop tools.

> Baltity currently uses the Linux Mint kernel and base system. It is a
> customized desktop ISO, not a separately developed Linux kernel.

## Features in prototype 0.1

- Baltity desktop wallpapers
- Baltity Settings app: Overview, Appearance, Updates and About
- GitHub release checker and user-confirmed updater for Baltity components
- Fastfetch, htop, GParted, Timeshift and VLC

## Build

Follow [build/README.md](build/README.md) to create the ISO with Cubic.

## Updates

Baltity Settings checks GitHub Releases for Baltity component updates. Linux
Mint system and security updates remain managed by Linux Mint Update Manager.
A tagged release (for example `v0.1.1`) triggers a workflow that builds the
updater's Debian package.

## Status

Prototype 0.1 — build recipe ready; ISO still needs to be generated and tested.
Target: Linux Mint Cinnamon, 64-bit PCs.

## Repository

- `branding/` — logo and identity guidelines
- `wallpapers/` — desktop backgrounds
- `settings/` — Baltity Settings application
- `packaging/` — Debian package files
- `build/` — Cubic build instructions and script
- `.github/workflows/` — release package workflow
- `docs/` — roadmap
