# Updates

> **What it is:** how an Oblio machine updates, knows updates are waiting, and refuses an update that wouldn't fit.  
> **Lives in:** `oblio-core`: package `oblio-update` (`files/usr/bin/oblio-update`, `files/usr/lib/oblio/{update-check,space-check}`, `files/etc/apt/apt.conf.d/{50oblio-updates,79oblio-space}`, the fish greeting)  
> **Connects to:** [Snapshots](SNAPSHOTS.md) (every update is undoable) · [Archive](ARCHIVE.md) (where Oblio's updates come from) · [Core](CORE.md)

## 1. The rules

- **Nothing installs by itself**, not even security fixes. Package lists refresh once a day; the login greeting says
  when updates are waiting; the user runs `oblio-update` (or `sudo apt upgrade`).
- **Debian and Oblio update together**, always: a partial upgrade is the classic way to break Debian.
- **`oblio-update` is the official way, and plain apt is just as safe.** Snapshots, their names, the free-space check
  and the waiting count all hang on apt's hooks, so they happen whichever command runs (a desktop updater later too).
- **Feature releases come with the normal updates**, same channel. What's new is shown before the question.
- Not covered: the move to the next Debian (its own deliberate step), Flatpak and device firmware (later).

## 2. "Updates are waiting"

1. `/etc/apt/apt.conf.d/50oblio-updates` sets `APT::Periodic::Update-Package-Lists "1"`: Debian's own `apt-daily.timer`
   refreshes the lists once a day. Out of the box Debian does nothing there, so this line is Oblio's.
2. After every list refresh (even one where a source failed) and every dpkg run, `/usr/lib/oblio/update-check`
   simulates a full upgrade and writes `/var/lib/oblio/updates` (`total=`, `security=`, `checked=`). It never fails apt.
3. fish's greeting (`vendor_functions.d/fish_greeting.fish`), on login shells only (text console, ssh), in this order:
   - disk-check damage, in red (CORE 3);
   - smartd alerts of the last 30 days, in red, with `sudo smartctl -a DEV`;
   - nearly full: `/` under 2 GB, `/boot` under 300 MB;
   - `2 updates are waiting (1 for security). Install them with oblio-update.`

   Nothing to say: nothing printed. Terminals inside a desktop stay quiet (the desktop gets its own notice later).
   A user's own `fish_greeting` replaces Oblio's.

## 3. One run of `oblio-update`

0. Refuses inside a snapshot started from the boot menu (updates wouldn't last). Finishes what an interrupted run left
   (`dpkg --configure -a`); if that isn't enough, `apt-get -f install`, but only when it would remove nothing,
   otherwise it lists what would go and stops. Stops if `dpkg --audit` still finds anything.
1. Refreshes the lists (waits up to 5 minutes for apt's lock). A source that can't be read (Oblio's archive answering
   404) only warns: the rest, Debian's security fixes included, still updates.
2. If apt can't work out the updates (broken dependencies), shows apt's `E:` lines and the fix, never "up to date".
3. **Shows what's new first**: *Security fixes* / *Debian* / *Oblio*, each `old → new`; under each Oblio package its
   changelog since your version; new packages the updates bring (a new kernel); **what they REMOVE**, in red; what's no
   longer needed. Without snapshots it says the update can't be undone.
4. `Install? [Y/n]`. If the updates changed while you read, it stops: it installs exactly what it showed.
5. One apt run (`full-upgrade --autoremove`), so one snapshot pair. Config files you changed are kept; the new default
   is saved beside them as `.dpkg-dist` and listed.
6. Reports: the undo command (`sudo oblio-rollback N` on Oblio's layout, `sudo snapper undochange PRE..POST`
   elsewhere), and *Restart when you can* for a kernel, firmware, microcode, systemd, libc, dbus or NVIDIA package
   (Debian's kernels don't flag that themselves; only dbus writes `/run/reboot-required`).

## 4. The free-space check (before every apt run)

A full disk in the middle of an update left 100+ packages half installed in the lab. Fedora refuses before changing
anything; now Oblio does too.

- `/etc/apt/apt.conf.d/79oblio-space` runs `/usr/lib/oblio/space-check` in `DPkg::Pre-Install-Pkgs` (apt's
  version-3 list of what it's about to do). It adds up the unpacked size of every package, plus 10% and 100 MB,
  against the free space on `/`. With a kernel or anything that rebuilds the startup image, also `/boot`: the
  kernel's files plus the largest initrd × 1.1, plus 10 MB.
- Not enough: a plain message, the unused "before" snapshot deleted, exit 3, and apt stops before dpkg touches
  anything. Any other result lets apt go on, so a bug in the check can never block updates.
- Skip it once: `sudo apt -o Oblio::Space-Check=false ...`.
- `dpkg -i` on its own takes no hooks: no check, no snapshot. The manual pages say to use `apt install ./file.deb`.

