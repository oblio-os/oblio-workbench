# How Oblio got here

A short record of the road, for anyone wondering why things are the way they are. What's true today is in the other
docs; this folder only keeps the past.

## Before: Oblio on Arch

Arch + CachyOS packages + Hyprland + Quickshell, in `tudorblank/oblio` (now retired; a copy is `oblio-arch/`). It
worked for one person's laptop, and it was fragile: it leaned on projects Oblio couldn't control, Hyprland most of
all. The maintainer wrote down why it had to change before the rewrite began (kept privately).

## December 2026: the rewrite on Debian

| Date | What happened |
|---|---|
| 12-18 | The decision: Debian stable as the base, own Rust compositor later. The `oblio-os` organization. The archive key made offline, its primary put on paper. The archive live on GitHub Pages. **oblio-core 0.1**: the first release, installed on plain Debian through the archive |
| 12-19 | The core's shape settled: NetworkManager, fish, GRUB with Secure Boot, all firmware, snapper, zram, the name. **0.2**: `oblio-rollback`, going back from the boot menu, 88 power cuts survived; the first real update through the archive (0.1 → 0.2) |
| 12-20 | The installer: engine, stick, screens, next to other systems, optional parts and NVIDIA, the hard tests, an old stick, Ventoy. **0.3**. The first real computer: the spare laptop, from a Ventoy stick (NVIDIA, Secure Boot off). It worked; `reboot` for normal users was the one fix |
| 12-21 | The public ISO: built by GitHub from a public repository, the same to the byte as on the maintainer's PC, its source published, vouched for by the archive key. **Installer 2026.12.21**, checked as a stranger. **0.4**: snapshots of updates and installs kept apart, named. An audit, and two rounds of comparison with the big distributions. **0.4.1** |
| 12-22 | **Installer 2026.12.22**: the stick's GRUB message fixed, Windows in the boot menu. Builds made repeatable from any copy of the source. The docs cut down to what's true today |

## What's kept here

- `boot-menu-looks.png`: the boot menu designs compared for 0.3; the maintainer picked the middle one ("B": red text on black, no bar).
