# Questions the plan has to answer

Each gets an answer, or is parked with a reason. The first two are discussed before anything else.

## 1. How is the shell drawn?

The shell's backend is Rust, in its own process. The frontend is open. Wanted: QML's clean split between backend and
frontend, without building a framework the size of QML.

Candidates: QML through a Rust binding, Slint, iced (COSMIC's choice), GTK 4, egui, or a small widget layer of Oblio's
own. Judge each by the split, glass and animation quality, text, accessibility, input methods, how it's maintained, and
how it fits Debian 13.

Known so far (web search, 2026-12-22; nothing tried yet):
- Rust with QML exists: [CXX-Qt](https://github.com/KDAB/cxx-qt), maintained by KDAB,
  [in production use for years](https://www.qt.io/blog/rust-bindings-cxx-qt-vs-qt-bridge) by Qt's own account. Qt has
  its own Qt Bridge for Rust as well.
- No example found of a whole desktop shell built that way. It needs a small test.
- To check: whether CXX-Qt works with Debian 13's Qt 6.8, and the Rust version it needs.

## 2. What does the compositor draw with?

wgpu was the first choice; it's open again since 2026-12-22.

Known so far (same search):
- Smithay 0.7 [ships renderers](https://docs.rs/crate/smithay/0.7.0/source/src/backend/renderer/mod.rs) for OpenGL ES
  and for software drawing. No wgpu one was found.
- In [Smithay's discussion about wgpu](https://github.com/Smithay/smithay/discussions/431) a maintainer calls it too
  abstract for a compositor's internals. Others suggest hooks, or wrapping Smithay's context for wgpu.
- To check in their source: how niri and cosmic-comp draw, and write their effects.

The trade: OpenGL is the road Smithay supports, and means writing shaders in GLSL. wgpu means building and keeping the
connection to Smithay ourselves. The glass effect is the hard test for either.

## 3. The rest

**Architecture**
- How the shell and the compositor talk: standard Wayland protocols, a private protocol, D-Bus.
- Glass and blur, drawn by the compositor for windows and the shell alike: what they cost on an integrated GPU at 165 Hz.
- Tiled and floating: per workspace, as before? With room for an infinite canvas later ([IDEAS](IDEAS.md)).
- The Rust version Oblio builds with ([DEBIAN-STACK](DEBIAN-STACK.md)).

**What apps need from a compositor**: xdg-shell, xdg-decoration (title bars), layer-shell, foreign-toplevel, screen
capture, session-lock, idle, xdg-activation, fractional scale, viewporter, linux-dmabuf, presentation-time, pointer
constraints and relative pointer (games), text input and input methods, drm-lease (VR), output management, tearing
control, X11 apps. Which come with Smithay, which need work.

**Around it**: login and lock screens, notifications, password prompts (polkit), portals, clipboard, screenshots,
on-screen displays, idle, lid and suspend, several screens and scaling, two graphics chips, NVIDIA, touchpads and
tablets, keyboard layouts, accessibility (a real gap in most new compositors).

**Apps**: which come from Debian, which Oblio writes later, how its look reaches GTK and Qt apps, Flatpak's place. And
testing that ordinary apps behave normally, which is as much work as the compositor.

**Delivery**: package names and split, repositories, how people opt in, the graphical installer later.

**Testing**: the workbench has no graphics tests yet. Headless runs, a VM's virtual graphics, comparing screenshots,
replaying input, frame timing; then the laptop.

**Order**: what's the smallest desktop that's honestly usable?

## Traps

- **Rushing.** Research, proposal, decision, plan, then perhaps an experiment.
- **Making the old fragility again.** Smithay is before 1.0 and changes; every crate brings others. Say how versions are
  pinned, how often they move, and who watches their security.
- **Carrying over workarounds.** Ask why something existed before keeping it.
- **Scope.** A desktop environment is enormous. Keep the first milestone small.
- **Deciding for the maintainer**, above all the frontend, the window model and the look. Show pictures or a small
  prototype when words aren't enough.
- **Trusting old numbers.** Check versions and claims against the real thing.
