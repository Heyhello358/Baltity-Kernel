# Baltity Kernel

**A custom Linux Mint Cinnamon desktop experience.**

Baltity Kernel is an experimental remix of Linux Mint Cinnamon with its own
wallpapers, visual identity, and a curated set of desktop utilities.

> Baltity Kernel currently uses the Linux Mint kernel and base system. It is a
> customized desktop ISO, not a separately developed Linux kernel.

## Current build

The first build recipe is available in [build/README.md](build/README.md).
It uses [Cubic](https://github.com/PJ-Singh-001/Cubic) to customize an official
Linux Mint ISO.

Included in the prototype:
- Baltity Kernel wallpapers
- A Baltity Kernel release marker and about command
- Fastfetch, htop, GParted, Timeshift, and VLC

## Repository
- `branding/` — logo and identity guidelines
- `wallpapers/` — desktop backgrounds
- `build/` — Cubic build instructions and setup script
- `docs/` — project roadmap

## Build status

<badge>Prototype 0.1 — build recipe ready</badge>

No ISO has been generated or tested yet. Build it with Cubic, test it in a
virtual machine, and only then write it to a USB drive with Rufus.

## Target desktop
Linux Mint Cinnamon (64-bit PC).
