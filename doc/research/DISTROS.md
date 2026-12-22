# How other distributions do it

Research behind Oblio's choices: what the big distributions set up, what Oblio took, and what it left and why.
Gathered 2026-12-21/22 from their current releases (files read in containers, values measured where possible).

## The base system, setting by setting (Oblio = 0.4.1)

| Area | Oblio | Ubuntu (Mint, Pop) | Fedora | Arch | openSUSE | CachyOS |
|---|---|---|---|---|---|---|
| Firewall | on, incoming dropped (IPv4+6) | ufw installed, **off** | on, but Workstation **opens ports 1025-65535** | none | on | — |
| Telemetry / crash upload | none | apport | — | none | none | none |
| ptrace (a program reading another's memory) | 1 | 1 | 0 | — | — | 1 |
| IPv6 temporary addresses | on | on | NM default | NM default | made, not preferred | — |
| kptr_restrict | 1 | 1 | — | — | 1 | 2 |
| vm.max_map_count (games) | 1048576 (Debian's) | 1048576 | 1048576 | 1048576 | — | — |
| inotify instances / watches | 1024 / 524 288 | 128 (Pop 1024) | default | 1024 / 524 288 | 8192 instances | — |
| zram | min(RAM/2, 4 GB), swappiness 60 | swap file (Pop: min(RAM, 16 GB), 180) | min(RAM, 8 GB), 60 | — | — | = RAM, 150 |
| systemd-oomd | Debian's | same | + system.slice 80% | — | — | + system.slice |
| Crash records | systemd-coredump, 3 days, 1 GB | apport | yes | yes | yes | yes, 3 days |
| Captive portal check | Debian's (network-test.debian.org) | yes | yes | yes | yes | — |
| Wi-Fi address per network | yes (`stable-ssid`) | no | **yes** | no | no | — |
| Wi-Fi country | from the hardware (right on the laptop) | not set | not set | not set | not set | from the time zone |
| btrfs check (scrub) | monthly | n/a | none | none | **monthly** | — |
| Snapshots | 3 updates + 3 installs, named | Mint: Timeshift | none | none | 50 + hourly | optional |
| Updates install by themselves | never | security fixes | no | no | no | no |
| Full disk during an update | refused before anything changes | — | **refused** ("needs 1240MB more space") | — | — | — |
| Debian's servers over | https | http | https | https | — | — |

(— : not set by the distribution, so the kernel's or systemd's default.)

Checked and already equal to Ubuntu's (audit, 2026-12-21): printk, link protections, mmap_min_addr, syncookies,
rp_filter, dmesg_restrict, unprivileged BPF off, fq_codel, AppArmor on, the journal kept across restarts, SSD TRIM
(fstrim.timer and btrfs `discard=async`), LUKS passing discards (as Ubuntu and Fedora).

## Taken (0.4.1)

inotify (Arch's values), crash records (as CachyOS), Wi-Fi address per network (Fedora), captive portal check (Debian's
package), monthly scrub (openSUSE), kptr_restrict (Ubuntu), bluez-firmware, IPv6 privacy (Ubuntu), ptrace 1 (Linux's
own default; Debian is alone at 0), os-prober next to another system (Debian's installer), the free-space check
(Fedora), https (Fedora, Arch). How each is built: parts/CORE 3, parts/UPDATES 4.

## Left, and why

- **Fedora's open high ports; Ubuntu's firewall off.**
- **Ubuntu's automatic installs and apport**: nothing installs by itself on Oblio.
- **CachyOS's tuning**: watchdogs off, `sysrq = 1` (every key combination for anyone at the keyboard), quiet kernel,
  Cloudflare/Google time servers, I/O scheduler rules. Speed for enthusiasts; Oblio is calm and safe first.
- **openSUSE's hourly snapshots**: only updates and installs.
- **zram size and swappiness**: skipped for now; measure on a 2-4 GB VM under memory pressure before choosing.
- **Authenticated time (NTS)**: only Ubuntu 25.10 does it, with its own servers; needs TCP 4460, which some networks
  block, so time could stop syncing.
- **memtest86+**: Debian's menu entry ignores Secure Boot, and the program isn't signed.
- **btrfs automatic reclaim**: only Bazzite, which calls it a temporary workaround.
- **systemd-resolved** (a DNS cache): Debian, Arch and Mint do without.
- **Shutdown waiting 90 s for a hung service** (only CachyOS shortens it): a desktop-phase question.

## For the desktop phase

udisks2 (USB sticks), fuse3 (AppImages), bolt (Thunderbolt), switcheroo-control (two graphics chips), sane-airscan and
hplip (scanners, HP printers), cifs-utils (Windows shares), gamemode, thermald (Intel), fwupd by default (Ubuntu),
Bazzite's gaming settings (BBR, split-lock), pipewire-jack.

## Developer kits (2026-12-22, their newest releases)

What each ships as its "tools for building software" group:

| Distribution | Group | Contents |
|---|---|---|
| Fedora 43 | development-tools | doxygen git patch patchutils subversion systemtap |
| Fedora 43 | c-development | automake binutils bison ccache cscope ctags elfutils flex gcc gcc-c++ gdb glibc-devel indent libtool ltrace make perf pkgconf strace valgrind |
| Arch | base-devel | autoconf automake binutils bison debugedit fakeroot file findutils flex gawk gcc gettext grep groff gzip libtool m4 make pacman patch pkgconf sed sudo texinfo which |
| openSUSE | devel_basis | autoconf automake binutils bison cpp flex gawk gcc gdbm-devel glibc-devel libtool m4 make makeinfo ncurses-devel patch binutils-devel gcc-c++ git gperf pkgconf sparse subversion |
| openSUSE | devel_C_C++ | + gcc-c++ libstdc++-devel; recommends boost-devel glibc-info ltrace swig valgrind |
| openSUSE | devel_python3 | black, devel, flake8, pip, pytest, requests, setuptools, tox, virtualenv |
| Ubuntu | build-essential | dpkg-dev g++ gcc libc6-dev make (ubuntu-dev-tools and devscripts are for packaging) |
| Oblio (Arch) | devtools | base-devel git paru rebuild-detector shellcheck clang clazy lua qemu-desktop edk2-ovmf archiso python-gobject |

In Debian 13: build-essential 12.12, git 2.47, gdb 16.3, strace 6.13, ltrace, valgrind 3.24, pkgconf 1.8, cmake 3.31,
meson 1.7, ninja 1.12, autoconf, automake, libtool, bison, flex, ccache 4.11, python3-dev, python3-venv, python3-pip
25.1, shellcheck 0.10, clang 19, lldb 19, linux-perf, manpages-dev, universal-ctags, gettext; Rust: cargo, rustc,
rust-src, rustfmt, rust-clippy all 1.85, or Debian's `rustup` 1.27 (which conflicts with those, and downloads current
Rust from rust-lang.org). All of that together: 216 packages, about 1.8 GB.
