# The old desktop, and how to compare with it

What the Arch-based Oblio's desktop was, where to read about it, and how to decide what carries over. The old code is
`oblio-arch/`, a copy the maintainer keeps outside this repository (read-only); where things are in it:
[research/ARCH-REFERENCE](../research/ARCH-REFERENCE.md).

## 1. What it was

`oblio-arch/` is a full working desktop that ran daily on the maintainer's laptop until mid-December 2026: Arch + CachyOS +
**Hyprland 0.57** (Lua config) + **Quickshell 0.3.2** (QML) + Oblio's own C++ and a Hyprland plugin. It's the best
record of *what Oblio's desktop does and how it should feel*. It's also the record of what went wrong.

### Size (counted 2026-12-22)

| Piece | Where | Size |
|---|---|---|
| Shell (QML): bar, dock, edges, desktop icons, notifications, search, settings, surfaces, wallpaper, services | `desktop/oblio-shell/` | ~15,000 lines of QML; `services/` alone ~5,000 |
| Shell backend `Oblio.Core` (C++ QML module): files, network, notifications store, backlight, default apps, user | `desktop/core/` | ~6,600 lines + ~3,100 of tests |
| Glass + title bars (Hyprland plugin, fork of hyprglass, BSD-3) | `desktop/glass/src/` | ~5,600 lines C++ |
| Window logic (minimize/restore phases, tiled/floating per workspace, focus, displays, binds) | `desktop/config/hypr/` | ~1,800 lines Lua |
| Login screen (greetd + Hyprland + QML) | `desktop/greeter/` | ~1,000 lines of QML |
| Installer of the desktop onto any Arch system | `desktop/setup` | |

### What to read, in this order

1. `oblio-arch/docs/AGENTS.md`, sections "Layout" → "desktop/..." (lines ~77-445): **the full spec of every part of
   the old shell**, contract by contract. Dense but complete. Then "Hard-won facts" (Hyprland 0.57, Quickshell 0.3.2:
   many of them are lessons about the *problem*, not the tool) and "Status / next".
2. `oblio-arch/docs/TODO.md`: what was done and what was planned next (idle/lock, OSD, calendar, clipboard,
   multi-Wi-Fi, special desktop icons, progress for copies...). Its "Next: the desktop" list is a ready-made backlog.
3. `oblio-arch/docs/DESKTOP.md`: desktop icons, researched and phased (decisions, risks, design, handover).
4. `oblio-arch/docs/GLASS.md`: the glass engine: Apple's Liquid Glass rules, **the optics as maths** (SDF shapes,
   bezel height profile, Snell refraction, dispersion, rim/specular/fresnel, blur), what exists elsewhere (KWin glass
   effects, Better Blur, hyprglass), the shader, performance plan, calibration. **Most of this carries straight over
   to Oblio's compositor**: it's maths and design, not Hyprland.
5. `oblio-arch/docs/PRACTICES-C.md` (the engineering standard: architecture, state, boundaries, threads, lifecycle,
   performance, testing, the enforced checklist) and `CONVENTIONS.md` (layers, building blocks, checklists for adding
   a widget, a panel, a service). The *principles* carry over; the QML/C++ specifics may not.
6. `oblio-arch/docs/MEASUREMENTS.md`: every performance number of the old desktop, with method (idle CPU, popups,
   300 desktop files, minimize/restore timing, dock previews, reloads). **This is the baseline the new desktop should
   beat**, and the method is the one to keep.
7. `oblio-arch/docs/OBLIO-CORE.md` (why the backend moved from helper processes to C++, measured first),
   `RESTRUCTURE.md` section 8 ("Lessons that cost something": read it, all of it), `AUDIT.md` (4,000 lines; skim
   the Log at the end for history).
8. `oblio-workbench/doc/research/ARCH-REFERENCE.md`: the short map of where things are in `oblio-arch/`.

The old code is **not** a git repository. Don't edit it. Copy pieces out only into a plan or a spike, with the maintainer's OK.
Licences: Oblio's code is GPL-3.0-or-later; the glass plugin is a **fork of hyprglass under BSD-3**: anything derived
from it keeps its copyright notice (a licence duty).

### The old design's backbone (what made it feel like Oblio)

From AGENTS.md; worth understanding before anything else:

- **Parts**: one registry of shell parts (bar, dock, menus, desktop, search, settings...), each with a name, icon,
  layer namespace and an options schema. A part with options gets a generated Settings page.
- **Styles**: the one source of material (solid | blur | glass), opacity, tint, outline. Only "Default" ships; users
  add styles and assign targets (parts, all apps, one app). Glass and blur are drawn by the compositor side.
- **Theme**: mode, accent, palette, fonts, type scale, radii, motion durations; applied to GTK, Qt, terminal and icons
  too (one look everywhere).
- **Settings**: one JSON file, a schema with every key's default/range/label, pages generated from it, previews while
  dragging, a broken file kept aside and never overwritten. (The new rule: `~/.config/oblio/`, synced with the UI.)
- **EdgePanel**: the engine for anything on a screen edge (bar, dock): shapes, reserved space, autohide, islands of
  widgets on the bar.
- **Motion**: one animation spec, every duration scaled by one speed setting. **Minimize/restore** as a precise
  contract (phases, deadlines, "ready" only when the picture is on screen), measured frame by frame.
- **Desktop icons**: a real folder over the wallpaper, free placement or grid, real drag and drop with apps.

## 2. How to compare

The goal of comparing isn't to port the old desktop. It's to **keep what Oblio is, drop what Hyprland forced, and see
what owning the compositor makes simpler.** A method that works:

### Step 1: a feature inventory

One table, one row per user-visible feature of the old desktop (from AGENTS.md's desktop sections and TODO.md):

| Feature | What the user sees | Old implementation (files) | Depended on | Keep / change / drop / later | New home |
|---|---|---|---|---|---|

- *Depended on*: Hyprland, Quickshell, Qt, GIO, iwd, a plugin ABI, CachyOS... Name each outside promise.
- *New home* is one of: **compositor** (window management, glass, title bars, animations, input, outputs),
  **shell backend** (Rust services: files, network, notifications, power, defaults), **shell frontend** (what draws
  the bar, dock, menus, settings), **an app** (Files, terminal...), **a Debian package used as-is**, **dropped**.
- Ask the maintainer about anything marked "drop" or "change" before writing it down as decided.

### Step 2: sort old code by why it existed

Every old piece falls into one of three kinds. This is the single most useful lens:

1. **Oblio's design** (keep the design, rewrite the code): Parts, Styles, Theme, settings schema, EdgePanel's
   geometry, desktop icon layout, glass optics, minimize/restore phases, motion rules, notification rules, battery
   alerts, the default-apps model.
2. **Workarounds for not owning the compositor** (mostly disappear): the Lua windows logic driving Hyprland through
   dispatches; the `oblio-fx` channel file between Lua and the shell; tags and window rules to hide windows mid-flight;
   the plugin pinned to exact Hyprland commits; screencopy tricks for window pictures; `focus_quietly` cursor-warp
   hacks; `hyprctl configerrors` games; the Quickshell rebuild for Qt ABI changes. In the new world the compositor
   *knows* its windows, so most of this becomes ordinary code. (Not all: the shell is a separate process, so what it
   needs from the compositor, like glass shapes, still crosses a channel, but one Oblio designs on both sides.) **Count how much of the old
   code is this kind: it measures how much the rewrite simplifies.**
3. **Arch/CachyOS specifics** (replace with the Debian way): `desktop/setup` copying files into `~/.config` and
   building on the user's machine (→ Debian packages built once in CI); iwd + networkd D-Bus (→ NetworkManager, already
   in the core); pacman hooks; CachyOS tuning; fonts and themes downloaded at install (→ packaged, or Debian's).

### Step 3: the contracts worth keeping

Some old pieces are precise behaviour specs that took weeks to get right: minimize/restore phases and timings,
"ready = picture on screen", notification folding, settings never overwriting a broken file, display changes with a
15-second revert, launchers only when trusted, icon moves as a carry. Lift these into the plan as **requirements**,
independent of language.

### Step 4: the numbers

MEASUREMENTS.md has the old desktop's costs (idle CPU, frame timing, memory over reloads, startup). The plan should
say which numbers the new desktop must meet or beat, and how they'll be measured in the lab.

## 3. What's out of date in the old docs

- The machine section of `docs/AGENTS.md` and its "every change lands on this machine" rule: that was the old
  live-desktop way of working. Now nothing is tested on the computer you work on.
- iwd + networkd: the core uses NetworkManager.
- Anything about pacman, CachyOS, limine, `desktop/setup`, `oblio-quickshell`: Arch only.

## 4. Lessons that still hold

- A test that shows nothing proves nothing: look at a screenshot of every scene once.
- A measurement can time the wrong thing: check what a number contains, before and after side by side.
- Still pictures matching doesn't mean motion matches: compare moving things frame by frame at the real refresh rate.
- Removing a "duplicate" keybind removed the one the maintainer used: ask before dropping anything user-facing.
- A first report is rarely the last: follow up every risk before saying it's fine.
