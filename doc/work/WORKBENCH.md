# The workbench

How to work on Oblio with this repository: set up, build, and test in VMs. The README has the five-minute start; this
is the whole of it.

## 1. What it is, and what it touches

- `./wb` is the one command; everything else is in `lab/` (VMs and tests), `vm/` (the VM tool) and `lib/env` (where
  things are).
- **It changes nothing on your computer outside two folders**: the workbench itself (with Oblio's repositories cloned
  into `src/`, or next to it) and its data folder (`~/.local/share/oblio-workbench`: VM disks, sticks, caches, logs). It never uses
  sudo. Builds run in Debian containers (Docker); systems run in VMs (QEMU with KVM).
- Move things with settings (see `lib/env`): `OBLIO_WB_DATA` (the data folder), `OBLIO_SRC` (the clones: next
  to the workbench if `oblio-core` is there, else its `src/`),
  `OBLIO_LAB` (the lab), `OBLIO_VM_MAIN` (firmware, ssh key, the plain Debian VM).

```
oblio-workbench/                  ~/.local/share/oblio-workbench/
  wb                                vm/          Debian's VM firmware, the lab's ssh key, plain Debian VM
  lib/env                           lab/
  vm/oblio-vm, preseed.cfg            NAME/      one folder per lab VM (disk, UEFI variables, sockets, logs)
  lab/          VMs and tests         stick/     the test stick (oblio.iso)
  doc/          these docs            archive/   the local archive and its throwaway key
  src/          (not in git)          iso-cache/ downloaded Debian packages for stick builds
    oblio-core/                       logs/      what each step printed
    oblio-installer/
    oblio-archive/
```

## 2. Setting up

`./wb setup`:
1. Checks the computer: git, curl, GnuPG, bsdtar, rsync, python3, OpenSSH, QEMU, Docker; that `/dev/kvm` and Docker
   work for you. What's missing comes with the install command for your distribution (Debian/Ubuntu, Fedora,
   Arch/CachyOS, openSUSE). It never installs anything itself.
2. Clones `oblio-core`, `oblio-installer` and `oblio-archive` into `src/` (https; leaves existing clones alone).
3. Downloads Debian 13's netinst ISO and Debian's VM firmware, both verified (section 6), and makes the ssh key the
   lab's VMs trust. About 800 MB, once.

`./wb check` runs only the first step; `./wb status` shows the clones (branch, changes, last commit), the data folder's
size and the VMs running.

## 3. Building

| Command | Does | Result |
|---|---|---|
| `./wb build core` | `tools/deb-build` in oblio-core: a pinned Debian container, lintian as a gate | `src/oblio-core/build/*.deb` |
| `./wb build installer` | the installer's package | `src/oblio-installer/build/` |
| `./wb build stick` | the installer's package, a local archive holding core's build, and a test ISO from it with a serial console | `$OBLIO_LAB/stick/oblio.iso` |
| `./wb build iso` | the ISO exactly as a release builds it: Oblio's packages from the real archive, no serial console | `src/oblio-installer/build/` |

The test stick is what the lab installs from: it carries the packages you just built, not the released ones. The
release ISO has no serial console, so the lab's scripts can't drive it (they read and type on the serial line).

## 4. The lab

Every VM boots with **Secure Boot on**, from Debian's firmware with Microsoft's keys, like a normal PC. Each lab VM has
its own folder, disk and ssh port (from its name), all reachable only from this computer.

| Command | Does |
|---|---|
| `./wb install NAME ANSWERS` | a new VM NAME with an empty 30 GB disk, started from the test stick; the installer runs with `lab/install/ANSWERS`; then `lab/reachable` logs in once on its console and lets the lab's ssh in (Oblio itself has no ssh server). A NAME starting with `luks` makes `start` type the passphrase `oblio` (the `luks` answers) |
| `./wb start NAME [ENTRY]` | starts it, waits for ssh. ENTRY: start the boot menu's "Go back" line ENTRY (1 = newest) instead |
| `./wb ssh NAME [COMMAND]` | a shell or a command. The user is `oblio`; its login shell is fish, so send scripts as `./wb ssh NAME 'bash -s' < script` |
| `./wb stop NAME` | a clean power-off |
| `./wb clone FROM NEW` | NEW's disk starts as FROM's and keeps its changes apart (FROM stays as it was) |
| `./wb vms`, `./wb rm NAME` | list, delete |
| `./wb archive [DEB...]` | a local copy of Oblio's archive with these packages (default: core's build), signed with a throwaway lab key, checked the way apt reads it |
| `./wb update NAME FROM` | a clone of FROM adds the local archive and runs `oblio-update`, then checks the snapshots |
| `./wb try`, `./wb try installed` | the stick in a window, to go through the installer by hand; then the installed result |
| `./wb debian ...` | the plain Debian VM (`fetch`, `install`, `run`, `ssh`, `stop`, `save NAME`, `restore NAME`): Debian's own minimal install, the comparison point |

Answers files (`lab/install/`), each a set of the installer's choices: `plain` (a password with a colon, spaces, `$`
and `ö`), `luks` (encrypted, Romanian keyboard), `fr` (French keyboard and language, encrypted), `easy`, `win`
(next to a pretend Windows, in the free space). Helpers that run on the stick or the installed system: `check`
(everything the installer was responsible for), `prep` (lets the lab's ssh in: Oblio has no ssh server), `neighbour`
(makes a pretend other system on the disk), `wifi-ap` (a simulated Wi-Fi network), `fakecard` (a pretend NVIDIA card),
`refuse`, `refuse2` (choices that must be refused, disk unchanged), `inside`.

### Working on the desktop while it runs

`lab/live` is a VM with Oblio's desktop in it. You change the compositor or the shell here, and swap them in there.

| Command | Does |
|---|---|
| `./wb live new FROM` | makes it, once, from any installed Oblio (needs `./wb build core`). To start over: `./wb rm live` first |
| `./wb live` | opens it in a window. The desktop starts by itself. What you do in it stays, like on a real computer. The terminal you started it from waits: change the code, press Enter there, and it's in the VM |
| `./wb live swap` | the same as that Enter, from another terminal: builds what changed (as Debian programs, in a container) and puts it in, while it runs |
| `./wb live log` | what the desktop had to say since it started |
| `./wb live stop` | powers it off |

- Only what changed starts again. A new shell closes nothing. A new compositor closes the apps that can't reconnect: terminals and
  other Qt 6 apps can, Firefox can't.
- Code that doesn't build never gets there. A program that stops right after it starts gives way to the last one that worked.
- `oblio-session` holds the desktop together, so a new one waits until you log out.
- After a new compositor, the windows that come back are where they were. Several windows of one app with the same title can
  trade places.

Typical round after changing oblio-core:
```
./wb build core && ./wb build stick
./wb install a plain && ./wb start a && ./wb ssh a 'bash -s' < lab/install/check
./wb archive && ./wb update a2 a          # or: an older VM updating to what you built
```

## 5. The test scripts

Run any of them with `./wb lab PATH ARGS` (for example `./wb lab installer-tests/hard-disk cut-copy`). Most need a
test stick, some a base VM made first with `./wb install`. Each says at its top what it does.

| Area | Scripts | What they prove |
|---|---|---|
| The installer, by screen | `installer-tests/screens french\|russian\|wifi`, `after-screens`, `all-screens`, `person.py` (presses keys and reads the screen like a person), `keys.py` (for VMs without a serial port) | every screen, keyboard layouts, Wi-Fi, mistakes and going back |
| Next to other systems | `installer-tests/neighbours windows\|debian\|parts`, `after-neighbours` | the neighbour unchanged to the byte, both start |
| Disks that fail | `installer-tests/hard-disk CASE` | power cuts at each step, write and read errors, a disk that lies |
| Updating | `installer-tests/update NAME FROM`, `snapshot-tests/vm-update`, `vm-three`, `vm-more`, `in-vm-series`, `in-vm-check` | an older Oblio updates and goes back; snapshots named and kept 3 + 3 |
| Going back when it won't start | `bad-update` (breaks startup), `recover`, `cut-run`, `cut-luks`, `cut-twice` | rollback from the boot menu; power cuts at every step of a rollback |
| apt's hooks, snapper | `snapshot-tests/apt-hooks.sh`, `apt-hook-dump`, `snapper-counts.sh` (containers) | what apt tells a hook; snapper's limits |
| Other | `brand-case` (oblio-branding in a container), `laptop` (NVMe, Intel network card, no serial port), `ventoy-stick` (a Ventoy stick as a file), `build-disk` (Oblio's layout without the installer, via `lab build`) | |

These grew test by test while each release was made; they're the proof behind the numbers in the part docs. Making
them tidier (one `./wb test` that runs a standard set) is welcome work.

## 6. What the VM tool trusts

- **Debian's ISO**: `SHA512SUMS` must carry a good signature from the Debian CD signing key, pinned by fingerprint
  (`DF9B 9C49 EAA9 2984 3258 9D76 DA87 E80D 6294 BE9B`, checked against debian.org/CD/verify), and the ISO must match
  it. Only Debian 13 is accepted: when Debian 14 becomes "current", `fetch` stops and asks for the script to be
  updated on purpose.
- **The firmware**: Debian's `ovmf` package, because it ships UEFI variables with Microsoft's keys enrolled, which is
  what lets Debian's signed chain (shim → GRUB → kernel) run under Secure Boot. Checked through Debian's archive: the
  archive keyring comes from inside the verified ISO, it checks trixie's `InRelease`, which holds the hash of
  `Packages.xz`, which holds the hash of the `.deb`.
- **The plain Debian VM's install**: Debian's installer reads a preseed from an extra initrd. The firmware refuses to
  start Debian's kernel directly under Secure Boot (it needs shim in front), so that one boot runs without Secure Boot,
  on the same UEFI variables; every boot after enforces it.

## 7. Good to know

- The lab's passwords (`oblio`, `pa:ss $wörd`) and its ssh key are for throwaway VMs reachable only from this computer.
- `apt-get --assume-no` is *not* a dry run: when everything was named on the command line, apt installs without
  asking. Use `apt-get -s`.
- A VM's serial console is a socket (`console.sock` in its folder): `lab/console.py` waits for text and types, which is
  how the boot menu and the passphrase are driven. QEMU's monitor (`monitor.sock`) takes screenshots and key presses.
- Ports: lab VMs' ssh 2300-2799 (from the name), the plain Debian VM 2222, the local archive 8099 (8097 during
  `./wb update`), the installer's files for `install` 8098. All on 127.0.0.1.
- `lab build NAME plain|luks` (Oblio's layout made by script, not by the installer) needs the plain Debian VM installed
  and saved as `baseline`: `./wb debian install && ./wb debian save baseline`.
- Stick builds keep Debian's downloaded packages in `$OBLIO_LAB/iso-cache`, written by the build container as root.
  To delete the whole data folder without sudo: `docker run --rm -v "$OBLIO_WB_DATA":/d debian:trixie rm -rf /d/lab`,
  then remove the rest as yourself.
