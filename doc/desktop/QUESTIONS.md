# Questions the plan has to answer

Each gets an answer, or is parked with a reason. The first three are answered.

## 1. How is the shell drawn? (answered 2026-12-23)

**In Rust. No QML, no Qt.** This replaces the answer of 2026-12-22 (QML with a Rust backend through CXX-Qt).

Why:
- Memory. The old shell, on QML and Quickshell, used about 410-500 MiB.
  [Noctalia](https://noctalia.dev/blog/announcing-noctalia-v5) left QML too: by their count from about 300 MB per monitor to
  a sixth of that.
- One language, and no C++ bridge between the shell and its backend.

What it costs: the old shell's 15,000 lines of QML are an example to look at, not a base to build on. Debian no longer
maintains the toolkit for us.

**With a framework of Oblio's own** (decided 2026-12-23), for the shell, Settings and later apps. Own means that the widgets,
layout, look and drawing are ours. Solved problems come from libraries: shaping and editing text (cosmic-text), talking
Wayland (smithay-client-toolkit), screen readers (AccessKit). Memory is measured from the first brick on.

Not chosen: iced (COSMIC keeps its own fork, 301 commits ahead and 796 behind), Slint (its own language again, and panels
only through young add-ons), gpui (panels, popups and screen readers built in, but Zed steers it; the one to look at again
if our own gets too heavy).

## 2. What does the compositor draw with? (answered 2026-12-22)

**OpenGL ES, through Smithay's own renderer**, with room for Vulkan later. Why: [COMPOSITOR](COMPOSITOR.md).

## 3. Are scrolling and the infinite canvas one engine? (answered 2026-12-22)

**One floor, separate arranging rules.** A desktop is fixed or infinite, and tiled or floating; down is more of the same
desktop. The design and what's still open in it: [SPACE](SPACE.md).

## 4. The rest

**Architecture**
- How the shell and the compositor talk: standard Wayland protocols, a private protocol, D-Bus.
- Glass and blur, drawn by the compositor for windows and the shell alike: what they cost on an integrated GPU at 165 Hz.
- Tiled and floating: per workspace, as before? With room for an infinite desktop later ([SPACE](SPACE.md)).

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
