# Releases

What went out, when, and how it was checked. Newest first. How to make one: [RELEASING](RELEASING.md). Each release's
full list of changes is its `debian/changelog` entry.

## The model

| Layer | What | How often | Reaches the user |
|---|---|---|---|
| Fixes | Debian's security and bug fixes, Oblio's fixes | continuously | waiting for the user (`oblio-update`); nothing installs by itself |
| Oblio feature releases | new features and defaults, same Debian | when ready, never on a date | with the normal updates; what's new shown before the question |
| Base releases | the next Debian (trixie → forky) | every ~2 years, following Debian | some months after Debian's release, after its first point releases |

Close to Mint's model. Each base release supported until the next one has been out a while (proposed: 12 months
overlap). Debian facts behind this: [research/DEBIAN](../research/DEBIAN.md).

## oblio-installer 2026.12.22 (2026-12-22, pre-release)

Installs 0.4.1; Windows in the boot menu; locate's index on the first day; https for Debian; the stick's
"file '/boot/' not found" fixed.
- Lab: plain install with Secure Boot on (0.4.1, https, locate, no failed units); next to a pretend Windows (menu shows
  "Windows Boot Manager (on /dev/vda1)"). The final build against the previous release: only Oblio's changes and one
  Debian update (sudo) differ.
- From `7399203`; GitHub's ISO `8c75ddae…f39e` = a fresh clone built here with no cache.
- Archive `593d63f` vouches for it (approved). The README's check as a stranger: good signature, 10 files, OK.
- Found: other copies of the source build other checksums (file dates only): parts/INSTALLER 8.

## oblio-core 0.4.1 (2026-12-21)

The audit's fixes and both rounds of distro research (research/DISTROS): Oblio's archive failing no longer stops
Debian's updates; locate finds home; `~/.local/bin` in fish; temporary IPv6 addresses; ptrace 1; inotify; crash
records; Wi-Fi address per network; captive portal check; monthly disk check; kptr_restrict; bluez-firmware; the
free-space check before every apt run; oblio-update's repair and honest errors; smartd alerts and a nearly-full
warning at login.
- Lab: every change proven (full disk refused with 0 broken instead of 114; Wi-Fi address per network with simulated
  Wi-Fi; disk damage found and shown; and so on). Fresh install from the stick with all of it.
- `0e941af`, tag v0.4.1, 11 packages; a clean build of the tag = GitHub's, 11 of 11.
- Archive `182cbd7` (approved). Live: apt's candidate 0.4.1.

## oblio-installer 2026.12.21 (2026-12-21, the first public ISO)

- GitHub's ISO = the tag built here (`01295adc…`). Source: 403 source packages, all complete.
- The released ISO on a laptop-like VM, Secure Boot on: encrypted install typed on the screen, starts, nothing failed.
- The stranger's test (Debian 13, Ubuntu 24.04, Fedora 41 containers): found that the notes skipped getting the key
  and the README didn't say where to run the check; both fixed.

## oblio-core 0.4 (2026-12-21)

Snapshots: the last 3 updates and the last 3 installs kept apart, with names; `upower`.
- Lab: every kind of apt run, a failing package, a run cut off, 0.3 and 0.2 machines updating to it.
- Found while preparing: `test-archive` copied the real `installers` list into its pretend release; fixed.

## oblio-core 0.3 (2026-12-20)

The installer's needs (setup-snapshots, home folders), the name Oblio (`oblio-branding`), the black and red boot menu,
`reboot`/`poweroff` for normal users.
- Lab: 0.2 → 0.3 on every layout; 0.1 → 0.3; back to 0.2 and forward; removing Oblio's packages brings Debian back.
- **The first real computer**: the maintainer's spare laptop (NVIDIA, Secure Boot off), from a Ventoy stick: installs, starts,
  updates, `nvidia-smi` works, going back works. Found: `reboot` "didn't exist" for a normal user (Debian keeps it in
  `/usr/sbin`); fixed in 0.3.

## oblio-core 0.2 (2026-12-19)

`oblio-rollback`: go back to before an update from the boot menu. Oblio's disk layout. oblio-update finishes
half-installed packages. 88 power cuts during rollbacks (SNAPSHOTS' tests). The first real update through the archive:
0.1 → 0.2 with `oblio-update`.

## oblio-core 0.1 (2026-12-18)

The first release: 9 packages. From plain Debian through the live archive: `apt install oblio-core`, 271 new packages,
after a restart network up, Secure Boot on, nothing failed.

## Open

- **First public base: trixie or forky.** Forky is expected in the second half of 2027. If Oblio 1 (with the desktop)
  lands near then, launching on forky may be better; the move during development is also the first real test of the
  upgrade path. Decide around forky's freeze (spring 2027).
- Version names: numbers (Oblio 1, 1.1, 2), maybe codenames.
- Dev builds between releases (`1.1~dev20261219.1` sorts before `1.1`): not used so far; every build that went out was
  a release.
