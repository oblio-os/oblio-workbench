# Installer

> **What it is:** how Oblio gets onto a computer: the ISO, the USB stick, the installer on it, and how an ISO is released.  
> **Lives in:** `oblio-installer`: `oblio-install`, `choices.sh`, `screens/`, `engine.sh`, `iso/`, `tools/`  
> **Connects to:** [Core](CORE.md) (what it installs) · [Boot](BOOT.md) · [Snapshots](SNAPSHOTS.md) (the layout) · [Archive](ARCHIVE.md) (vouches for each ISO)

## 1. The decisions behind it

- **Copy, don't download.** The stick starts Oblio itself, asks its questions, then copies itself to the disk: no
  internet needed, Wi-Fi that doesn't work yet doesn't matter, and what gets installed is exactly what was tested. An
  old stick needs `oblio-update` afterwards (the last screen says so). The stick doubles as a rescue stick.
- **Oblio's own text installer**, carried over from the Arch one (bash + gum). A graphical one likely comes with the
  desktop.
- **The installer is one closed thing**, separate from the system. It cleans up after itself: an installed system has
  no installer, no gum, no live-boot, no gdisk. Only `/var/log/oblio-install.log` stays (root only, no passwords, no
  network names).
- **It never enters the archive.** No installed system uses it. Each release builds its package and the ISO in the same
  run, from the same commit.
- **Release name = the date** (UTC): tag `v2026.12.22`, package version `2026.12.22`, ISO
  `oblio-installer-2026.12.22-amd64.iso`. Debian's packages are taken from snapshot.debian.org as they were that day.
  A new release is a new date: a fix to the installer, or just newer Debian packages and firmware. Two releases on one
  day can't exist.
- **gum** comes from the next Debian (13's 0.14 is too old: Esc does nothing in menus, and text fields can't tell it
  from Ctrl+C). It's one self-contained program, so the newer one runs on 13 as it is. Fetched while the ISO is built,
  checked by apt against Debian's signed index, on the stick only. No `oblio-backports` repository until the system
  itself needs a newer package (likely the desktop).

## 2. How it's made

| Part | Its job | Never |
|---|---|---|
| `choices.sh` | the choices, their defaults, what's allowed (written once, so screens and engine can't disagree) | changes anything |
| `screens/` | one file per screen, fills in the choices | touches the disk |
| `engine.sh` | carries the choices out | asks anything |
| `oblio-install` | joins them: screens or an answers file first, then the engine | |
| `stick/autostart.sh` | opens the installer on the stick's screen | |
| `iso/build`, `iso/inside` | the ISO, built in a pinned Debian container with `mmdebstrap` and `xorriso` (not `live-build`) | |
| `iso/source`, `iso/source-inside` | the source of everything on the ISO | |
| `tools/deb-build`, `tools/release` | the package; release checks and notes | |
| `.github/workflows/` | `build.yml` (every push), `iso.yml` (by hand, keeps nothing), `release.yml` (on a tag) | |

The stick: Debian's signed boot chain (shim, the CD GRUB `gcdx64`, Debian's kernel), `live-boot` starting a read-only
image. The signed GRUB finds the stick by `/.disk/info`; its EFI partition holds a three-line `grub.cfg` that finds
it, because Debian's CD GRUB looks for `/boot/grub` on the partition it started from (that was the "file '/boot/' not
found" message before 2026.12.22).

## 3. The screens

Wi-Fi (NetworkManager, can be skipped), keyboard, language and formats, time zone (also sets the Wi-Fi country), disk,
encryption, NVIDIA (only with such a card), optional parts, user, summary with "type the disk's name". Esc goes back,
Ctrl+C asks first, nothing is touched before the last check, an answers file runs it without questions (that's how it's
tested).

- **Encryption** starts on "nothing picked yet": one plain sentence for each choice. argon2id's memory is capped so a
  small machine can always unlock.
- **Passwords**: the user's, with a ticked box "Use the same password for root"; unticked, it asks for another. The
  emergency screen always has a password to log in with.
- **Keyboards without Latin letters** (Russian, Greek...): typing starts in US English, Alt+Shift switches, at the
  passphrase too. 17 of 589 layouts can't work before a desktop runs; the screen says so.
- **No kernel screen**: Debian's kernel.

## 4. The disk

Layout: [SNAPSHOTS 3](SNAPSHOTS.md). Three ways:

1. **Erase the whole disk** (24 GB or more).
2. **Use the free space** next to another system: `/boot` and the system go into the largest gap (24 GB or more).
   Shrinking Windows is done in Windows beforehand.
3. **Pick the partitions yourself** in cfdisk: EFI, `/boot` (1 GB or more), the system (20 GB or more).

Rules that protect a neighbour:
- A shared EFI partition is **never formatted**. Oblio adds only `EFI/oblio` (about 10 MB; 30 MB must be free).
- `EFI/BOOT` is only taken when empty or left by an Oblio that's gone; GRUB updates respect that.
- Two Oblios can't share an EFI partition (the second would take the first one's boot files over).
- **Other systems' swap is left alone**: systemd would use any swap partition on its disk (destroying a hibernated
  Windows session, and writing an encrypted Oblio's memory there unencrypted). `systemd-gpt-auto-generator` is off;
  everything Oblio mounts is in `fstab`.
- New partitions are named "Oblio-unfinished" until the end; the next try counts them as free.
- **Another system found: GRUB lists it** (os-prober on, as Debian's installer does), Windows included.
- The stick itself, even behind Ventoy's layer, is never offered.

## 5. After "install"

Partition, encrypt, subvolumes → copy the system (watched: a disk that disappears stops it within seconds) → remove
what only the stick needs, new machine id, new NVMe host ids, `99mmdebstrap` deleted (the image already has Debian's sources over https) →
`fstab`, `crypttab`, host name, language, keyboard, time zone, user, firewall, console font, Wi-Fi → GRUB, the extra
`EFI/BOOT/grub.cfg` → snapshots (`setup-snapshots`) → optional parts and NVIDIA, when online → **everything read back
from the disk** (btrfs checksums, Debian's for the kernel, the installer's for the rest of `/boot`) before it says
"installed". A failed install doesn't undo itself; the next try cleans up.

- **Optional parts and NVIDIA can never ruin an installation**: what fails is taken out again, and the last screen
  names it with the command to add it later. Without internet the screen says how to add them later.
- **NVIDIA**: only asked when Debian's list (`nvidia-detect`) knows the card; too old or too new (RTX 50), the open
  driver is used. With Secure Boot on, the last screen shows an 8-digit code for the blue MOK screen after the restart.
  The key is made before the first snapshot, so going back never loses it (only when the installer adds the driver).

Lessons:
- The installer runs in its own mounts (`unshare`), or the stick's services keep a hidden copy and the encrypted disk
  can't be closed.
- The machine id must be **empty** in the image, not "uninitialized" (that switches every default service on).
- The image must not carry anything of the machine that built it: `/etc/nvme/hostnqn` held the build PC's hardware id
  and `99mmdebstrap` switched off apt's freshness check (`Check-Valid-Until "false"`). Both found by building twice and
  comparing; both fixed.
- QEMU's graphics needs `bochs` at startup, or the passphrase prompt is unreadable.

## 6. What's on the image, and what isn't (audited 2026-12-21)

Every file on the stick that no package installed (1,644, made while building) was gone through, plus apt's settings,
keys, accounts, logs and what listens on the network:
- No private keys, no SSH host keys, no NVIDIA signing key: each computer makes its own at install.
- No account has a password on the stick; root is locked (autologin on the screen only).
- Nothing listens on the network while the stick runs. An installed system: nothing listening, firewall on, home
  folders private (700).
- Passwords reach the encryption and the accounts through a pipe, never as a command's argument; stored as yescrypt.
- No trace of the build machine (its id, its name, the user's name, the lab's addresses).

Measured: ISO about 944 MB, ~500 packages; in a VM an install takes 35 s (45 s encrypted); 1 GB of memory is enough.

## 7. A release

```
oblio-installer, tag vDATE               oblio-archive, lines added by hand              users
  builds package + ISO + source   ──►      "oblio-installer DATE FILE SHA256"    ──►      installer/SHA256SUMS
  publishes a pre-release (no key)         downloads each file, checks it, signs           + SHA256SUMS.sign
                                           (waits for the maintainer's approval)
```

- The signing key stays in `oblio-archive`; the installer's release only publishes files.
- The release page: the ISO, `.packages` (what's on it, starting `# debian: DAY`), the source in parts under 2 GiB
  with its list, `SHA256SUMS`. Pre-release, "development preview", immutable.
- The source: every Debian source package for exactly the versions on the ISO, including "Built-Using" (the kernel
  behind its signed copy, shim, GRUB, gum's Go libraries): 403 source packages, about 2.2 GB. The GPL asks this of
  whoever hands out the image; a link to Debian isn't enough.
- Costs: GitHub release files and public-repository runners are free; nothing can be charged without a payment method
  on `oblio-os`. If GitHub ever throttles downloads: a torrent or mirrors; the signed checksums work for an ISO from
  anywhere.

## 8. Repeatable builds

The same tag builds the same ISO, to the byte: GitHub's and the maintainer's PC's always matched (2026.12.21: `01295adc…`;
2026.12.22: `8c75ddae…`), and a stranger's fresh clone got the same.

Found on 2026-12-22: other copies of the same source (a `git archive`, a working folder, the lab's download cache)
gave other checksums, only because of file dates (dpkg and mksquashfs only lower dates newer than the release date;
older ones stay). Fixed (2026-12-22, `31bc105`; `oblio-core` `dc377a7`): every file gets the release date
(`mksquashfs -all-time`, and `touch` in `debian/rules`). Three copies (old dates with the download cache, 1 December,
now) then built the same package and the same ISO; the same for oblio-core's 11 packages. First in a release: the next one.

Known limits:
- **Rebuilding an old tag**: Debian's side is pinned by date forever, Oblio's isn't (`iso/build` takes Oblio's packages
  from `oblio-dev`, which keeps only the newest). Later: take them from their immutable GitHub releases at versions
  written in `iso/`.
- **An ISO for a day older than the build container** fails (apt would downgrade the container's own `perl-base`).
  Releases aren't affected; the lab's `OLD=YYYYMMDD ./wb lab build-stick` is. Later: tools from the container's day, Debian
  from the ISO's.

## 9. Not in the first version

Shrinking other systems, computers without UEFI, several disks or RAID, TPM unlocking, a repair menu (the stick has
the tools, by hand), a graphical installer, ARM. Checking a download on Windows isn't explained yet.
