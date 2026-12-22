# Core

> **What it is:** the base system: what every Oblio machine runs, before or without a desktop. The packages, and the few system files Oblio adds.  
> **Lives in:** `oblio-core`: `debian/control`, `files/`  
> **Connects to:** [Boot](BOOT.md) · [Updates](UPDATES.md) · [Snapshots](SNAPSHOTS.md) · [Devtools](DEVTOOLS.md) · [Archive](ARCHIVE.md)

## 1. How it's shaped

- **Metapackages.** `oblio-core` is a package that only depends on others. Something new in the core arrives as a new
  dependency in an update. Dropping a dependency doesn't remove the package from machines, so a removal needs its own
  step in the release that drops it.
- **Drop-ins, never edits** (PRINCIPLES 8). Oblio's system files are its own files in `conf.d`-style folders. Two of
  `base-files`' files are diverted, which is the only exception ([BOOT 2](BOOT.md)).
- **Recommends on** for people's own installs (Debian's default). The laptop sound configs (`alsa-ucm-conf`,
  `alsa-topology-conf`) are explicit dependencies, so they never hang on that setting.
- **Package `Maintainer`**: `tudorblank <118472364+tudorblank@users.noreply.github.com>`, never a public email.

## 2. The packages

| Package | What it is |
|---|---|
| `oblio-core` | the base system: the groups below, plus the system files in section 3. Conflicts with `ifupdown` (NetworkManager does that job) |
| `oblio-update` | the update command, the "updates are waiting" count, the free-space check before every apt run, the login greeting: [UPDATES](UPDATES.md) and [SNAPSHOTS](SNAPSHOTS.md) |
| `oblio-rollback` | snapshot names, the 3 + 3 policy, "Go back" in the boot menu, `oblio-rollback`: [UPDATES](UPDATES.md) and [SNAPSHOTS](SNAPSHOTS.md) |
| `oblio-branding` | the name Oblio: os-release, the login screen, the boot menu's colours ([BOOT 2](BOOT.md)) |
| `oblio-keyring` | the public Oblio Archive Key, `/usr/share/keyrings/oblio-archive-keyring.pgp` |
| `oblio-apt-source` | `/etc/apt/sources.list.d/oblio.sources` (https, `Suites: oblio-dev`, `Signed-By` the keyring). A separate package because only `*-apt-source` packages may add apt sources (Debian's rule, lintian checks it). Depends on `ca-certificates`: a bare Debian can't use https without it |
| `oblio-printing` | `cups ipp-usb avahi-daemon libnss-mdns` |
| `oblio-firmware-updates` | `fwupd` |
| `oblio-controllers` | `steam-devices` |
| `oblio-tablets` | `libwacom-common` |
| `oblio-devtools` | the developer kit: [DEVTOOLS](DEVTOOLS.md) |

The last five are the installer's optional parts (all ticked the first time); anyone can add them later with `apt`.

### What `oblio-core` depends on

| Group | Packages |
|---|---|
| System | `sudo fish micro nano vim less man-db manpages bash-completion xdg-user-dirs console-setup locales systemd-oomd systemd-zram-generator systemd-coredump` |
| Firmware | `firmware-linux-free firmware-misc-nonfree firmware-amd-graphics firmware-intel-graphics firmware-intel-misc firmware-intel-sound firmware-nvidia-graphics firmware-nvidia-gsp firmware-iwlwifi firmware-realtek firmware-atheros firmware-brcm80211 firmware-mediatek firmware-libertas firmware-cirrus firmware-sof-signed firmware-ath9k-htc firmware-carl9170 bluez-firmware amd64-microcode intel-microcode` |
| Boot | `linux-image-amd64 grub-efi-amd64 grub-efi-amd64-signed shim-signed efibootmgr mokutil initramfs-tools cryptsetup cryptsetup-initramfs btrfs-progs snapper` |
| Network | `network-manager network-manager-config-connectivity-debian wpasupplicant iw wireless-regdb modemmanager usb-modeswitch ufw openssh-client iputils-ping bind9-dnsutils ca-certificates curl wget systemd-timesyncd` |
| Bluetooth, audio | `bluez pipewire pipewire-pulse pipewire-alsa wireplumber rtkit alsa-utils alsa-ucm-conf alsa-topology-conf` |
| Hardware | `power-profiles-daemon upower acpi usbutils pciutils smartmontools nvme-cli hdparm ethtool dmidecode hwinfo` |
| Other disks | `dosfstools exfatprogs ntfs-3g xfsprogs f2fs-tools jfsutils nilfs-tools mtools lvm2 fsarchiver` |
| Tools | `unzip zip 7zip rsync ripgrep plocate duf pv btop fastfetch tealdeer command-not-found lsb-release` |

Why some of these:
- **All consumer firmware** (about 630 MB, two thirds of the core): a new laptop's Wi-Fi, any GPU, laptop sound amps,
  cheap USB Wi-Fi sticks work on the first start, and swapping hardware never breaks the system. Left out: server
  network cards, TV tuners, very old Intel Wi-Fi (`firmware-ipw2x00`, which asks to accept a licence during install).
- **`grub-efi-amd64`** next to the signed GRUB: it's what copies GRUB's updates to the EFI partition.
- **`openssh-client` only.** Debian switches the ssh server on as soon as it's installed; a calm default opens no door.
- **NetworkManager** instead of iwd + networkd: VPNs, company Wi-Fi (802.1X), hotel sign-in pages, hotspots, mobile
  modems, `nmtui` without a desktop, and what every guide and desktop expects.
- **No `mdadm`** (software RAID), no `dmraid`, no `unattended-upgrades` (nothing installs by itself).
- Not in Debian, so dropped from the Arch version: ananicy-cpp, CachyOS's mirror tools, x86-64-v3 builds, the BORE
  kernel (they'd mean forking Debian or leaving its signed kernel).

## 3. Oblio's system files (in `oblio-core`)

| File | Does |
|---|---|
| `/etc/NetworkManager/conf.d/oblio.conf` | `plugins=keyfile`: NetworkManager manages every device, never reads `/etc/network/interfaces` |
| `/usr/lib/NetworkManager/conf.d/oblio-ipv6-privacy.conf` | temporary IPv6 addresses (`ip6-privacy=2`), as Ubuntu, Windows and macOS |
| `/usr/lib/NetworkManager/conf.d/oblio-wifi-mac.conf` | a different Wi-Fi address on every network, the same one each time on the same network (`stable-ssid`, as Fedora) |
| `/etc/profile.d/oblio-editor.sh`, `vendor_conf.d/oblio-editor.fish` | `EDITOR=micro` unless already set |
| `/etc/profile.d/oblio-path.sh`, `vendor_conf.d/oblio-path.fish` | `/usr/sbin` for normal users (so `reboot`, `poweroff` are found; logind lets them run without a password); fish also adds `~/bin` and `~/.local/bin` when they exist |
| `/usr/lib/sysctl.d/60-oblio-ptrace.conf` | `ptrace_scope = 1`: a program can't read another one's memory (Linux's own default; Debian patches it to 0). `gdb -p` / `strace -p` on a running program need sudo |
| `/usr/lib/sysctl.d/60-oblio-inotify.conf` | 1024 instances / 524 288 watches (Arch's values since 2018): file watching for editors, sync tools, file managers |
| `/usr/lib/sysctl.d/60-oblio-kernel-pointers.conf` | `kptr_restrict = 1`: kernel addresses hidden from normal users |
| `/usr/lib/systemd/coredump.conf.d/oblio.conf`, `tmpfiles.d/oblio-coredump.conf` | crash records (`coredumpctl`), at most 1 GB, deleted after 3 days |
| `/usr/lib/systemd/system/plocate-updatedb.service.d/oblio.conf` | `locate` indexes /home and the other subvolumes (Debian mistakes btrfs subvolumes for bind mounts), never `/.snapshots` |
| `/usr/lib/oblio/disk-check` + `oblio-disk-check.timer` | monthly btrfs scrub, on AC power, at idle priority; result in `/var/lib/oblio/disk-check`; the greeting warns in red |
| `/etc/smartmontools/run.d/60oblio-disk-health` | smartd's disk alerts go to `/var/lib/oblio/disk-health` instead of mail (there's no mail on Oblio); the greeting shows those of the last 30 days |
| `/usr/lib/oblio/home-folders` + a user service | the usual home folders at the first login, in the user's language, without Templates; removed ones stay removed |
| `/usr/lib/oblio/setup-snapshots`, `/usr/share/snapper/config-templates/oblio` | snapshots for `/` on btrfs: the installer calls it; `oblio-core`'s first install does too |

Lessons that decide where a file goes:
- **NetworkManager reads `/usr/lib/.../conf.d` before Debian's own `NetworkManager.conf`**, so a `/usr/lib` file lost
  to Debian's `plugins=ifupdown,keyfile` and the network stayed down. That one file lives in `/etc/.../conf.d`, which
  is read after. "`/usr/lib` is the vendor layer" isn't true everywhere: check which folder each program reads last.
- zram, swappiness, journald: Debian's defaults, until a measurement says otherwise (zram is min(RAM/2, 4 GB)).

## 4. Measured

| | Plain Debian 13 minimal (2026-12-19) | Draft core (2026-12-19) | Fresh 0.4 install (2026-12-21) |
|---|---|---|---|
| Packages | 247 | 480 | |
| Disk used | 1.0 GB | 2.3 GB | |
| Boot | 3.96 s | 4.08 s | 5.6 s |
| Memory used after boot | 236 MB | 296 MB | |
| Failed units | 0 | 0 | 0 |

VM: 4 vCPU, 2 GB, Secure Boot on. A full comparison with the Arch core (idle CPU wakeups, install size, same VM) hasn't
been done: no "fast" claim until it is.

How Oblio compares with other big distros, setting by setting: [research/DISTROS](../research/DISTROS.md).
