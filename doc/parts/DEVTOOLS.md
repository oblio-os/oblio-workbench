# Devtools

> **What it is:** the developer kit: everything someone using Oblio needs to write and build their own software. One
> package, `oblio-devtools`, offered in the installer ("Tools for building software") and installable any time.  
> **Lives in:** `oblio-core`: package `oblio-devtools` in `debian/control`, `files/usr/lib/sysctl.d/60-oblio-perf.conf`  
> **Connects to:** [Core](CORE.md) (one of its optional parts) · [Installer](INSTALLER.md) (the optional parts screen)

Not to be confused with the **workbench** (this repository), which is for working on Oblio itself. The line: if you
need it to build *your* program, it's in the kit; if it only matters for changing *Oblio*, it's in the workbench.

## 1. What's in it (0.4.2, not released yet)

| Group | Packages |
|---|---|
| Building | `build-essential` (gcc, g++, make, the C library's headers), `git`, `pkgconf`, `cmake`, `meson`, `ninja-build`, `autoconf`, `automake`, `libtool`, `bison`, `flex`, `gettext`, `patch`, `ccache`, `manpages-dev` |
| Debugging | `gdb`, `strace`, `ltrace`, `valgrind`, `linux-perf` (with perf allowed for your own programs: section 3) |
| Python | `python3-dev`, `python3-venv`, `python3-pip`, `pipx` |
| Shell scripts | `shellcheck` |
| Rust | `rustup` (recommended, not required: section 2) |

Chosen by comparing what Fedora 43 (development-tools, c-development), Arch (base-devel), openSUSE (devel_basis,
devel_C_C++, devel_python3) and Ubuntu (build-essential) ship today: [research/DISTROS](../research/DISTROS.md).
Left out: clang and lldb (gcc and gdb cover the same ground; easy to add later), subversion, doxygen, systemtap.

Size, measured on a bare Debian 13: 831 MB with Recommends (the old kit, build-essential and git, was 451 MB). On an
Oblio machine it's less: some of it is already there.

## 2. Rust through rustup

Debian 13's own Rust is 1.85 (February 2025) and stays there for Debian 13's whole life; with Debian's Recommends it
also brings LLVM's development files, about 1.1 GB. Debian's `rustup` package is 7 MB: `rustup default stable` once
downloads the current Rust into the home folder (1.100.1 on 2026-12-22, 1.5 GB with its docs, 11 seconds), and
`rustup update` keeps it current. That's what Rust's own documentation recommends and what Rust developers expect.

**Recommends, not Depends**, on purpose: Debian's `rustup` conflicts with Debian's `cargo` and `rustc`. If the kit
required rustup, installing anything that needs Debian's cargo would remove the whole kit. As a recommendation, apt
swaps rustup for cargo and the kit stays (tested both ways).

Before `rustup default stable`, `cargo` says exactly what to run.

## 3. Things worth knowing

- **pip outside a venv is refused** by Debian 13 ("externally-managed-environment", PEP 668): the system's own Python
  belongs to apt. Use `python3 -m venv`, or `pipx install` for Python programs (they land in `~/.local/bin`, which
  Oblio puts on fish's PATH).
- **`gdb -p` / `strace -p` on a program that's already running need sudo** (ptrace 1, [Core](CORE.md)). Starting a
  program under gdb or strace works as normal.
- **perf works without sudo** for your own programs: the kit ships `/usr/lib/sysctl.d/60-oblio-perf.conf`,
  `kernel.perf_event_paranoid = 2` (Linux's own default; Fedora, Arch and CachyOS run it). Debian's kernel sets 3:
  perf for root only (measured in a lab VM, kernel 6.12.122). Only machines with the kit get 2; the kernel and other
  users' programs stay out of reach. Applied at install, no restart needed; removing the kit brings 3 back at the
  next start.

## 4. Tested (2026-12-22, lab VM: a fresh 0.4 install updated to 0.4.2, Secure Boot on)

Installed with no errors and no failed services. As a normal user: C built with gcc, with CMake + Ninja and with Meson;
pkg-config; gdb's breakpoint and backtrace; strace; ltrace; valgrind; a venv with pip; pipx; shellcheck finding
SC2086; `rustup default stable`, then `cargo new` + `cargo run`; Debian's cargo installed (rustup removed, the kit
kept), then rustup again (cargo removed, the kit kept, current Rust back). With the perf setting: `perf stat` as a
normal user right after installing the kit.
