# Boot

> **What it is:** how an Oblio machine starts: Secure Boot, GRUB, the kernel, NVIDIA, encryption, and the name people see.  
> **Lives in:** `oblio-core`: package `oblio-branding` (`files/usr/lib/os-release`, `files/etc/grub.d/06_oblio-colors`), the dependencies in `debian/control`  
> **Connects to:** [Core](CORE.md) · [Snapshots](SNAPSHOTS.md) (the boot menu's "Go back") · [Installer](INSTALLER.md) (writes the boot files)

## 1. Boot, Secure Boot, kernel

- **Secure Boot works with no firmware changes**, through Debian's signed chain: shim (signed by Microsoft) → Debian's
  signed GRUB → Debian's signed kernel. That ruled out Limine (not in Debian, unsigned).
- **GRUB** (not systemd-boot): what Debian and every derivative test most.
- **Kernel**: Debian's (6.12 LTS in trixie). A newer one for new hardware (backports) is open (DECISIONS).
- **NVIDIA**: Debian's driver (550) built by DKMS; with Secure Boot on, its module is signed with a key made on the
  machine, approved once at the blue MOK screen. The installer does this (INSTALLER).
- **Encryption**: LUKS2, argon2id, unlocked by the startup image (not by GRUB: ~2 s instead of ~30 s, and a typo asks
  again instead of dropping to `grub>`). `/boot` isn't encrypted (accepted, as on Ubuntu, Fedora, Debian).
- **No hibernation**: Debian's kernel under Secure Boot runs in lockdown, which restricts it. So zram only, no swap
  partition.

## 2. The name: people see Oblio, programs see Debian 13

```
PRETTY_NAME="Oblio 0.4.1"      <- what people see (the version is oblio-branding's own)
NAME="Oblio"
ID=debian                      <- what programs check
VERSION_ID="13"
VERSION_CODENAME=trixie
VARIANT="Oblio"                <- how Oblio's own tools recognise Oblio
VARIANT_ID=oblio
```

Why `ID=debian` and not `ID=oblio`: of nine real third-party install scripts read, Tailscale, ZeroTier, git-lfs refuse
or find no repository with an unknown ID, Ollama skips its NVIDIA setup, Docker depends on `lsb-release`. Debian's own
`python3-apt` fails with `ID=oblio` (tested). `VERSION_ID` stays 13: scripts pick repositories by it. Cost:
`lsb_release -i` says Debian.

How: `oblio-branding` diverts `/usr/lib/os-release` and `/etc/issue`. Debian's copies keep updating as `*.debian` and
come back when the package is removed; an `/etc/issue` someone edited stays and wins. When Oblio moves to Debian 14,
`VERSION_ID` and `VERSION_CODENAME` must change here too.

**Boot files and the name.** GRUB takes its name from `NAME`, so the boot menu says "Oblio GNU/Linux" and the files go
to `EFI/oblio`. Oblio and a Debian on the same disk therefore never overwrite each other. But Debian's signed GRUB reads
the `grub.cfg` next to itself, then `EFI/debian`'s, never `EFI/oblio`'s: started from the fallback folder `EFI/BOOT`
it stopped at `grub>`. The installer copies `grub.cfg` into `EFI/BOOT` (when that folder is free); GRUB updates keep
it. The boot menu also needs Debian's standard `GRUB_DISTRIBUTOR` line in `/etc/default/grub`, never a fixed name.

