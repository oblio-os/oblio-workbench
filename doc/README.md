# Oblio, part by part

These are Oblio's **working docs**: how every part of Oblio is built, why, and how it's tested. They're for anyone
working on Oblio, and they're kept current with every change in every repository. (Docs for people *using* Oblio
will come later, with the system itself.)

Oblio is a calm, stable, public Linux distribution built on Debian 13, with its own Rust desktop to come. Today it's
a complete base system: installed from a USB stick, updated from a signed archive, and every update can be undone.

## The body

```
                    ┌──────────────┐   ISO on a USB stick    ┌──────────────────────── an Oblio machine ──────────────┐
                    │  INSTALLER   │ ──────────────────────► │                                                        │
                    │ the stick,   │   copies the system,    │   BOOT         Secure Boot, GRUB, kernel, the name      │
                    │ the screens  │   makes the disk layout │     │                                                  │
                    └──────▲───────┘                         │   CORE         the packages, Oblio's system files       │
                           │ vouches for each ISO            │     │            ├── DEVTOOLS (optional developer kit)  │
                    ┌──────┴───────┐   signed packages       │   UPDATES      oblio-update, "updates are waiting",     │
                    │   ARCHIVE    │ ──────────────────────► │     │            the free-space check                  │
                    │ channels,    │   apt, every day        │   SNAPSHOTS    every update and install undoable,       │
                    │ the key      │                         │                "Go back" in the boot menu              │
                    └──────▲───────┘                         └────────────────────────────────────────────────────────┘
                           │ released packages
                    oblio-core's releases
```

| Part | What it does | Lives in |
|---|---|---|
| [CORE](parts/CORE.md) | the base system: packages, firmware, Oblio's few system files | `oblio-core` |
| [BOOT](parts/BOOT.md) | starting the machine: Secure Boot, GRUB, kernel, NVIDIA, encryption, the name people see | `oblio-core` (`oblio-branding`) |
| [UPDATES](parts/UPDATES.md) | updating, knowing updates are waiting, refusing what wouldn't fit | `oblio-core` (`oblio-update`) |
| [SNAPSHOTS](parts/SNAPSHOTS.md) | undoing any update or install, even one that won't start; the disk layout | `oblio-core` (`oblio-rollback`) |
| [INSTALLER](parts/INSTALLER.md) | the ISO, the USB stick, the installer, ISO releases | `oblio-installer` |
| [ARCHIVE](parts/ARCHIVE.md) | where packages live, how machines trust them, the key | `oblio-archive` |
| [DEVTOOLS](parts/DEVTOOLS.md) | the developer kit for people building their own software on Oblio | `oblio-core` (`oblio-devtools`) |

Every part doc has the same shape: what it is, where its code lives, which parts it connects to, then how it works,
what was proven and what's open.

## Around the parts

| | |
|---|---|
| [PRINCIPLES](PRINCIPLES.md) | the hard rules, what Oblio is, how the work is done |
| [DECISIONS](DECISIONS.md) | everything decided, by topic; what's open; what changed |
| **work/** | **how the work is done** |
| [DESKTOP](work/DESKTOP.md) | changing the desktop on a computer that runs Oblio, and going back to the official one |
| [WORKBENCH](work/WORKBENCH.md) | this repository: setting up, building, the lab, the test scripts |
| [REPOS](work/REPOS.md) | Oblio's repositories and their settings |
| [RELEASING](work/RELEASING.md) | the steps for each kind of release, the footprint check |
| [RELEASES](work/RELEASES.md) | what went out and how it was checked; the release model |
| [TEST](work/TEST.md) | what isn't tested yet, what could go wrong, checklists for real hardware |
| **desktop/** | **[the desktop](desktop/README.md)**: goals, open questions, ideas. A plan, not built yet |
| **research/** | **facts behind the choices** |
| [DISTROS](research/DISTROS.md) | what other distributions do, what Oblio took and left |
| [DEBIAN](research/DEBIAN.md) | how Debian works: suites, updates, backports, support |
| [ARCH-REFERENCE](research/ARCH-REFERENCE.md) | where things were in the old Arch-based Oblio, for the desktop phase |
| **history/** | [TIMELINE](history/TIMELINE.md): how Oblio got here |

## Where things stand (2026-12-22)

- Released: oblio-core **0.4.1** (channel `oblio-dev`, now `oblio-stable`), installer **2026.12.22**.
- Built, not released: builds repeatable from any copy of the source; the full developer kit (0.4.2).
- Next: real-hardware checks (work/TEST), then the desktop phase.

## Keeping them true

- **A change to any part updates its doc in the same piece of work.** New behaviour, a new file, a new limit, a test
  result: into the part's doc. Something decided: DECISIONS. Something released: work/RELEASES. Something that couldn't
  be tested: work/TEST, the same day.
- A doc describes what *is*. When something planned gets built, the plan is rewritten as a description; old plans are
  deleted, not kept (git keeps them). `desktop/` is where the one current plan lives until then.
- Every claim about the code is checked against the code. Every number says how it was measured.
- A new part of Oblio gets a new file in `parts/`, with the same header, and a line in the table above.
