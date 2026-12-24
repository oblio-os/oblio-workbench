# What other compositors do

Read on 2026-12-22 in source code, docs and issue trackers. **Nothing was built, run or measured**: speeds and memory
are the projects' own words. Entries marked ✓ were checked a second time in the source or the original comment; the
others rest on one careful reading. Counts drift. What Oblio makes of it: [COMPOSITOR](COMPOSITOR.md).

## Side by side

| | Written in, on | Tiled place kept when floated | Minimise | Overview | Automatic tests |
|---|---|---|---|---|---|
| [Umbriel](https://github.com/noctalia-dev/umbriel) | C++, wlroots | no | floating only | yes, edits | 599 checks |
| [Hyprland](https://github.com/hyprwm/Hyprland) | C++, its own | no | no: only an event ✓ | [open change](https://github.com/hyprwm/Hyprland/pull/15898), ~9,000 lines ✓ | yes, added late |
| [niri](https://github.com/niri-wm/niri) | Rust, Smithay | no ✓ | no | yes, fixed zoom | 341, plus 5,280 saved results ✓ |
| [mango](https://github.com/mangowm/mango) | C, wlroots | state per kind of layout | as a scratchpad ✓ | yes, edits | none found ✓ |
| [dwl](https://codeberg.org/dwl/dwl), [dwm](https://dwm.suckless.org) | C | no | no | no | none |
| [COSMIC](https://github.com/pop-os/cosmic-comp) | Rust, Smithay | no ✓ | yes, returns to its tile | separate program | 11 |
| [sway](https://github.com/swaywm/sway), [SwayFX](https://github.com/WillPower3309/swayfx) | C, wlroots | no | scratchpad | no | none found |
| [driftwm](https://github.com/malbiruk/driftwm) | Rust, Smithay | (canvas) | - | zoom to fit | ~4,700 ✓ |
| [TideWM](https://github.com/Fi3w0/TideWM) | Rust, Smithay | converts between modes ✓ | - | yes | - |

**No one fully keeps each mode's own arrangement.** That's the clearest open space for Oblio.

## One by one

**niri: the best engineering example.** Layout is separate from Wayland and runs in tests without a screen. CI throws
200,000 random cases at it on every change ✓. Clear scope, held by its author. Takeaways: test this way from the first
week; blur the wallpaper once and reuse it (its default ✓). Warnings: positions are counted from the active column ✓,
so a true canvas would mean a rewrite; no recovery after a crash found ✓; Smithay doesn't allow for zoom when passing
on the pointer's position ✓. On minimising its author asked ["Where would it go? We don't have a
dock"](https://github.com/niri-wm/niri/discussions/3982), and said core window handling must not rely on third-party
programs ✓.

**COSMIC: the closest whole example**, a Rust compositor with a separate shell, shipped. Takeaways: minimised windows
remember their tile, with fallbacks; workspaces return to their screen; standard protocols first. Warnings: drawing
threads that share state caused long trouble; graphics resets on AMD close whole sessions
([#3080](https://github.com/pop-os/cosmic-comp/issues/3080),
[#2149](https://github.com/pop-os/cosmic-comp/issues/2149), both open ✓); any program outside a sandbox can capture
the screen; the overview is moving into the compositor ✓.

**Hyprland: the richest effects.** It left wlroots for control; its author has called that not strictly necessary and
tiring. What made building on it fragile: plugins tied to one exact build, settings syntax changing between small
releases, messages without versions. Owning the compositor removes those. It doesn't remove what comes from two
processes sharing a truth: that needs a versioned channel with full snapshots. Also worth copying: a watchdog with
safe mode.

**Umbriel: young, well organised.** Under five months old, so designs, not proof. Takeaways: the compositor draws one
shared material behind the shell's surfaces, from shapes the shell states
([protocol](https://github.com/noctalia-dev/umbriel/blob/main/protocols/umbriel-shell-material-v1.xml) ✓); full
snapshots to the shell; four written questions for every feature request. Warning: renamed settings simply break, by
rule.

Its shell, Noctalia, [left QML for C++](https://noctalia.dev/blog/announcing-noctalia-v5) in 2026 ✓: about 300 MB of
memory per monitor by their count, recompiling on every Qt update, JavaScript overhead, and wanting to own the whole
stack. For Oblio: Debian's Qt stays on one series, and logic lives in Rust, so two of these weigh less. **Memory is
the real risk**: the old Oblio shell used about 410-500 MiB, on Quickshell. Set a limit before the first prototype.

**mango, dwl, dwm.** mango proves many layouts and an editing overview can live together, but minimising clears the
window's workspace ✓, and a new config replaces the old one before it's checked ✓. dwl is about 3,000 lines because
wlroots does the rest; that says nothing about what ours will take. Tags (a window in several groups) are clever, but
each window loses a clear home. Workspaces are easier to explain; "pin to all" covers most of the need.

**sway, SwayFX.** sway's transactions are the model for flicker-free tiling: ask everyone to resize, keep the old
picture, switch all at once, give up waiting after 200 ms. It recovers from graphics resets ✓. SwayFX shows the price
of a permanent fork: weeks to months behind each release. Don't fork.

**The canvas projects.** All young, mostly one person each. driftwm is the strongest, but calls itself experimental
and says how it was written ✓. Ideas and test cases, not code. A user asked for a limit ["so that the viewport is
never lost in the void"](https://github.com/malbiruk/driftwm/discussions/274). The author said it had come up a few
times, and worried that a limit takes away the empty room where you start something new; it became an option, with
endless still the default ✓. One report: 16 blurred windows zoomed out took about 90 % of a high-end card
([#125](https://github.com/malbiruk/driftwm/issues/125), closed ✓). Pausing off-screen windows broke screen recording
([#141](https://github.com/malbiruk/driftwm/issues/141)). TideWM's own review says that tiling new windows on the
canvas leaves "nothing to navigate" ✓.

**Scrolling and canvas together (second round).** Read in code or docs; none was run.
- [dawsers/scroll](https://github.com/dawsers/scroll) (from sway) has both in one workspace, and locks the canvas while a
  tiled window has focus ✓. [TideWM](https://github.com/Fi3w0/TideWM) splits "who owns placement" from "how a workspace
  shows its tiles"; its strip fell on the tiled side ✓. Proscenium's example desktop has all four modes and converts
  between them ✓.
- niri measures its view from the active column ✓. Its most wanted vertical request
  ([#1071](https://github.com/niri-wm/niri/issues/1071), 255 reactions ✓) is about portrait screens, not two directions.
  Its overview flickers because rounding ignores the zoom; a late fix "started spiraling out of control"
  ([#1467](https://github.com/niri-wm/niri/issues/1467), open).
- PaperWM's author on endless height: "some sort of layout mode" ([#198](https://github.com/paperwm/PaperWM/issues/198) ✓).
- No strip was found that is endless both ways, keeps free sizes *and* lines up. Each project gives up one of the three.
- [Patchworks](https://austinhenley.com/pubs/Henley2014CHI_Patchworks.pdf) (2014) compared a strip, a free canvas and tabs
  for code: fewer wrong turns and less arranging on the strip than on the canvas, about equal speed ✓. 15 students, about
  an hour each, and the authors made the strip ✓.
- niri's strip is as long as its windows and gaps, never a multiple of the screen ✓.
- Projects that have both a strip and a canvas put a switch or lock between them. Often dropped, or off by default: windows
  pushing each other, automatic gap closing, automatic re-centring, tiled areas on the canvas.
- One niri fork planned a sideways camera shared by all rows and never used it; each row kept its own.
- People who stay with strips and people who quit name the same weak point: losing windows out of view. Stayers added an
  overview, search or jump keys.
- A PaperWM user reports slight nausea from the sideways slide
  ([#1117](https://github.com/paperwm/PaperWM/issues/1117) ✓): reduced motion needs another cue, not only less movement.
- Zoomed out, small windows shimmer without prepared smaller copies. GNOME's Mutter keeps them ✓; Smithay has none ✓.
- X11 positions are cut to 16 bits in Smithay ✓.
- No long-term account of living on a window canvas was found, for or against.
- Muse tried an endless canvas: people got lost, "like floating in an endless white void"
  ([memo](https://allume.com/memos/2020-12-infinite-canvas/) ✓). It shipped boards that grow with their content and
  [lock to one direction](https://allume.com/memos/2021-03-flex-boards/) ✓.

**KDE, GNOME, macOS, Windows, Cinnamon.**
- KDE's overview sorts windows by height and uses position only to break ties ✓; GNOME keeps a rough position.
- Switchers put the last used window first. In one study of 25 people, 57 % of switches went back to it; for the rest,
  fixed places were quicker in another.
- Pie menus are quicker to point at but not to search, and errors grow past eight. No study of window wheels was found.
- KDE restarts after a crash through a small parent process ✓, and after two restarts leaves out add-on effects ✓.
- KDE turns overlay planes off in releases, naming AMD and NVIDIA trouble ✓.

## Smithay, the base

- 0.7.1 is the newest release (2026-12-16 ✓); everyone serious uses the newer development version, which needs Rust 1.88 ✓.
- Doesn't notice a graphics reset ([#978](https://github.com/Smithay/smithay/issues/978), open since 2023 ✓; one
  [attempt](https://github.com/Smithay/smithay/pull/2145) closed unmerged ✓).
- No code found for: workspace lists, display settings, screen power, gamma, dock window control, tearing, colour
  management ✓. niri has its own for several.
- Has what glass needs: effects that read the picture behind them, inside its damage tracking ✓.
- MIT licence ✓. niri: GPL-3.0-or-later ✓. COSMIC's compositor: GPL-3.0-only ✓.

## Debian 13 (checked in a clean container ✓)

Rust 1.85.1, 1.99.1 in backports. Mesa 25.0.7, 26.1.6 in backports. NVIDIA 550.163.01 in both. Qt 6.8.2.

## Not known

- What glass costs on an integrated GPU at 165 Hz.
- Whether a QML shell's panels survive a compositor restart on Qt 6.8.
- How a QML shell with a CXX-Qt backend does on memory.
- Whether people prefer a true zoom-out overview: no study was found.
- Which multi-monitor canvas is best: one shared world, or one per screen.
