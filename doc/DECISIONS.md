# Decisions

What the maintainer has decided, by topic, as it stands today. Each line points to where the details live. When a decision
changes, the line is rewritten and the change goes in "Changed" at the bottom.

## Direction (2026-12-18)

| Decision | Where |
|---|---|
| Oblio is a calm, public distribution, for people done distro hopping. Stability first, efficiency second, newness last | PRINCIPLES |
| Base: Debian stable (13, trixie). Debian stays Debian: Oblio adds packages, never replaces Debian's; no testing or unstable on users' machines; configuration through drop-ins only | PRINCIPLES 7-8 |
| The core stands alone: a complete terminal system, no desktop forced | parts/CORE |
| Releases only when stable, never on a date, never disrupting the user | work/RELEASES |
| Desktop later: own compositor in Rust on Smithay; glass, desktop icons and optional title bars stay; config in one `~/.config/oblio/`, synced with Settings, nothing beyond it | PRINCIPLES 11-14 |
| The shell is a separate process with its own channel to the compositor: a problem in the shell never takes the session down (2026-12-22) | desktop/GOALS |
| The shell is drawn in QML with a Rust backend, bridged by CXX-Qt: stability first. Looked at again if the C++ around it keeps growing or panels misbehave on Debian's versions (2026-12-22) | desktop/QUESTIONS 1 |
| The compositor is called `oblio-compositor` (2026-12-22) | desktop/GOALS |
| The compositor draws with OpenGL ES through Smithay, with room for Vulkan later (2026-12-22) | desktop/COMPOSITOR |
| A desktop is fixed or infinite, and tiled or floating. Fixed is the default. Each keeps its own arrangement and order (2026-12-22) | desktop/SPACE |
| Infinite and tiled: space grows one screen at a time, the camera is free sideways and sticks to rows, down is more of the same desktop, and a minimap appears beyond the first screen (2026-12-22) | desktop/SPACE |
| Every arrangement shares the camera, input and drawing, and keeps its own arranging rules (2026-12-22) | desktop/SPACE |
| The window being used is in front of every other, whatever their modes (2026-12-22) | desktop/STEP-1 |
| One desktop covers every screen; a screen extends it or mirrors another (2026-12-22) | desktop/STEP-1 |
| A minimised window returns to its exact place, tiled too. With no window left, the keyboard goes to the desktop if icons are on (2026-12-22) | desktop/STEP-1 |
| The compositor's code is a local repository, `oblio-compositor`, for now; built with Rust from trixie-backports, in a container (2026-12-22) | desktop/STEP-1 |
| Order: recreate the old desktop first on one fixed screen, without its scrolling layout, then infinite and tiled, the free canvas last and only if it survives weeks of real use (2026-12-22) | desktop/SPACE |
| The overview can close, minimise, restore and move windows between desktops, with undo (2026-12-22) | desktop/COMPOSITOR |
| Super+Tab: a tap goes to the last window, holding shows the order opened (2026-12-22) | desktop/COMPOSITOR |
| Oblio's releases stay a terminal system until there's a desktop worth using; it's tried in VMs first, then on the test laptop (2026-12-22) | desktop/README |
| The desktop is planned in `doc/desktop/`, public like the other working docs (2026-12-22) | desktop/README |
| `oblio-arch/` is the reference; new work goes in the new structure | research/ARCH-REFERENCE |

## The core

| Decision | Where |
|---|---|
| Components are metapackages: `oblio-core` plus optional `oblio-printing`, `-firmware-updates`, `-controllers`, `-tablets`, `-devtools` | parts/CORE 2 |
| All consumer-hardware firmware in the core | parts/CORE 2 |
| fish is the users' login shell; root keeps bash; `/bin/sh` stays dash | parts/CORE |
| `micro` is the default editor; `nano` and `vim` installed too | parts/CORE 3 |
| NetworkManager, not iwd + networkd | parts/CORE 2 |
| ssh client only; the server is opt-in | parts/CORE 2 |
| No `mdadm` (software RAID) | parts/CORE 2 |
| Swap: zram only, no swap partition, no hibernation | parts/BOOT 1 |
| Recommends stay on (Debian's default) | parts/CORE 1 |
| No `oblio-settings` package: no settings until the desktop; the few system files ride in `oblio-core` | parts/CORE 3 |
| The usual home folders at the first login, in the user's language, without Templates | parts/CORE 3 |
| People see "Oblio", programs see Debian 13 (`ID=debian`), through `oblio-branding` | parts/BOOT 2 |
| Secure Boot out of the box through Debian's signed chain; GRUB; Limine dropped | parts/BOOT 1 |
| The boot menu in black and red (0.3) | parts/CORE |
| 0.4.1 (2026-12-21): inotify limits, crash records, Wi-Fi address per network, captive portal check, monthly disk check, kptr_restrict, bluez-firmware, IPv6 privacy, ptrace 1, locate in home, `~/.local/bin` in fish | research/DISTROS |
| 0.4.1: the free-space check before every apt run, oblio-update's repair, smartd alerts and a nearly-full warning at login, https for Debian's servers | parts/UPDATES and parts/SNAPSHOTS |
| Skipped on purpose: zram size changes (until measured), NTS, memtest86+, btrfs reclaim, systemd-resolved | research/DISTROS |
| `oblio-devtools` becomes a full developer kit: C/C++ build tools, debuggers and tracers, Python (venv, pip, pipx), shellcheck; Rust through Debian's `rustup` (recommended, not required: it conflicts with Debian's cargo); with the kit, perf works for your own programs (`perf_event_paranoid = 2`, Linux's default; Debian's is 3) | parts/DEVTOOLS |
| Package `Maintainer`: GitHub's no-reply address, never a public email | parts/CORE 1 |

## Updates and snapshots

| Decision | Where |
|---|---|
| Nothing installs by itself, not even security fixes; Oblio says when updates are waiting (login greeting) | parts/UPDATES 2 |
| `oblio-update` is the official way and covers everything apt knows (Debian and Oblio together); plain `apt upgrade` is just as safe | parts/UPDATES 1 |
| What's new is shown first, removals included, then one question | parts/UPDATES 3 |
| Feature releases come with the normal updates, same channel | work/RELEASES |
| snapper, not Timeshift | parts/SNAPSHOTS 1 |
| The last 3 updates and the last 3 installs/removals, kept apart and named; a space limit; no hourly or boot snapshots | parts/SNAPSHOTS 1 |
| `oblio-rollback`: go back from the boot menu or the running system, by renaming subvolumes | parts/SNAPSHOTS 2 |
| One disk layout for everyone: EFI 512 MB, ext4 `/boot` 2 GB (unencrypted, accepted), the rest btrfs (in LUKS2 if encrypted) | parts/SNAPSHOTS 3 |

## The installer

| Decision | Where |
|---|---|
| Oblio's own text installer, from the Arch one; graphical later, with the desktop | parts/INSTALLER 1 |
| It copies the system from the stick: no internet needed | parts/INSTALLER 1 |
| One closed thing, separate from the system; cleans up after itself; never in the archive | parts/INSTALLER 1 |
| No separate `oblio-iso`: the ISO, the stick and the installer all live in `oblio-installer` | work/REPOS |
| Releases named by date; Debian's packages from snapshot.debian.org of that day; the source of everything published with each ISO | parts/INSTALLER 1, 7 |
| The archive key vouches for each ISO, after the maintainer approves | parts/ARCHIVE |
| Screens only ask, the engine only installs | parts/INSTALLER 2 |
| Three ways to use a disk: erase, free space, own partitions; encryption has no default; no kernel question | parts/INSTALLER 3-4 |
| One password, with a ticked box "Use the same password for root" | parts/INSTALLER 3 |
| Optional parts all ticked the first time; NVIDIA only with such a card; neither can ruin an install; everything read back before "installed" | parts/INSTALLER 5 |
| Another system on the disk: GRUB lists it (os-prober on, as Debian's installer does) | parts/INSTALLER 4 |
| gum from the next Debian, checked by apt, on the stick only; no `oblio-backports` yet | parts/INSTALLER 1 |
| No fees: free GitHub only | parts/INSTALLER 7 |

## Archive, repositories, releases

| Decision | Where |
|---|---|
| GitHub organization `oblio-os`; several repositories, split only when earned | work/REPOS |
| Archive: `apt-ftparchive` from channel files in git; packages built once as immutable release assets; GitHub Pages | parts/ARCHIVE |
| Key: Ed25519 certify-only primary on paper only (no hardware key); Ed25519 signing subkey only in GitHub's secret | parts/ARCHIVE 3 |
| Channels: `oblio-stable` for every machine, each version approved; `oblio-next` for the newest work, built without approval, in an archive of its own with its own key. `oblio-update` only ever installs stable | parts/ARCHIVE 2 |
| No domain for now: github.io, moved later through `oblio-apt-source` | parts/ARCHIVE 4 |
| Two kinds of docs. The **working docs** (how Oblio is built, every part of it) are public now, in `oblio-workbench`'s `doc/`, kept current with every change across all repositories. **User docs** (how to use Oblio) come later, at the front of the OS, once there's something solid | work/REPOS |
| `oblio-workbench`: its own public repository, the standard way in for anyone working on Oblio: clone, `./wb setup`, ready. README, CONTRIBUTING, a vendor-neutral AGENTS.md; anyone can extend it | work/REPOS |
| The line: `oblio-devtools` (apt package) is for building *your* software on Oblio; `oblio-workbench` (git repository) is for working on *Oblio* | work/REPOS |
| The old `tudorblank/oblio` is retired | work/REPOS |
| Every push, tag, release, channel change, repository creation or setting: built and tested locally, a review, the maintainer's yes, one step at a time | PRINCIPLES, work/RELEASING |
| No footprints: only tudorblank in commits, no tool or vendor names anywhere | PRINCIPLES |

## Open

| Question | Notes |
|---|---|
| Kernel for new hardware | proposed: Debian's stable kernel, the backports one offered when hardware needs it, the stable one kept as fallback (like Ubuntu's HWE, Mint's picker) |
| First public base: trixie or forky | decide around forky's freeze, spring 2027 (work/RELEASES) |
| zram size and swappiness | measure first (research/DISTROS) |
| `Valid-Until` for the archive | needs scheduled re-signing (parts/ARCHIVE 5) |
| A friendlier undo (`oblio-update --undo`?) | parts/SNAPSHOTS 4 |
| cron: keep Debian's default? | low priority |
| Domain, CDN | later |
| The details of the infinite desktop: reaching other desktops, when space goes away, switching to fixed | desktop/SPACE |
| Flatpak's place | desktop phase |

## Changed

| When | From | To |
|---|---|---|
| 2026-12-22 | Graphics through wgpu | OpenGL ES through Smithay |
| 2026-12-22 | No public docs until the foundation exists | working docs public in `oblio-workbench`; user docs later |
| 2026-12-22 | `oblio-devtools` = build-essential and git | a full developer kit, Rust through rustup |
| 2026-12-21 | os-prober off: other systems only from the firmware's boot menu | on when the installer finds another system (0.4.1 installer) |
| 2026-12-21 | Snapshots: the last 3 apt runs | the last 3 updates and the last 3 installs, named (0.4) |
| 2026-12-21 | A separate `oblio-iso` repository | inside `oblio-installer` |
| 2026-12-20 | Root account locked | one password with a "same for root" box |
| 2026-12-19 | `ID=oblio`, `ID_LIKE=debian` | `ID=debian`, the name through `oblio-branding` |
| 2026-12-19 | An `oblio-settings` package | none until the desktop |
| 2026-12-24 | `oblio-dev` for machines, `oblio-testing` for previews, `oblio-1` later | `oblio-stable` and `oblio-next` |
| 2026-12-18 | An `oblio-1` channel from the start | removed until Oblio 1 is close |
