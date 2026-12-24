# oblio-compositor: philosophy and plan

> **Status:** a proposal, 2026-12-22. Decided so far: 1 to 7, 9 and 12 to 18, and that every mode remembers
> its state. The rest waits for the maintainer. Nothing is built.  
> **Rests on:** [COMPOSITOR-RESEARCH](COMPOSITOR-RESEARCH.md) (what others do, with sources) · [IDEAS](IDEAS.md) (the
> maintainer's ideas) · [OLD-DESKTOP](OLD-DESKTOP.md)

## In one line

**One world, one camera.** Windows have places in a world. The screen is a camera looking at it. Nothing you look at
changes because you looked at it.

Most of the ideas become the same thing seen from a different distance:

| What you see | What it is |
|---|---|
| Fixed desktop, tiled or floating | the camera stands still, one screen wide |
| Infinite desktop, tiled or floating | the camera moves and zooms |
| Overview | the camera steps back until everything fits |
| Moving between workspaces | the camera travels |
| Minimap | a second, tiny camera |

That's what can make Oblio feel new while staying familiar: a person who never leaves tiled or floating mode never
notices a camera. It also means one mechanism to build and test instead of five. Zoom at the pointer is the one exception:
it magnifies the finished picture, like a lens.

## Philosophy

1. **Robust first, efficient second, clever last.** A compositor crash can close every app. It has to be the most careful
   code Oblio has.
2. **Every window remembers.** It's tiled or it floats, only you change that, and each way it comes back to where it was. A desktop
   only says how new windows arrive. A fixed and an infinite desktop each keep their own full arrangement.
3. **Looking never changes anything.** Overview, minimap and switcher are views. Only a deliberate action edits, by the
   current mode's own rules, and it can be undone.
4. **One owner per fact.** The compositor owns windows, state, focus, layout and timing. The shell shows them and asks.
5. **Works without the shell.** Minimise, switch, close, lock: all of it goes on if the shell is gone. A dock makes it
   nicer, never possible.
6. **Windows don't move by themselves.** People remember places. The camera moves only when it must, as little as it can,
   and there's always a way back.
7. **Every wait has a deadline**, and it ends where the animation would have ended. Nothing hides before its replacement
   is on screen.
8. **A small, closed scope.** Every feature answers four questions: does it need the compositor? Does it extend something
   that exists? Can it be tested without a screen? Who looks after it in a year?
9. **Proven by tests, not by care.** Rules like 2 and 3 are checked by a machine, thousands of times, on every change.
10. **Settings never break on an update.** A renamed key is carried over. A broken file never replaces a working one.

**What it refuses:** plugins loaded into the compositor, scripts in the drawing path, shell parts inside the compositor,
features only because another compositor has them.

## Architecture

```
oblio-session     tiny parent: owns the sockets, starts and restarts the rest, safe mode
└─ oblio-compositor
   ├─ world       windows, modes, workspaces, focus, camera. Pure logic: no Wayland, no graphics
   ├─ scene       what to draw this frame, glass, animations. Knows nothing about protocols
   ├─ platform    Smithay: apps, input, screens, OpenGL
   └─ channel     the messages shared with the shell
```

- **`world` is a library that runs without a screen.** This is what makes 2, 3 and 9 possible. niri and driftwm show it
  works; COSMIC and Hyprland mixed layout with drawing, and their tiled layouts are hard to test.
- **One list of windows, one table of places per mode.** A tiled place is a slot, a floating or canvas place is a
  rectangle. Places are absolute: this slot, or this spot in the world. Only a scrolling camera follows the active column,
  so the picture doesn't jump when something opens to its left.
- **Screen and world positions are different types**, so mixing them up doesn't compile.
- **Minimised is a state of the window**, not a hidden workspace. It keeps its places in every mode.
- **One thread to begin with.** COSMIC's author warned of deadlocks after giving each screen a drawing thread that shares
  the shell's state. If it's ever needed, a thread gets a finished frame list, never the live state.
- **Changes land together.** Neighbours resize as one step: wait for the visible windows at most 300 ms, then go on.

### Drawing: OpenGL ES, through Smithay (decided 2026-12-22)

niri and COSMIC both ship on it. No mature compositor drawing with wgpu was found; wgpu still lacks parts a compositor
needs (waiting on an app's fence on the GPU, multi-plane video), and COSMIC's lead compositor developer
[wouldn't use it there](https://github.com/pop-os/cosmic-comp/issues/2055). Smithay's next renderer is Vulkan, still an
[early draft](https://github.com/Smithay/smithay/pull/2165). Effects go behind our own `scene`, so Vulkan can come later.

### Glass

- The shell **states its shapes** (place, corners, strength, tint), sent together with the drawing they belong to. The
  compositor draws the material. Guessing shapes from transparency failed in the old desktop.
- **Three levels:** *calm* (the wallpaper, blurred once and reused: the default), *live* (what's really behind, for few
  and small shapes), *off* (plain colour). It steps down by itself when frames are missed or the camera is far away.
- The budget from the old desktop stays: under 1 ms at rest and 3 ms busy per frame, on the integrated GPU. A frame at
  165 Hz is 6 ms. **No trustworthy measurement was found for this, so it's measured before live glass is promised.**

### The shell's channel

- **Standard Wayland protocols** wherever one exists, so other panels and docks work too.
- **One private socket** for modes, camera, overview and minimising: versioned, handed only to the shell we started. It
  sends the full state on connecting, then numbered changes. A restarted shell catches up from one message.
- **A small private Wayland protocol** for what belongs to a surface: glass shapes, and where each dock icon is.
- **The compositor draws every window**, also in the overview, the minimap and dock previews. The shell draws the controls
  around them. COSMIC built its overview as a separate program and is
  [moving it into the compositor](https://github.com/pop-os/cosmic-workspaces-epoch/issues/300#issuecomment-5315620827).
- Anything that follows a finger is animated by the compositor. The shell sends wishes, not positions.

### When things go wrong

| What fails | What should happen |
|---|---|
| The shell | windows stay; the shell restarts and catches up |
| The compositor | the parent restarts it. The shell should reconnect (Qt 6 can; to be tested). **Most apps will close**: this must not be promised away. Places are restored when apps come back |
| It keeps crashing | safe mode: no effects, simplest drawing |
| The graphics card resets | we notice and rebuild. Smithay doesn't do this; we write it, early |
| The lock screen program | the screen stays locked and blank, and a new one may take over |
| A screen is unplugged | its windows move, and return when it does. "No screens at all" is a normal state |

Off switches from the first day for blur, direct scanout, overlay planes and explicit sync.

## The ideas, one by one

Every entry in [IDEAS](IDEAS.md). *Core* = in the foundations; *first* = in the first usable desktop; *later* = after it.

| Idea | Proposal | When |
|---|---|---|
| **Infinite canvas** | A desktop is fixed or infinite, and tiled or floating. Infinite space grows one screen at a time ([SPACE](SPACE.md)) | camera and places *core*; infinite tiled *later*; the free canvas *last* |
| **Tiled** | Not every layout of every compositor, but every *kind*: split tree, master and stack, tabs, and scrolling on an infinite desktop, each with a direction. Most others are one of these turned around. Tiled places return exactly, which the old desktop couldn't do | *first*: split tree, then master and stack; the rest *later* |
| **Floating** | Snapping with a preview, exact places back, sensible focus, places kept per set of screens | *first* |
| **Modes don't interfere** | Philosophy 2 | *core* |
| **Minimise everywhere** | The old rules, simpler: the compositor flies the real window, so the "picture first" wait goes. Dialogs follow their window. Adds what the old one never handled: fullscreen, tiled slot, groups | *first* |
| **Minimised apps with their own dock spot** | One of the dock's display modes. The compositor asks the dock "where does this window go?", which serves every mode. The preview card stays for open windows | *first* or soon after |
| **Searcher** | Kept. One index for apps and settings, shown as two labelled groups | *first* |
| **Super+Tab row** | A tap goes to the last window, with nothing drawn. Holding shows the row in the order opened, as written in IDEAS. Minimised ones are marked; closing works from there | *first* |
| **The wheel** | An experiment beside the row, not the default. Eight fixed places, one per app, its windows on a second level. It's only fast if places never move, and errors grow past eight | *later*, tested with people |
| **Overview** | The camera steps back and everything stays where it is, in any mode, minimised windows small underneath. The complaint in IDEAS is right: KDE's sorts by height. In floating mode covered windows stay covered, so a second step spreads them | *first*, simple; groups and favourites *later* |
| **Editing in overview** | Yes (decided): close, minimise, restore, and **move windows from one desktop to another**, each with undo. No free resizing | with overview |
| **Spatial workspaces, with [+]** | Neighbours on a map, the camera slides between them; a fade for people who want less motion. Workspaces stay separate worlds: the shared space is an illusion, as IDEAS says | *first*, simple |
| **Minimap** | Appears when a desktop grows beyond one screen, and grows with it. Shows the true layout and never guesses. IDEAS is right about Pond: its map hides the stacking. Moving windows from it comes later still | *later*, with infinite tiled |
| **Launcher** | One index with two views: classic with categories and pins, and a full grid with folders. Power actions in both. Entirely in the shell | classic *first*, grid *later* |
| **Screenshot tool** | The compositor captures, the shell offers | *first* |
| **Shake to find the pointer** | KDE's method, which is documented code | *first*, small |
| **Super+Ctrl+wheel zoom** | As written; KDE and Umbriel use the same keys. Also needed for accessibility | *first*, small |

Added by the research, and not in IDEAS: animations can be slowed or turned off from the first version (one of COSMIC's
most wanted), screen readers and sticky keys, and display changes that undo themselves after 15 seconds.

## The order of work

Each step ends with something to look at, and starts only with a yes. No dates.

| Step | What | Where | Done when |
|---|---|---|---|
| 1 | **The world**: windows, modes, places, workspaces, minimise, for a fixed desktop. Plan: [STEP-1](STEP-1.md) | no screen, plain tests | random tests hold (below) |
| 2 | **A window on a screen**: apps open, keyboard and mouse, the parent process, logs | VM | a terminal and a browser work; killing the compositor brings it back |
| 3 | **The basics**: tiled, floating, minimise, workspaces, several screens, lock, settings file | VM | a full working day in a VM |
| 4 | **Real hardware**: frame timing, graphics resets, two graphics cards, glass measured | test laptop | numbers beat the old desktop's |
| 5 | **The shell's channel**, then a first bar and dock | VM, then laptop | the shell can be killed at any moment and nothing is lost |
| 6 | **The camera**: overview, spatial workspaces, pointer zoom | both | opening and closing changes nothing |
| 7 | **The first usable desktop**: everything marked *first*, tried with many apps | both | the maintainer would use it daily |
| 8 | **Infinite and tiled, with the minimap**; the wheel, groups, more layouts | both | you always know where you are |
| 9 | **The free canvas** | both | it survives weeks of daily use, or it doesn't ship |

**The random tests**, on every change, from the step that builds each part:
- Switching a window between tiled and floating and back, or a desktop between fixed and infinite, gives the identical arrangement.
- Opening and closing the overview, minimap or switcher changes nothing.
- On an infinite desktop, up, right, down ends exactly where right does.
- Every window is reachable: never invisible, never lost, whatever is unplugged.
- Minimise and restore return a window to its place, in every mode.
- An undo returns the exact state before the edit.

**Numbers to beat**, from the old desktop: 0.34 % CPU for the compositor at rest; a minimise finished in about 300 ms; a
restore in 530 ms; no helper processes.

## What it costs to stand on Smithay

- It has no release plan; its maintainers advise pinning a commit and updating often. niri and COSMIC each did so about
  25 times in 2026. That's regular work, for good.
- It needs Rust 1.88. Debian 13 has 1.85, its backports 1.99. Proposed: Debian's backports, inside the build container
  only, so nothing changes on anyone's machine.
- Missing in it, and needed: graphics reset recovery, workspace lists, display settings, night light, dock window
  control. niri wrote several under GPL-3.0-or-later, which Oblio can reuse with its notices kept. **COSMIC's code is
  GPL-3.0-only: read it, don't copy it.**
- Projects have rules for contributions, some about how code was written. Follow each one fully and openly, or don't send.
- Debian 13's NVIDIA driver (550) lacks explicit sync, which came with 555. NVIDIA is best effort until that's settled.

## Decisions for the maintainer

| # | Question | Proposed |
|---|---|---|
| 1 | OpenGL ES for drawing, with room for Vulkan later? | **decided: yes** |
| 2 | Is the canvas a mode, or the ground everything lives on? | **decided: a mode, not the default.** Refined: fixed or infinite, tiled or floating ([SPACE](SPACE.md)) |
| 3 | May the overview edit: close, minimise, restore, move between workspaces, with undo? | **decided: yes** |
| 4 | Super+Tab: tap for the last window, hold for the order opened? | **decided: yes** |
| 5 | Must a tiled window return to its exact slot? | **decided: yes**, across modes and after a minimise |
| 6 | Floating always above tiled? | **decided: no law. The window being used is in front of every other** |
| 7 | "Show desktop": this workspace, or all of them? | **decided: this one** |
| 8 | May a dock click minimise an app with several windows? | no, it goes through them, as before |
| 9 | Hide a terminal while the app it started is open? | **decided: not by default**, as in KDE and GNOME. Left out |
| 10 | Three fingers down closes a window? | no: easy to do by accident |
| 11 | An app asks for attention? | mark it in the dock, never take focus |
| 12 | Each way of using a desktop has its own places, with room for "rooms on one ground"? | **decided: yes** |
| 13 | What is "down" on an infinite tiled desktop? | **decided: more of the same desktop**, not the next one. Replaces the first proposal |
| 14 | Does each keep its own window order? | **decided: yes, in general**. Infinite to fixed minimises what's outside; details open |
| 15 | The free canvas last, shipped only if it survives weeks of real use? | **decided: yes**, and after the old desktop is recreated |

16 to 18 are in [STEP-1](STEP-1.md). The rest can wait until their step.

## Scrolling and the canvas

Decided 2026-12-22: a desktop is **fixed or infinite**, and **tiled or floating**. Scrolling is how you move around an infinite
tiled desktop; the free canvas is the infinite floating one. They share the camera and everything below it, and keep their
own arranging rules. The design, its evidence and its open questions: [SPACE](SPACE.md).
