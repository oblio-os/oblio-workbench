# Working on the desktop

How to change Oblio's desktop on a computer that runs Oblio, and see the change right away, in the desktop you're using.
You don't need the workbench for this: only the desktop's own two repositories.

Whatever you do here, the desktop that came with Oblio stays as it is, and one command brings it back.

## Once: get everything

You need internet. `oblio-next on` gives you the desktop, the rest is for building it.

```sh
oblio-next on
sudo apt install oblio-devtools rustup libgbm-dev libinput-dev libseat-dev libudev-dev libxkbcommon-dev
rustup default stable
mkdir ~/oblio && cd ~/oblio
git clone https://github.com/oblio-os/oblio-compositor
git clone https://github.com/oblio-os/oblio-shell
```

- **oblio-compositor** is everything about windows: where they go, their borders, the shortcuts, the mouse.
- **oblio-shell** is what you see besides windows: the background, its menu, the bar and the dock.

## Every time: change, try, go back

Start the desktop from the text screen with `oblio-desktop`, and open a terminal with Alt+Enter. Then:

1. Change something in `~/oblio`.
2. `oblio-desktop try` builds it and swaps it in. The first time takes minutes, after that it's seconds.
3. `oblio-desktop official` goes back to the desktop that came with Oblio. Your code stays as it is.

Is your code somewhere else? `oblio-desktop try FOLDER`, with the folder that holds the repositories. If only one of
the two is in it, only that one is built.

**What stays open:** Konsole, Dolphin and other Qt 6 apps, in their places. Other apps, like Firefox, close when the
compositor is swapped. When only the shell is swapped, everything stays open.

## A first try

In `~/oblio/oblio-shell/src/menu/layout.rs`, change `CHOICE_HEIGHT` from 36 to 60. After `oblio-desktop try`,
right-click the background: the rows of the menu are taller. `oblio-desktop official`, and they're back to normal.

## When it goes wrong

| What | What happens |
|---|---|
| it doesn't build | you see why, and nothing changes |
| it crashes right away | the last one that worked comes back |
| it freezes | after about 10 seconds it's stopped and started again, or the last one that worked comes back |
| it runs, but you can't use it | Ctrl+Alt+F3, log in, `oblio-desktop official`, then Ctrl+Alt+F1 |

What happened is in `~/.local/state/oblio/desktop.log`.

## How it works

There are two sets of programs, and the official ones are never overwritten:

| | Where | Who puts them there |
|---|---|---|
| official | `/usr/libexec/oblio` | the packages |
| yours | `~/.local/share/oblio/desktop` | `oblio-desktop try` |

`oblio-desktop` starts `oblio-session` and tells it both places. Each time it has to start the compositor or the
shell, it takes yours if there is one, and otherwise the official one. It also holds the connection that apps use, so they
can reconnect after a swap. `oblio-desktop official` deletes yours.

`oblio-session` itself is always the official one: it's what brings you back.

## Getting other people's changes

`git pull` in both repositories, then `oblio-desktop try`. `oblio-next update` updates the official ones only: while there's
one of yours, that's still what runs.
