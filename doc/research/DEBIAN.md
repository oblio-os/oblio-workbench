# How Debian works

What Oblio inherits by being built on Debian. Facts checked on 2026-12-18 (sources at the end).

## Three suites, one of them for users

| Suite | What it is | For Oblio |
|---|---|---|
| **stable** (now 13 "trixie") | Released every ~2 years. Versions are frozen at release; afterwards only security fixes and fixes for serious bugs go in. | The only base Oblio ships on. |
| **testing** (now "forky", the future 14) | Packages that spent some days in unstable without new serious bugs. Moves constantly until it freezes before a release. | Used only to prepare the next Oblio base, never on users' machines. |
| **unstable** ("sid") | Where new uploads land. | Never. |

Codenames stay with a release; "stable" moves. Oblio's sources should always name the codename (`trixie`), never
`stable`, so a new Debian release never upgrades anyone by surprise.

## What `apt upgrade` does on stable

Arch's `pacman -Syu` brings the newest version of everything. Debian stable doesn't:

- **Most packages keep the version they shipped with** for the whole release. A fix is *backported*: the security
  patch goes into the old version (`1.2.3-4` becomes `1.2.3-4+deb13u1`). The software doesn't change under you, only
  gets safer.
- **Security updates** come continuously from `security.debian.org` (trixie-security).
- **Point releases** (13.1, 13.2, ...) come about every two months: they bundle the fixes collected since the last one.
  They aren't new versions of Debian. Trixie's 2026 so far: 13.3 (Jan 10), 13.4 (Mar 14), 13.5 (May 16), 13.6 (Jul 11),
  13.7 (Sep 12), 13.8 (the newest on 2026-12-19).
- **A few exceptions follow upstream inside stable**, because old versions can't be kept secure: Firefox (Debian ships
  `firefox-esr`, Mozilla's Extended Support Release, and moves to the next ESR line when the old one ends), Thunderbird,
  and similar.
- `apt upgrade` installs those updates. `apt full-upgrade` may also add or remove packages to complete them. The move
  from one Debian release to the next (13 to 14) is a separate, deliberate step that nobody takes by accident.

So the honest answer to "do I get the yearly Firefox?": on plain Debian you get Firefox ESR, kept secure and updated
along the ESR line. The modern way stable distros give users current *apps* on a calm *base* is **Flatpak**
(Flathub): apps update on their own schedule, in their own sandbox, without touching the system. Mint, Pop!_OS and
Fedora's image-based editions all lean on this. (Where Flatpak fits in Oblio is a desktop-phase decision.)

## Backports

`trixie-backports` holds newer versions of selected packages, rebuilt for stable. Nothing comes from it unless asked
for (it has a low priority by default). The kernel is the important one: trixie shipped with Linux 6.12 (LTS), and
backports has carried 6.18, 6.19, 7.0, 7.1, 7.2 over 2026. Backports aren't covered by the security team the same way
stable is; each package is kept by whoever uploads it.

## How long a release lives

| Release | Full support | LTS (security, fewer architectures) | Extended LTS (paid, Freexian) |
|---|---|---|---|
| 13 trixie (released 2025-08-09) | until 2028-08-09 | until 2030-06-30 | until 2035-06-30 |
| 14 forky | freeze milestones 2027-03-15 (transitions, toolchain), 2027-04-15 (soft), 2027-05-15 (hard, key packages); full freeze not dated; release expected second half of 2027 | | |

## Components (archive areas)

`main` (free software), `contrib` (free, but needs non-free to work), `non-free`, and since Debian 12
`non-free-firmware`, which the official installer enables, so firmware for Wi-Fi, GPUs and sound is available out of
the box. Oblio needs `main` + `non-free-firmware` at least; `contrib` and `non-free` for NVIDIA's driver and a few
others.

## Things that matter for a derivative

- **Recommends.** apt installs a package's *Recommends* by default. That's Debian's biggest source of "how did all
  this get installed". Oblio's base is built from explicit lists, and each metapackage chooses what it depends on.
- **Conffiles.** A config file in `/etc` that a package owns. If the user (or a derivative) edited it, an upgrade stops
  and asks what to do. Drop-in folders avoid this.
- **Secure Boot.** Debian's chain is `shim-signed` (signed by Microsoft) → Debian-signed GRUB or systemd-boot →
  Debian-signed kernel. Stay on that chain and Secure Boot works without the user touching firmware settings.
  Out-of-tree modules built locally (DKMS, e.g. NVIDIA) need a key enrolled once through the MOK screen at boot.
- **Signed apt repositories** use a deb822 `.sources` file with `Signed-By:` pointing at the repository's own keyring
  (`apt-key` is gone).
- **Tools Debian builds with**: `debhelper`/`dh` (packaging), `sbuild` (builds in a clean chroot), `lintian` (policy
  checks), `piuparts` (installs, upgrades and removes a package in a clean system and checks nothing breaks),
  `autopkgtest` (tests against the installed package), `mmdebstrap` (builds a Debian system into a folder),
  `live-build` (live ISOs), `reprepro`/`aptly` (host an apt repository).

## Sources

- [Debian trixie release information](https://www.debian.org/releases/trixie/) (support dates)
- [Freexian: Debian 13 support](https://www.freexian.com/lts/extended/docs/debian-13-support/) (ELTS)
- [Debian 13 errata](https://www.debian.org/releases/trixie/errata.en.html) and [13.3 announcement](https://www.debian.org/News/2026/20260110) (point releases)
- [Forky freeze dates (How-To Geek)](https://www.howtogeek.com/debian-14-forky-hits-its-first-freeze-in-march-heres-what-it-means-for-you/)
- [trixie-backports kernel uploads (Debian tracker)](https://tracker.debian.org/news/1742478/accepted-linux-61911-1bpo131-source-into-stable-backports/)
- [systemd-boot in trixie](https://packages.debian.org/trixie/systemd-boot)
- [Debian wiki: NVIDIA drivers](https://wiki.debian.org/NvidiaGraphicsDrivers)
