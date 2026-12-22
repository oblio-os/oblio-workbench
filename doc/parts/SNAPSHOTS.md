# Snapshots

> **What it is:** how any update or install can be undone, even one that stops the machine from starting; and the disk layout that makes it possible.  
> **Lives in:** `oblio-core`: package `oblio-rollback` (`files/usr/bin/oblio-rollback`, `files/usr/lib/oblio/{snapshot-label,snapshot-boot,setup-snapshots}`, `files/etc/grub.d/11_oblio-snapshots`, the initramfs script), snapper's template in `oblio-core`  
> **Connects to:** [Updates](UPDATES.md) · [Boot](BOOT.md) · [Installer](INSTALLER.md) (makes the layout)

## 1. Snapshots

btrfs can freeze a subvolume (like `/`) instantly; the frozen copy shares every file with the original, and only
what changes afterwards takes space. **snapper** takes, lists, compares and deletes them.

- **Debian's snapper package ships the apt hook** (`80snapper`): a "before" in `DPkg::Pre-Invoke`, an "after" in
  `DPkg::Post-Invoke`. It does nothing until a config for `/` exists; `setup-snapshots` makes it from Oblio's template
  (`snapper -c root create-config -t oblio /`, `setup-quota`, `snapper-boot.timer` off).
- **Kept: the last 3 updates and the last 3 installs/removals**, apart (at most 12 snapshots, 14 during a run). An
  update = the run gave any package a new (or older) version, whatever the command. Everything else is an install or
  removal.
- **Names**, from `/usr/lib/oblio/snapshot-label` (`81oblio-snapshots`, after Debian's hook): `before an update
  (12 packages)`, `after installing cowsay`, `before removing htop`, `after an update (3 packages), unfinished`
  (dpkg left half done). The "before" is named straight away, so an update cut off by a power cut is still named and
  counted as an update. The label hook never fails: a failing `Pre-Install-Pkgs` hook stops apt.
- **Oblio trims itself** after each run (newest 3 pairs of each kind). snapper's own counts can't: `NUMBER_LIMIT`
  counts important snapshots too, so updates pushed installs out (tested). snapper's limits stay as the safety net:
  `NUMBER_LIMIT="2-14"`, `NUMBER_LIMIT_IMPORTANT="2-6"`, `SPACE_LIMIT="0.5"` (snapshots use at most half the disk),
  `FREE_LIMIT="0.2"` (a fifth stays free). Under pressure: the newest change and the newest update.
- Off on purpose: hourly/daily "timeline" snapshots, boot snapshots (`snapper-boot.timer`, which would push update
  snapshots out), `BACKGROUND_COMPARISON` (kept the config busy, so cleanup failed and snapshots piled up). btrfs quota
  is on (without it every apt run printed "quota not working").
- Cost measured: six snapshots after small updates, 147 MB together (each 0.2 to 48 MB on its own). Kernels and
  firmware cost more, bounded by the space limit.
- snapper's config is changed with `snapper set-config`, never by editing the file: its service keeps what it read.

## 2. Going back: `oblio-rollback`

For the person using it:
- **The system no longer starts**: boot menu → "Go back to before an update" → pick a snapshot. It starts read-only,
  with changes kept in memory until the next restart, and every login says so. Good? `sudo oblio-rollback`, restart.
- **It starts, but something went wrong**: `sudo oblio-rollback` lists the snapshots by name; give it the number.
  `oblio-update` prints the exact command after each update.

What goes back: programs, `/etc`, kernels, the boot menu, `/var/lib` (databases, VMs and containers kept there too; it
says so before asking). What stays: `/home`, `/root`, `/srv`, `/var/log`. The replaced system is kept as `@replaced`
until the next rollback. The boot loader on the EFI partition never goes back: Secure Boot only lets it move forward,
and a USB stick is the way out of a bad GRUB or shim update.

| Piece | Does |
|---|---|
| `/usr/lib/snapper/plugins/50-oblio` | snapper runs it after making or deleting a snapshot |
| `/usr/lib/oblio/snapshot-boot` | keeps each snapshot's kernels and menu in `/boot/snapshots/N` (hard links: no space until an update replaces them). When `/boot` runs low, the oldest give up their kernels first; the newest pair and the newest update's pair always keep theirs |
| `/etc/grub.d/11_oblio-snapshots` | the "Go back" entry, with the names |
| initramfs `oblio-snapshot` | a started snapshot is read-only, writes go to memory, `/boot` read-only |
| `/usr/bin/oblio-rollback` | swaps the snapshot's writable copy and `@` in one step; kernels and menu follow |
| `oblio-rollback-finish.service` | finishes a rollback cut off by a power cut, at the next start |

On any other disk layout (a normal Debian install) it all does nothing, and `oblio-rollback` says why.

Ways that don't work, tried:
- `snapper rollback` (openSUSE's way) reports success and changes nothing: Debian names the subvolume in `fstab`
  (`subvol=@`), so btrfs's default doesn't matter (Debian bug #932127). The manual page warns.
- `snapper undochange` across a kernel update **breaks the machine** on this layout: the old modules come back but not
  the old kernel in `/boot` (tested: emergency mode). `oblio-update` never prints it on Oblio's layout.

Proven in VMs: 88 power cuts at every step of a rollback (some with a second cut during the repair), each ending as the
untouched old system or the finished rollback; three real kernel updates then straight back; `/boot` low and full;
NVIDIA's driver rolled back and forward; Ctrl+C during a rollback (it finishes). The numbers: RELEASES (0.2, 0.4).

## 3. The disk layout (the installer makes it)

One layout for everyone, encrypted or not, so there is one path to test.

| Partition | | |
|---|---|---|
| EFI | 512 MB, vfat (or a shared existing one) | shim, GRUB |
| `/boot` | 2 GB, ext4, never encrypted | kernels, the menu, the snapshots' kernels |
| the rest | btrfs, inside LUKS2 (argon2id) if encrypted | subvolumes below |

| Subvolume | At | Why separate |
|---|---|---|
| `@` | `/` | the system: snapshotted and rolled back |
| `@home` | `/home` | your files never go back |
| `@root` | `/root` | the same, for root |
| `@log` | `/var/log` | you want to read why it broke |
| `@cache` | `/var/cache` | downloaded packages: no point snapshotting |
| `@tmp` | `/var/tmp` | temporary files |
| `@srv` | `/srv` | served data |
| `@snapshots` | `/.snapshots` | outside what it snapshots: needed by the rename |

Mount options `noatime,compress=zstd:1`. No swap partition (zram).

## 4. Open

- A friendlier undo inside `oblio-update` (`--undo`?).
- A desktop updater (PackageKit) goes through apt's library, so the hooks should run: to test with the desktop.
