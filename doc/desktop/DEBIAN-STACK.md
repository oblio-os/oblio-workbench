# What Debian 13 gives the desktop

Measured 2026-12-22 in a clean `debian:trixie` container. Check again before relying on a line: versions move.

| Package | Debian 13 | trixie-backports |
|---|---|---|
| rustc / cargo | **1.85.1** | 1.99.1 |
| rustup | 1.27.1 (gives current Rust per user; conflicts with Debian's cargo) | |
| **Smithay** (`librust-smithay-dev`) | **not packaged** | |
| **wgpu** (`librust-wgpu-dev`) | **not packaged** | |
| libwayland-server0 | 1.23.1 | 1.26.0 |
| wayland-protocols | 1.44 | 1.47 |
| libinput10 | 1.28.1 | |
| libseat1 / seatd | 0.9.1 | |
| libdrm2 | 2.4.124 | |
| Mesa (libgbm1, EGL, Vulkan drivers) | 25.0.7 | 26.1.6 |
| libvulkan1 | 1.4.309 | |
| NVIDIA driver (proprietary / open dkms) | 550.163.01 | |
| xwayland | 24.1.6 | |
| libxkbcommon0 | 1.7.0 | 1.13.1 |
| PipeWire / WirePlumber | 1.4.2 / 0.5.8 | 1.6.9 / 0.5.12 |
| xdg-desktop-portal (+ -gtk 1.15.3, -gnome 48, -wlr 0.7.1) | 1.20.3 | |
| greetd | 0.10.3 | |
| Qt (qt6-declarative) | 6.8.2 | |
| GTK 4 / libadwaita / Nautilus | 4.18.6 / 1.7.6 / 48.3 | |
| polkitd / udisks2 | 126 / 2.10.1 | |
| flatpak | 1.16.6 | |
| Kernel (linux-image-amd64) | 6.12.122 | |
| Other desktops in Debian 13 | GNOME 48, Plasma 6.3, Cinnamon 6.4, sway 1.10, labwc 0.8 | Hyprland 0.55.2 |
| **niri, COSMIC, xwayland-satellite** | **not in Debian 13** | |

What follows from it:

- **Smithay and wgpu aren't in Debian**, so Oblio's compositor would build them from crates.io. The usual way:
  `cargo vendor` the exact dependency tree into the source package (pinned by `Cargo.lock`) and build offline in the
  pinned container. That makes Oblio responsible for those crates' security updates. That's a real ongoing cost; the
  plan must name it.
- **Rust version**: Debian 13's rustc is 1.85. Smithay's and wgpu's current releases may need newer Rust (their
  minimum supported versions, MSRV, move up often). **Check each crate's MSRV**; the choices are Debian's 1.85 (old
  crates), trixie-backports 1.99 (PRINCIPLES 7 allows backports only on a short, named list), or a pinned rustup
  toolchain inside the build container (the build tool isn't shipped to users, which matters for the principle).
  Decided 2026-12-22: trixie-backports, inside the build container only.
- **Mesa 25.0** is what the desktop draws through on most machines (OpenGL, or Vulkan through RADV/ANV/NVK); NVIDIA uses
  550's own drivers. Which of them the compositor uses is open: [QUESTIONS](QUESTIONS.md) 2.
- **Xwayland**: Smithay has X11 window-manager support; niri uses `xwayland-satellite`, which is **not in Debian 13**
  either (checked).
- **Portals**: screenshots, screencasting and file pickers for Flatpak apps go through xdg-desktop-portal. A new
  compositor needs a backend for screencast/screenshot (e.g. its own, or -wlr's protocols) and -gtk for the rest.
- **The forky question**: if Oblio 1 launches on Debian 14, every version above changes. Plan for trixie, and keep a
  line in the plan about what moving to forky would change.
