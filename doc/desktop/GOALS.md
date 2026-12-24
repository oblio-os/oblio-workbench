# Goals of the desktop

## Why

The old desktop was a growing web of dependencies: Oblio wrapped Hyprland from the outside, with Lua glue, a plugin
pinned to exact Hyprland commits, and a shell that had to ask Hyprland for everything. An update to any of them could
break the rest. So **Oblio owns its desktop**.

## Decided

- **Its own compositor, in Rust, on Smithay.** Window management (tiled, floating, both) sits next to the compositing,
  as its own part.
- **The shell is a separate process with its own channel to the compositor**, so a problem in the shell never takes
  the session down. (A crash of the compositor itself can still take running apps with it: it has to be the most
  careful code Oblio has.)
- **The shell is written in Rust**, without QML or Qt ([why](QUESTIONS.md)). It's drawn with a framework of Oblio's own.
- **These stay**: the liquid glass effect, desktop icons, optional title bars, tiled and floating modes.
- **Config**: one `~/.config/oblio/` folder, always in sync with the Settings UI, and nothing beyond it.
- **An environment, not only a window manager**: its own apps in time (files, terminal, calculator, calendar). Several
  repositories, split only when earned.

- **The compositor is called `oblio-compositor`.**
- **A desktop is fixed or infinite, and tiled or floating** ([SPACE](SPACE.md)). The old desktop is recreated first; the
  infinite part comes after.

Open: [QUESTIONS](QUESTIONS.md).

## The feel

Coming home: you learn it once and never think about it again. Calm and reliable, with no friction, and still fun.
Opinionated like Cinnamon, not a framework: what's offered is what exists. Experiments are welcome; only what's stable
ships.

## The test for every piece

*Does this add a promise we can't check, or one Debian already keeps for us?* ([PRINCIPLES](../PRINCIPLES.md) 6)
Smithay is itself an outside promise, and so is whatever draws the shell. The plan has to say how each is pinned,
upgraded and watched for security fixes.
