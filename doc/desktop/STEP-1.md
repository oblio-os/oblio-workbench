# Step 1: the window logic of one fixed desktop

> **Status:** approved 2026-12-22. The code is built in small bricks, and **the maintainer reviews each one**
> before the next. Part 1.1 is under way; each next part needs a yes.  
> Part of [COMPOSITOR](COMPOSITOR.md), "The order of work". The space it leaves room for: [SPACE](SPACE.md).

## In plain words

Before a window can appear on a screen, something has to decide **where it goes, what is in front, who gets the keyboard, and
where it returns to**. That's the brain of the compositor, and all of step 1 is that brain. It shows no real windows: it
gets events ("an app opened a window", "minimise this") and answers with a list ("this window here, this big, in this order").

Why first, and alone: the old desktop's hardest bugs were here, tangled up with pictures, timing and Hyprland. Alone, the
rules can be tested thousands of times a minute, on any computer, without a screen.

**What there is to see:** a small program in the terminal that draws the desktop as text. You type `open`, `minimise`,
`mode floating`, and watch what the windows do. It touches nothing of the session it runs in.

```
> open files, open browser, open terminal        > minimise browser          > restore browser
┌ files ──┐┌ browser ─┐                          ┌ files ──┐┌ terminal ┐    ┌ files ──┐┌ browser ─┐
│         ││          │                          │         ││          │    │         ││          │
│         │└──────────┘                          │         ││          │    │         │└──────────┘
│         │┌ terminal ┐                          │         ││          │    │         │┌ terminal ┐
│         ││        * │                          │         ││        * │    │         ││          │
└─────────┘└──────────┘                          └─────────┘└──────────┘    └─────────┘└──────────┘
```

## What's in, what isn't

**In:** windows and dialogs, desktops, several screens, tiled (split tree) and floating, switching between them, minimise and
restore, show desktop, focus, stacking, fullscreen and maximised.

**Not in:** anything drawn, animated or timed; Smithay, Wayland, graphics; the shell and the dock; infinite space and scrolling
(after the fixed desktop works, decided); master and stack, tabs and groups; saving across a login; undo (comes with the
overview, which needs it).

## The rules it has to follow

Taken from the old desktop, whose logic is kept and whose workarounds aren't. **New** marks what it never had.

**Places**
- Each window has one place for tiled and one for floating, and is one of the two. Only you change that, per window.
- A desktop only says how new windows arrive: tiled or floating. *(Changed on 2026-12-23: it used to switch all its windows.)*
- A window that never floated gets 60 % × 65 % of the screen, centred, each next one a little lower and to the right.
- **New:** a tiled window that is minimised, or floated by hand, keeps its slot. The slot takes no room while it's away. When the
  window returns, so do its place and its share of the space.
- **New:** a floating place is never lost to a smaller screen. The window is shown where it can be reached, and the real place
  is kept for when the big screen is back.

**Minimise**
- A state of the window, in every mode. It works without a shell, and "bring back the last one" always works.
- **New:** dialogs go and return with their window. Fullscreen and maximised are remembered. If the mode changed meanwhile, the
  window returns to its place in the *new* mode.
- The brain changes at once; the animation only shows it later. That removes most of the old waiting states.
- Show desktop hides everything, and brings the same windows back. **New:** one you restored by hand no longer belongs to that
  group, and focus returns to the window that had it.

**Focus and stacking**
- Every window that opens or returns on a visible desktop gets focus. "Previous" always means most recently used.
- The window being used is in front of every other, tiled or floating. A dialog stays above its window.
- **New:** a rule for closing: focus goes to the most recently used window on the same desktop.

**Screens**
- One desktop covers every screen. **New:** unplug a screen and its windows move to another one, and go home when it returns.
  "No screens at all" is a normal state.

## How it's built

One library, `oblio-world`, in a new `oblio-compositor` repository.

| Part | Job |
|---|---|
| windows | the one list of windows: who they are, their parent, their state |
| desktops | per desktop: how new windows arrive, a tiled tree for each screen, a floating table, a camera (it stands still for now) |
| tiled | a tree of splits. A new window splits the focused one along its longer side. Minimised windows stay in the tree, without room |
| floating | places and which is in front |
| focus | the most-recently-used list: who is in front, and who is next |
| screens | the screens, and which part of a desktop each one shows |
| commands | the only way in: every change is one command |
| picture | the only way out: the list of placed windows, in order, plus what changed |

- No Wayland, graphics, files, clock or threads in it, and **no outside libraries** at all in what ships. One is used for tests only:
  `proptest`, which makes the random cases (also used by niri).
- World and screen positions are separate types from the first line, so infinite space can come without rewriting this.
- Every command either works or is refused with a reason. Nothing in it may crash the compositor.

## How it's tested

1. **One test per rule** above, named after it.
2. **Random tests:** long random lists of open, close, minimise, switch, move, plug and unplug. After every command it checks:
   - each window is in exactly one desktop, and reachable: visible, or listed as minimised, or on a known desktop;
   - tiled windows don't overlap, and fill the screen;
   - focus is on a window you can see, or on nothing;
   - tiled → floating → tiled is identical, and so is minimise → restore;
   - unplug → plug brings everything home.
3. When one fails, it's shortened to the smallest list that still fails, and kept as a normal test.
4. **The maintainer**, playing with the terminal program.

A quick run on every build, a long one (200,000 cases, as niri does) before a part counts as done.

## In small parts

**Changed on 2026-12-23: a working compositor comes first, the rest of the rules after it.** `oblio-compositor` now opens as a window, shows
real apps, and asks `oblio-world` which one is in front. The parts below stay the list of what the desktop needs, but each is
now built when the running compositor needs it, and tried there instead of in a text program.

Each ends with its tests passing, a short summary, and something to try. The next starts after a yes.

**General behaviour and navigation come first** (decided 2026-12-22): using windows, going between them and between desktops. That's why
several desktops moved from 1.6 to 1.1.

| Part | What | To try |
|---|---|---|
| 1.1 | The repository, windows, focus, several desktops and going between them, and the terminal program | open, close, change desktop, see focus move |
| 1.2 | Floating: places, stacking, dialogs | move, resize, raise |
| 1.3 | Tiled: the split tree, resizing, swapping | build a layout |
| 1.4 | Switching between them | arrange both, switch back and forth |
| 1.5 | Minimise, restore, show desktop, fullscreen, maximised | the example above |
| 1.6 | Several screens, unplugging | pull a screen out and put it back |
| 1.7 | The long random run, reading it all again, docs | the results |

**Done when** all rules have tests, 200,000 random cases pass, and the maintainer has tried it and found nothing that feels wrong.

## What could go wrong

- **Text isn't a desktop.** It proves the rules, not the feel. Some will change once there are real windows; the tests make that safe.
- **Real apps don't obey.** They refuse sizes, answer late, vanish. The brain keeps what *should* be; step 2 handles the difference.
  Minimum sizes are known from part 1.3 on.
- **Building too much for later.** Of infinite space, only the camera and the position types are in here. Nothing else.

## Decided (2026-12-22)

| # | Question | Answer |
|---|---|---|
| 5 | A minimised tiled window returns to its exact slot? | yes. Everything else about minimising follows the old desktop (which kept exact places only for floating windows) |
| 6 | What is in front? | **the window being used, always**, whatever its mode or the other windows'. No "floating above tiled" law |
| 7 | "Show desktop"? | clears this desktop only. A desktop covers every screen (17), so on all of them |
| 9 | Hide a terminal while the app it started is open? | not by default, as in KDE and GNOME. Left out |
| 16 | Nothing left to focus? | the keyboard goes to the desktop, if desktop icons are on; else nowhere |
| 17 | Several screens? | **one desktop covers all of them**, and they switch together. A screen extends the space or mirrors another. KDE's default too |
| 18 | Where does the code live? | `oblio-deb/oblio-compositor`, a local repository, nothing on GitHub; Debian 13 container, Rust from its backports |

**Before part 1.6:** the last window on one screen is minimised while another screen still shows windows. Does the keyboard go
to the desktop, or to the window used before on the other screen?

## Results

**A first draft of 1.1** (2026-12-22), deleted since: 15 rule tests, and 200,000 random lists of up to 59 commands, compared with the same rules written a second time.
To see whether the tests notice mistakes, 9 rules were broken on purpose, each in its own copy: both kinds of tests caught
all 9. Not tested: anything with real windows. Until 1.2, every window simply fills the screen.
- Because of decision 6, "what is in front" and "what was used last" are one list, not two.
- The camera has a position but no zoom yet: that joins when something zooms.
