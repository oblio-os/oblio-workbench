# oblio-arch: where things are

The old system (Arch + CachyOS + Hyprland + Quickshell), from the retired repository `tudorblank/oblio` (the maintainer keeps a copy as `oblio-arch/`), mapped for borrowing. Its own docs are in
`oblio-arch/docs/` (AGENTS.md is the overview, AUDIT.md the long audit, CONVENTIONS.md the code rules,
MEASUREMENTS.md the numbers and how they were taken).

## Base (mostly carried over now)

| What | Where | Borrow |
|---|---|---|
| Components (package lists + services per component) | `base/config/components/*.conf` | the list, mapped in parts/CORE |
| btrfs subvolume layout and mount options | `base/config/btrfs.conf` | yes, checked against the snapshot tool |
| System config package | `base/packages/oblio-settings/` | the ideas (editor, snapper template, journald, fish prompt), rewritten as Debian drop-ins |
| Branding (os-release, reboot-required notice) | `base/packages/oblio-hooks/` | done the Debian way (parts/BOOT 2) |
| Signing key setup | `base/packages/oblio-keyring/`, AGENTS.md "base/ and tools/" | done (parts/ARCHIVE) |
| Installer | `tools/installer/oblio-install` (gum TUI), `engine.sh` (steps: partition, subvolumes, base, host, console font, boot, user, packages, home folders, Wi-Fi copy, firewall, services) | the flow and the steps |
| CPU detection for repos | `tools/installer/oblio-repos` | not needed (Debian has one amd64 archive) |
| Package build and signing in CI | `.github/workflows/packages.yml`, `tools/build-packages`, `tools/package-version` | the CI shape; versions from git |
| ISO | `iso/` (archiso overlay) | replaced by `oblio-installer/iso` |
| Test VM | `tools/oblio-vm` | yes: QEMU + OVMF, works for Debian too |
| Updater | `base/packages/oblio-settings/oblio-update` | rewritten on apt (parts/UPDATES and parts/SNAPSHOTS) |

## Desktop (later)

| What | Where |
|---|---|
| Shell views and services (QML) | `desktop/oblio-shell/` (Parts, Styles, Theme, Settings, EdgePanel are the design's backbone) |
| Shell backend (C++) | `desktop/core/` (files over GIO, network over iwd/networkd D-Bus, backlight over udev/logind, notifications, default apps) |
| Window logic (minimize/restore phases, tiled/floating per workspace, focus) | `desktop/config/hypr/windows/*.lua` |
| Glass (shaders, optics research) | `desktop/glass/src/` (ShaderSource.hpp, GlassRenderer), `docs/GLASS.md` |
| Desktop icons design | `docs/DESKTOP.md` |
| Login screen | `desktop/greeter/` |
| Engineering standard | `docs/PRACTICES-C.md`, `docs/CONVENTIONS.md` |
