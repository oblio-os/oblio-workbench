# oblio-workbench

Everything it takes to work on [Oblio](https://github.com/oblio-os): one clone, one command, and you can build
every part of it, install it into virtual machines with Secure Boot on, and test it the way its releases are tested.

```sh
git clone https://github.com/oblio-os/oblio-workbench ~/oblio
cd ~/oblio
./wb setup
```

That's all the setup there is. Reinstall your computer, clone again, and you're back where you were.

> **Oblio** is a calm, stable Linux distribution built on Debian 13, with its own desktop in the making. Today it's a
> complete base system: installed from a USB stick, updated from a signed archive, every update undoable.
> It's a development preview, and the desktop isn't stable yet: [how to change it](doc/work/DESKTOP.md).

## What you need

- A Linux computer with **virtualization on** (KVM) and about **40 GB free**. 8 GB of memory is enough; more lets you
  run several VMs at once.
- **Docker**, **QEMU**, git, curl, GnuPG, bsdtar, rsync, python3, OpenSSH. `./wb setup` checks all of them and prints
  the exact install command for Debian/Ubuntu, Fedora, Arch/CachyOS or openSUSE. It never installs anything itself and
  never uses sudo.

## What `./wb setup` does

1. Checks your computer (above), including that KVM and Docker work for your user.
2. Clones Oblio's repositories into `src/`: [oblio-core](https://github.com/oblio-os/oblio-core) (the system's
   packages), [oblio-installer](https://github.com/oblio-os/oblio-installer) (the installer and the ISO),
   [oblio-archive](https://github.com/oblio-os/oblio-archive) (the signed package archive).
3. Downloads Debian's VM firmware (with Microsoft's Secure Boot keys, as on a real PC) and Debian's installer image,
   both verified against Debian's signatures. About 800 MB, once.

Rather have the repositories side by side? Clone oblio-core next to this folder first: `./wb` then uses that place for
all of them instead of `src/`.

Nothing outside this folder, the repositories' folder and `~/.local/share/oblio-workbench` is touched.

## Your first round

```sh
./wb build core               # Oblio's system packages, in a clean Debian container (a few minutes)
./wb build stick              # a test USB stick (ISO) carrying what you just built (about 10 minutes)
./wb install first plain      # a new VM, installed from that stick with the answers in lab/install/plain
./wb start first              # start it, Secure Boot on
./wb ssh first                # and look around (user oblio)
```

Then change something in `src/oblio-core`, build again, and see it in a VM. `./wb help` lists every command;
`./wb status` shows where you are.

## What's here

| | |
|---|---|
| `wb` | the one command |
| `lab/` | the VMs and the tests: installing, updating, going back, power cuts, failing disks, other systems on the disk |
| `vm/` | the VM tool: QEMU with Debian's Secure Boot firmware |
| `doc/` | **Oblio's working docs**, part by part: how everything is built and why. Start with [doc/README.md](doc/README.md) |
| `AGENTS.md` | instructions for coding assistants working in this repository |
| `src/` | Oblio's repositories, cloned by `./wb setup` (not part of this repository) |

## Working on Oblio

- How each part works: [doc/](doc/README.md). How the workbench works: [doc/work/WORKBENCH.md](doc/work/WORKBENCH.md).
- The rules that come first: [doc/PRINCIPLES.md](doc/PRINCIPLES.md). The short version: test in VMs, never on your own
  machine; nothing is pushed or released without the maintainer's yes; no tool or vendor names in anything committed.
- Contributing, and making the workbench better: [CONTRIBUTING.md](CONTRIBUTING.md).

## License

GPL-3.0-or-later.
