# Tests: what's still open, and what could go wrong

Two lists, kept apart on purpose: **not tested** is what we don't know yet, **what could go wrong** is what we do know.
What passed is in the system docs and the release log.

How to use it: anything that couldn't be tested goes here the same day. Tested since? Delete the line (the result goes
in the system doc or the release log). Before every release, go through both lists and put what matters in the review.

## On real hardware (the maintainer)

Done so far: the spare laptop (NVIDIA, Secure Boot off), 0.3 (RELEASES).

### 0.4.1 on the laptop

- [ ] Disk health alerts reach Oblio: `printf 'DEVICESCAN -m root -M test -M exec /usr/share/smartmontools/smartd-runner\n' > /tmp/t.conf; sudo smartd -q onecheck -c /tmp/t.conf; journalctl -t oblio-disk-health` shows "smartd's test alert … reached Oblio"
- [ ] `sudo systemctl start oblio-disk-check` finishes; `cat /var/lib/oblio/disk-check` shows errors=0
- [ ] Wi-Fi: `ip link` shows a different address on two networks, the same one again on the first
- [ ] `nmcli networking connectivity` says full; at a hotel/airport Wi-Fi, NetworkManager notices the sign-in page
- [ ] Bluetooth still works
- [ ] `upower -d` gives the same battery % as `acpi -b`

### Installer 2026.12.22

- [ ] The stick (written straight, and through Ventoy) reaches its menu without "error: file '/boot/' not found"
- [ ] With Secure Boot on, it still starts

### Not yet possible

| What | Why a VM can't show it |
|---|---|
| Secure Boot **on** on a real computer, with the stick and after installing | every firmware treats it differently |
| Starting from `EFI/oblio` on real firmware (the `EFI/BOOT` fallback covers it in a VM) | some firmware only looks for names it knows |
| More computers than one laptop; function keys | hardware differs |
| A laptop with two graphics chips (the maintainer's own) | same |
| NVIDIA with Secure Boot on and a real card (approving the key works in a VM; the card works with Secure Boot off) | both need real hardware |
| A real Windows next to Oblio: its line in the boot menu starts it; BitLocker, its updates, its clock (Windows keeps local time, Oblio UTC) | a pretend Windows can't start |
| A power cut on a real disk, during a rollback and during an update | a VM's disk keeps everything it was sent; a real drive's cache may not |
| Encryption on a slow or small-memory machine: how long the passphrase takes | cryptsetup warned about memory in a 2 GB VM (it worked) |
| The installer: a real Wi-Fi card, a hidden network, several disks, the stick pulled out, a very slow disk, a laptop lid | needs the hardware |

## In a VM, not done yet

| What | When |
|---|---|
| A rollback across a new systemd | when Debian brings one |
| `/boot` with NVIDIA's driver over several real kernel updates (measured once: 15% used) | with the NVIDIA step |
| A real Debian security update announced by the greeting | when one is waiting |
| `oblio-update` answered by hand in a real terminal, with a package that asks a question | next time by hand |
| Renewing the archive key on an installed machine; what an expired key looks like | well before 2028-12 |
| Moving the archive to another address | when there's a domain |
| Third-party install scripts run for real (they were read, not run) | before Oblio 1 |
| Debian 13 → 14 | during forky's freeze, 2027 |
| A desktop updater (PackageKit) running apt: snapshots named the same | with the desktop |
| "Go back" from the boot menu on an installer-made VM (the lab drives menus over the serial line; done on the older layouts) | when the lab learns the screen |

## What could go wrong

| Risk | How bad | What we do |
|---|---|---|
| Firmware that only starts `EFI/BOOT` | Oblio stops at `grub>` | the installer copies `grub.cfg` there (BOOT 2) |
| Something expects "Debian GNU/Linux" as the name | one program confused | `ID=debian` covers everything found so far |
| A rollback also takes `/var/lib` back (databases, VMs, containers) | data changed since is gone from the running system | it says so first; the replaced system stays as `@replaced` until the next rollback; the manual page shows how to get files out |
| `snapper undochange` across a kernel update, on Oblio's layout | emergency mode | Oblio never suggests it there; the manual page warns; guides still mention it |
| `snapper rollback` | says it worked, does nothing | the manual page warns |
| Power cut in the steps right after a rollback's swap | the normal start may fail once | "Go back" in the boot menu starts and finishes it (tested) |
| Going back to before `oblio-rollback` (or a fix to it) existed | that system has the older tool | snapshots without the tool aren't offered in the menu |
| `/boot` runs full | the update stops with an error; the machine starts | the free-space check refuses first; the oldest snapshots give up their kernels |
| `/boot` isn't encrypted | someone holding the machine can change the startup image; files stay encrypted | accepted by the maintainer, 2026-12-19 |
| Going back to before NVIDIA's driver, when it was added by hand later | its key goes too: the blue screen again | added by the installer, the key is in every snapshot |
| The boot loader is never rolled back | a bad GRUB or shim update can't be undone from the menu | on purpose (Secure Boot); the stick is the way out |
| The signing subkey expires (2028-12-17) | machines refuse Oblio's updates | signing refuses within 6 months of it; renew and ship `oblio-keyring` before |
| The paper copies of the primary key are lost | no renewal: every machine needs a new key by hand | two copies, two places |
| No `Valid-Until` in the archive | someone in the middle can keep serving an old archive | open: needs scheduled re-signing |
| A normal Debian disk layout | a system that doesn't start can't be rolled back | needs the installer's layout |
| `dpkg -i` alone | no snapshot, no free-space check | the manual pages say `apt install ./file.deb` |
| Someone set snapper's `NUMBER_LIMIT` below 2-14 | installs' snapshots can go before their 3 | on purpose: their value stays theirs |
| A power cut mid-update leaves a lone "before" | it stays until snapper's limits age it out | named and counted as an update, startable |
| The disk check finds damage | on one disk btrfs repairs only its metadata, not file contents | the warning says plainly: copy your files |
