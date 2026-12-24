# The rules of the desktop

> **What it is:** every rule Oblio's desktop has today, in one place: what the Arch-based desktop did, read from its
> code file by file, plus what was decided since. Written 2026-12-22 from reading; nothing was run for it.  
> **Connects to:** [DECISIONS](../DECISIONS.md) (the decisions, short) · [STEP-1](STEP-1.md) (which of these are built first) ·
> [OLD-DESKTOP](OLD-DESKTOP.md) (where the old code is)

**How to read it.** Every rule has a code, like `MIN-4`, so code, tests and conversations can point at it. A code never changes
its meaning; a rule that goes moves to "Gone".

| Mark | Means |
|---|---|
| *(none)* | a rule of the old desktop. It holds because the old desktop is being recreated; the maintainer can still change it |
| **new** | decided on 2026-12-22, or part of the step 1 plan approved that day |
| **changed** | an old rule, replaced by a decision |
| **open** | nobody has decided. Collected under [Questions](#questions-for-the-maintainer) |
| **later** | decided, but not in the first desktop |
| **proposed** | written in a plan, not decided yet |

**Words.** A *desktop* is one workspace. *Icons* are the files shown on the wallpaper. The *shell* is everything Oblio draws around
windows: bar, dock, menus, settings. *Minimised* means hidden but running.

---

## The laws

If a rule further down disagrees with one of these, the law wins.

- **LAW-1** One owner per fact. The compositor owns windows, their state, focus, layout and timing. The shell shows them and asks.
- **LAW-2** Whatever opens or comes back gets the keyboard, and the pointer never jumps.
- **LAW-3** The window you use is never hidden. It's in front of every other of its kind, and whatever would cover it makes way (`TOP-2`,
  `FULL-6`). **changed** *(first it was in front of every other, whatever its mode)*
- **LAW-4** A window comes back to where it was. It's never moved to where you are.
- **LAW-5** Every window remembers. After minimised, maximised or fullscreen it's back where it was. Only switching between tiled and
  floating is different: then it adapts to what's there now (`MODE-4`). **changed**
- **LAW-6** Looking never changes anything. The overview, the minimap and the switcher are views; only a deliberate action edits. **proposed**
- **LAW-7** Nothing disappears before what replaces it is really on screen.
- **LAW-8** Every wait has a deadline, and it ends where the animation would have ended.
- **LAW-9** A new wish finishes the old one first. Never two half-done animations fighting.
- **LAW-10** A broken shell never takes the windows with it, and never traps the keyboard.
- **LAW-11** No window is ever lost: it's visible, or listed as minimised, or on a known desktop.
- **LAW-12** Nothing a person uses is dropped or changed without asking the maintainer. *(A "duplicate" key was once removed. It was the
  one in use.)*
- **LAW-13** What can't be undone asks first. Small things don't ask: they can be undone for a few seconds instead. **new** *(the undo)*
- **LAW-14** Never cut the person off: not from their session, their network, or their screen.
- **LAW-16** A broken app never takes the desktop with it, whatever it sends. Only that app looks wrong. **new**
- **LAW-15** Settings never break on an update, and a broken file never replaces a working one.

---

## Windows

### Places

- **WIN-1** Every window has a number that's never used twice.
- **WIN-2** A window has one place for tiled and one for floating, each kept on its own. **new** *(the old desktop only kept the floating one)*
- **WIN-3** A new floating window comes around the mouse, 60 % × 65 % of the room that bars leave, and all of it inside. An app that
  draws itself smaller is around the mouse too. If another window is exactly there, it's 30 pixels further, to the side with more
  room, starting over after 6. **changed** *(it was centred on the screen)*
- **WIN-4** Floating places are kept relative to their screen, because a desktop can come back on another one.
- **WIN-5** A floating place is never lost to a smaller screen: the window is shown where it can be reached, and its real place is kept
  for when the big screen returns. **new**
- **WIN-6** Floating windows remember their size.
- **WIN-7** Default look: a border of 2, corners of 10. Around tiled windows, 10 pixels between two of them (`inner_gap`) and 20 at the edge
  of the screen or a bar (`outer_gap`). All adjustable. Only the tiled space has these gaps: menus and other small parts never do.
- **WIN-10** Every window has a border, and by default nothing else around it. Its colour says which window is in use. You can
  change four things, for all windows at once: how thick it is, its colour on the window in use (the accent colour), its colour on
  the others, and how round the corners are. **new**
- **WIN-11** A window's frame and its content always change together, in the same picture. A window never jumps when its title bar
  or border changes. **new**
- **WIN-8** A window's edge can be dragged to resize it, from equally far on both sides of the border: 10 pixels, adjustable.
  Buttons on the title bar come first. **changed** *(it was 30 pixels, outside only)*
- **WIN-9** Tiled windows don't overlap and fill the free room. When tiles change, you see the new ones in one step, once every app has
  drawn its part: never a hole, an overlap or a stretched window in between. A closed or minimised one stays until its place is
  filled. Nobody waits longer than 0.15 seconds for a slow app, and the next time not at all, until it draws again. **new**
- **WIN-13** A window is one thing, border and all: a click on it never goes to what's behind it. **new**
- **WIN-14** What you drag leaves your hand when it's not what you grabbed any more: you can't see it, it got another shape, or the
  tiles around it changed. It never moves on unseen. **new**
- **WIN-12** Between two tiles, you drag the line: one side grows, the other shrinks, and no window gets smaller than it can be. You can
  grab it anywhere in the gap, or from anywhere on a tile with Super and the right button. The outer edges don't move. **new**

### Maximised and fullscreen

- **FULL-1** Super+D: the window takes the whole space of the tiled windows, over them, with the same outer gap, border, title bar and
  round corners. Super+F: the whole screen and only the app, without border or title bar, whatever the settings say. The same key
  brings it back. **changed** *(a maximised window used to go up to the edges, with square corners)*
- **FULL-2** After fullscreen, a window is what it was before: maximised, or back at its place. Unless another window ends it: `FULL-7`.
  **changed**
- **FULL-3** What you can't see isn't drawn, and its app is told it can rest: minimised windows, other desktops, the tiles behind a
  maximised window, and everything behind a fullscreen one. An app only rests once it has drawn the size it should have. **changed**
- **FULL-4** A maximised or fullscreen window always fills its space exactly, also in the moment that changes size. The app needs a
  moment to draw again; until then its last picture is stretched along. You never see a gap, or a tile behind it. **changed**
- **FULL-5** Pull a maximised window by its title bar, or anywhere with Super, and it gets its own size back under the mouse. It
  takes 8 pixels, so a click does nothing. A tiled one is a tile in your hand then (`MODE-13`). A fullscreen window stays. **changed**
- **FULL-6** Only a tile un-maximises a window: a new one, or one that you use. Then it goes back to its own place. A floating window
  comes on top of it, and it stays maximised. There's one maximised window on a desktop: maximise another, and the first goes back.
  **changed**
- **FULL-7** Any window that appears, or that you use, ends fullscreen: that window gets maximised. For a tile it goes on to its own
  place, because it would hide the tile otherwise (`FULL-6`). **new**

### The cursor

- **CUR-1** Cursor themes are the ones all of Linux uses: a folder in `~/.local/share/icons`, `~/.icons` or `/usr/share/icons`, with a
  folder `cursors` in it. Theme and size are in the settings file and change at once. **new**
- **CUR-2** Apps are told the same theme and size when they open. An app that draws its own cursor keeps the old one until it's
  opened again. **new**
- **CUR-3** A theme that isn't there never leaves you without a cursor: you get the system's. **new**
- **CUR-4** An app may hide the cursor while the mouse is over it. **new**
- **CUR-5** From click to release, the mouse belongs to whoever you clicked: an app, or Oblio when it's an edge, a title bar, or
  anywhere with Super. Nobody else hears of it. **new**

### Menus and tooltips

- **POP-1** A popup isn't a window: no border, no title bar, and it can stick out of its window. The app draws it; Oblio decides
  where it goes. **new**
- **POP-2** A popup stays on the screen. If it doesn't fit, it opens to the other side, moves over or gets smaller, whichever its
  app allows. **new**
- **POP-3** An open menu has the keyboard. A click anywhere outside its app's window closes it, and still does what it always
  does. The same goes for our title bar, edges, and Super with a click. **new**
- **POP-4** A menu closes when you go to another window, or when its window changes shape or the screen changes size. **new**
- **POP-5** Only the window in use can open a menu. **new**

### Tiled and floating

- **MODE-1** Tiled or floating belongs to each window. Nothing but you changes it. **changed** *(it was the desktop's, and switching it
  rearranged every window)*
- **MODE-2** Super+T only says how new windows arrive on this desktop: tiled, or floating. The ones that are there stay as they are.
  **changed**
- **MODE-3** Super+V tiles the window in use, or lets it float. From maximised or fullscreen, you see what you asked for. **changed**
- **MODE-4** Each way, a window adapts to the layout from where you see it, as in Hyprland. Floating: around the middle of its tile, in
  the size it floated with last, and moved over until all of it is in the window space. Tiled: it gets half of the tile that its
  middle is on, along the longer side, on the half that's nearest. **changed** *(it came back to its old place)*
- **MODE-5** Minimising, or moving to another desktop, never changes whether a window is tiled. **changed**
- **MODE-7** A short notice says how new windows arrive now, and doesn't stay in the notification list.
- **MODE-8** The first tiled layout splits the window in use along its longer side, and a split keeps its direction. Master and stack come
  next; the scrolling layout waits for infinite desktops. **changed**
- **MODE-9** The old desktop had one layout for all desktops. **open** (Q14)
- **MODE-10** The mode of each desktop survived a restart of the shell, but not logging out. **open** (Q15)
- **MODE-11** Super+X turns the split between a tile and what's next to it, which can be a group: side by side, or one above the other.
  Each side keeps its share, and nothing else moves. A floating, maximised or fullscreen window has nothing to turn. As in Hyprland, and
  a test compares the tiles with the ones it makes. **new**
- **MODE-12** A new tile shares the one of the window in use, along its longer side, and the mouse says which half it gets. If the window
  in use floats, it shares the tile that the mouse is on or nearest to. **new**
- **MODE-13** Pull a tile by its title bar, or anywhere with Super, and it hangs around the mouse in its own size, while the others fill
  its place. Let go, and it gets half of the tile under the mouse, on the side of the mouse. It never stays behind floating, also not
  when you go to another desktop meanwhile. **new**
- **MODE-14** Super+Shift+arrow moves a tile that way: into the tile past the middle of that side, or past the window it shares with. A
  floating, maximised or fullscreen window doesn't move. **new**
- **MODE-15** Super+arrow uses the window on that side. Nothing moves, also not the pointer (`KEY-7`). You go straight ahead from the
  middle of the window, and stay on that line until you turn. From a tile you go to the tile that touches it there; if straight ahead is
  the gap between two, it's the upper or left one. From a floating window you go to the nearest floating one that way. If there's nothing
  that way, you stay where you are: it never jumps to the other side of the screen. Tiles and floating windows don't mix: Super+P goes
  between them. **new**
- **MODE-16** While you hold Super, the opposite arrow takes back your last step, and so on all the way to where you started. Letting go
  of Super forgets the way, and so does using a window in another way or changing the tiles. So the same arrows from the same window
  always end in the same place, whatever you did before. **new**
- **MODE-17** The direction guide: hold Super for a moment, and the windows that the arrows would take you to get a soft border in the
  accent colour. Not while you drag something. `[windows]` in the settings says whether you have it, and how long the moment is. **new**

### The keyboard

- **KEY-1** A window that opens or returns on a visible desktop gets the keyboard. On a desktop you can't see, it doesn't.
- **KEY-2** "Previous" always means the most recently used window: never the nearest, never the newest. Super+Tab stays on this
  desktop: it never goes to a window on another one. **new**
- **KEY-3** When the window in use closes or is minimised, the keyboard goes to the most recently used one still visible on the same
  desktop. **new** *(for closing; the old one had no rule)*
- **KEY-4** Closing or minimising a window in the background moves nothing.
- **KEY-5** With no window left, the keyboard goes to the icons if they're on, else nowhere. **new**
- **KEY-6** Clicking the wallpaper gives the keyboard to the icons. Any window that gets used takes it back, even the one that was in use.
- **KEY-7** Giving the keyboard to a window never moves the pointer, whichever key or click did it. *(In the old desktop Super+arrows and Alt+Tab
  could move it. That was a bug.)*
- **KEY-8** Three choices: click, with scrolling still reaching the window under the pointer (default) · click only · follow the pointer.
- **KEY-9** In the two click choices, the pointer crossing from one window to another never moves the keyboard.
- **KEY-10** Invisible helper windows of older (X11) apps never get the keyboard.
- **KEY-12** A shortcut is the key itself: Caps Lock changes nothing, and it works with other alphabets too. **new**
- **KEY-11** An app asking for attention. **open** (Q6)

### What's in front

- **TOP-1** From back to front: wallpaper, icons, windows, bar and dock, menus and notifications.
- **TOP-2** Among windows, from back to front: tiles, the maximised one, floating ones, a fullscreen one. Of the same kind, the one you
  used last is in front. **changed** *(for a while tiles could cover floating windows, which made those hard to reach)*
- **TOP-3** A dialog that floats stays above its own window, also when you use that window, and also when it's maximised or
  fullscreen. Other windows can cover it. **changed**
- **TOP-4** Picture-in-picture: small (a quarter of the screen), floating, keeps its shape, shown on every desktop. It was recognised by its
  English title, so not in other languages. Whether it stays on top: **open** (Q2)
- **TOP-5** Panels and menus may appear over a fullscreen window.
- **TOP-6** Fullscreen covers everything, except what's made to be on top of all, and what you're typing in, like a launcher. **new**
- **TOP-7** A menu is in front of all windows, also the menu of something behind them, like the wallpaper. **new**
- **TOP-8** Panels at the top and bottom get their room first, the ones on the sides fit between them (`EDGE-5`). Tiled and maximised
  windows use what's left, and no window's top edge goes under a panel. **changed**
- **TOP-9** While something that isn't a window has the keyboard, no window looks in use. **new**

### Minimise and restore

**The promise**
- **MIN-1** A minimised window keeps running and comes back where it was: same desktop, same place, same size.
- **MIN-2** That includes a tiled window: its slot is kept, takes no room while it's away, and returns with its share of the space. **new**
- **MIN-3** It works in every mode, and the same way from everywhere: key, dock, preview, title bar, the app's own button.
- **MIN-4** It works without the shell. "Bring back the last one" always works.
- **MIN-5** If its desktop isn't the one shown, restoring goes there.
- **MIN-6** Dialogs go and return with their window. Minimise either, and both go. One that opens while its window is away waits
  there, and doesn't take you to it. **changed**
- **MIN-7** Fullscreen and maximised are remembered. **new**
- **MIN-8** Each window is minimised on its own, also when an app has several.
- **MIN-9** A window that closes while minimised is forgotten everywhere, so "bring back the last one" never finds a dead one.
- **MIN-10** Minimised windows survive the shell restarting and the settings being read again.

**The flight**
- **MIN-11** The window flies into its app's icon, and out of it again: the side across the dock gathers first, the move follows, and it
  fades over the last third, inside the icon.
- **MIN-12** The compositor's state changes at once; the animation only shows it later. **new**
- **MIN-13** The gap in the layout closes only after the window has landed in the dock.
- **MIN-14** Coming back, it flies to its real, final place, not to where it used to be.
- **MIN-15** The keyboard moves on when the flight starts, and returns as the window sets off again.
- **MIN-16** A hidden dock comes out for the flight. An app without an icon uses the middle of the dock.
- **MIN-17** With several screens, it flies to the dock of the screen that holds the window's middle.
- **MIN-18** A second minimise or restore finishes the running one first. Show desktop is the exception: its windows go together.
- **MIN-19** A flying window takes a new mode, or a new place, only once it has landed.
- **MIN-20** A window closing in mid-flight takes its picture and everything remembered about it along.
- **MIN-21** The title bar, border and transparency fly with the window.
- **MIN-22** A flight takes 200 ms at normal speed. Goal: a minimise done in about 300 ms, a restore under the old 530.
- **MIN-28** The flying picture never catches a click.
- **MIN-29** Changing desktop while a window flies. **open** (Q19)

**Show desktop** (Super+Shift+D)
- **MIN-23** If anything is showing, all of it goes. If nothing is, what it hid comes back.
- **MIN-24** Only this desktop, which means every screen. Each desktop remembers its own group. **changed** *(there was one group for all, and it
  could jump you to another desktop)*
- **MIN-25** Windows opened since then go with the next press, and return with the rest.
- **MIN-26** A window you brought back by hand leaves the group. **new**
- **MIN-27** When all return, the keyboard goes to the window that had it. **changed** *(it went to whichever landed last)*

### Dialogs and special windows

- **APP-1** Dialogs, file pickers, password prompts and small tools always float, also where new windows are tiled. A window is one
  when it belongs to another window, or when its size can't change. A dialog opens over the middle of its window, in the size its app
  chooses, but no new window that floats is bigger than the window space. You can still tile it yourself. **changed**
- **APP-2** An app is matched by its exact name, never "contains". *(Wide rules caught the wrong apps.)*
- **APP-3** Files opens floating, half the screen wide, under the pointer, and kept on screen.
- **APP-4** Games go fullscreen without decoration; their launchers and small windows float.
- **APP-5** An app can't open maximised by itself. Its own maximise button does work, like Super+D. It may open fullscreen. **changed**
- **APP-6** Fullscreen games may drive the screen's refresh rate. Never a torn picture.
- **APP-7** X11 apps stay sharp on scaled screens.
- **APP-8** Middle click doesn't paste.
- **APP-9** Calculators open small. Windows programs that float open in the middle, and never fullscreen by themselves.
- **APP-10** The shell's own file picker is centred, 42 % × 60 % of the screen.
- **APP-11** Programs running as administrator can't open windows by default. A tool that needs those rights asks for them when it does.
  **changed**

### Title bars

- **BAR-1** One setting, "show title bars", decides for every app you never changed. It's off by default. **changed**
- **BAR-2** Each app can have its own choice, on or off. From then on the setting for all never touches that app. The choice is
  remembered by the app's name, for all its windows, also after a restart. **changed** *(it was a list of apps without one)*
- **BAR-15** An app that draws a bar itself gets no second one from the setting for all, only from its own choice. **new**
- **BAR-16** Never on fullscreen windows.
- **BAR-3** The title bar is part of the window: same border, corners, shadow and glass.
- **BAR-4** Drag it to move the window, also a tiled one (`MODE-13`). Double click maximises or goes back.
- **BAR-17** You can set how tall the bar is, whether the title shows, how big the icons are, and whether the
  buttons are left, right or hidden. Icons never get bigger than what fits in the bar. **new** *(own icons come later)*
- **BAR-5** Buttons on the right: minimise, maximise, close. On the left: close, minimise, maximise. They act when released over the same button; sliding off cancels.
- **BAR-6** Too narrow? Buttons drop out, the ones nearest to the title first. Close stays longest.
- **BAR-7** Any press on it uses the window. Right click: no bar for this app, settings, close.
- **BAR-8** It never ends up above the screen: a window that would put it there is moved down.
- **BAR-9** The title is centred while it fits, then cut with "…". Close turns red under the pointer.
- **BAR-10** The bar and title of a window that isn't in use are dimmer.
- **BAR-11** Scrolling and middle click on a title bar do nothing, and don't reach the app.
- **BAR-12** Dragging a maximised window by its bar brings it back to its own size, or to its tile (`FULL-5`).
- **BAR-13** A double click is two presses within 0.4 seconds and 6 pixels.
- **BAR-14** All text has one font and one size, `font` and `text_size` in `[theme]`: titles, menus and everything later. Capitals
  are equally tall in every font.

---

## Desktops and screens

- **DESK-1** Desktops are numbered, 1 to 10 by key. The bar always shows the first five, more when used, and marks current, used and empty.
- **DESK-2** Go to one by number, next or previous, "an empty one", the wheel, or three fingers sideways. With Shift+number the window goes,
  and you stay where you are. Going along with it is a separate choice. **changed**
- **DESK-3** The change is a quick fade. A camera sliding between neighbours would come with the overview. **proposed**
- **DESK-4** An empty desktop used to vanish. **open** (Q13)
- **DESK-5** The scratchpad: a hidden place for windows, shown over everything with the rest dimmed. Its windows can't be minimised, and it has
  no mode. **open** (Q3)
- **DESK-6** The wheel goes only through desktops that have something on them. Ctrl+arrows go through all of this screen's.
- **SCR-1** One desktop covers every screen, and they switch together. **changed** *(each screen had its own)*
- **SCR-2** A screen extends the desktop or mirrors another.
- **SCR-3** Unplug a screen and its windows move to another one, and go home when it returns. "No screens at all" is normal. **new**
- **SCR-4** A display change is tried at once and goes back by itself after 15 seconds unless it's kept.
- **SCR-5** That countdown isn't the shell's, so a crashed shell can't leave a black screen.
- **SCR-6** "Back" means the last state that was *kept*, however many tries came between. Trying a second screen first undoes the first.
- **SCR-7** A screen is known by its description, not by its plug.
- **SCR-8** Every screen starts at its best mode and 100 %. The size that would suit it is only a hint.
- **SCR-9** Only sizes that give whole pixels are offered. The only screen that's on can't be turned off.
- **SCR-10** When a screen goes, its panels, icons and glass go quietly, and come back with it.
- **SCR-11** The last window on one screen is minimised while another still shows some. **open** (Q7)
- **SCR-12** For each screen: resolution, refresh rate, size, turned by quarters, and its place (automatic, or left, right, above or below
  another). Mirroring or turning it off greys out the rest.
- **SCR-13** A new resolution keeps the nearest refresh rate, and the size if it still gives whole pixels.
- **SCR-14** "Use defaults" goes through the same countdown.

**Fixed and infinite** (full design: [SPACE](SPACE.md))
- **SPACE-1** A desktop is fixed or infinite, and tiled or floating. Fixed is the default. **new**
- **SPACE-2** Infinite tiled: space grows one screen at a time; the camera is free sideways and sticks to rows; up, right, down ends where right
  does; a minimap appears beyond the first screen. **later**
- **SPACE-3** The free canvas comes last, and ships only if it survives weeks of real use. **later**

---

## The shell

### Edges: what the bar and the dock share

- **EDGE-1** Either can sit on any edge, never both on the same one. The one just moved keeps its edge; the other goes to a free one.
- **EDGE-2** Three ways to show: always · hidden until the pointer touches the edge · smart (hides while a window reaches into it).
- **EDGE-3** Hidden, a 3 pixel strip brings it back. It hides 400 ms after the pointer leaves.
- **EDGE-4** "Always" reserves exactly the room it covers. Hidden ones reserve none.
- **EDGE-12** The *window space* is the part of the screen that always-shown panels leave. Tiled and maximised windows fill it, up to the outer gap, new ones
  open in the middle of it. A floating one stays where it was, and only moves when you couldn't reach it any more. A fullscreen one
  ignores it. When a panel comes, goes, moves or changes size, the windows follow at once. **new**
- **EDGE-5** Panels on the sides fit between those at the top and bottom.
- **EDGE-6** Three shapes: floating (8 pixels off the edge), attached (growing out of it), full. Length fits the content or is a share of the edge.
- **EDGE-7** With nothing to show it's gone, and so is its room.
- **EDGE-8** Corners go from square to fully round, 0 to 100 %.
- **EDGE-9** The pointer resting in the gap between a panel and its edge still counts as being on the panel.
- **EDGE-10** In Settings, the edge the other panel uses is shown, greyed out.
- **EDGE-11** A smart panel looked at the windows twice a second, besides after every change. *(Against `CODE-6`; the new compositor can simply say so.)*

### Dock

- **DOCK-1** One icon per app, however many windows. Pinned apps, a divider, then the other running ones in the order they came or were dragged.
- **DOCK-2** One dot per window, four at most, then a plus. In the accent colour when the app is in use, faint when all its windows are
  minimised.
- **DOCK-3** Left click on an app that isn't running opens it.
- **DOCK-4** Left click on a running app that isn't in use: its most recently used window on screen; else one on another desktop, going there; else
  its most recently used minimised one returns.
- **DOCK-5** Left click on the app in use, with one window: minimise it.
- **DOCK-6** The same with several windows: the next one, round and round, minimised ones included. It never minimises. **open** (Q4)
- **DOCK-7** Middle click: a new window. Right click: its windows, new window, pin or unpin, quit.
- **DOCK-8** Drag an icon to move it; across the divider pins or unpins. Dropped far away, nothing changes.
- **DOCK-9** Rest on a running app for 450 ms to see its windows. Moving to another app switches at once. Leaving gives 280 ms of grace; after closing
  a window from there, 1.5 s.
- **DOCK-10** In a preview: click uses the window, middle click or × closes it. Minimised ones are there too, in faded colours.
- **DOCK-11** A click on an icon silences its previews until the pointer leaves. A drag or a menu blocks them.
- **DOCK-12** The previews never grow past the screen; they scroll. They don't follow a moving icon.
- **DOCK-13** It stays out while its menu, its previews, a drag or a flight needs it.
- **DOCK-14** Every screen has a dock, all with the same apps.
- **DOCK-15** Default: bottom edge, 52 pixels, icons grow under the pointer, Files and the terminal pinned.
- **DOCK-16** Previews are live only while in view, at most 30 pictures a second. A minimised window's is taken once.
- **DOCK-17** Minimised windows in spots of their own, as on macOS. **open** (Q18)
- **DOCK-18** Nothing shows that a clicked app is starting, and a pinned app that's gone fails silently. **open** (Q20)
- **DOCK-19** The dock can be turned off, like the bar. **new**
- **DOCK-20** Icons are 60 % of its thickness. They grow by 15 % under the pointer, not during a drag, and shrink a little when pressed.
- **DOCK-21** Pins are saved. The order of the other apps lasts until you log out.
- **DOCK-22** Quit closes all the app's windows, and its menu line says how many.
- **DOCK-23** Pointing at an icon shows its name. An app without a picture gets a general one.

### Bar

- **PANEL-1** Widgets sit in islands: groups, as many as you like, spread along the bar. At least one stays.
- **PANEL-2** The bar is one surface, or each island stands on its own.
- **PANEL-3** Every size on it is a share of its thickness, set in one place.
- **PANEL-4** A widget opens its popup on left click. Right click always opens the bar's own menu, except on tray icons, which have theirs.
- **PANEL-5** Scroll on volume, brightness or desktops to change them. Middle click mutes, pauses music, or turns
  Do Not Disturb on at the bell.
- **PANEL-6** A widget with nothing to show hides: no battery, no backlight. The media player waits 1.5 s, so skipping a song doesn't make it blink.
- **PANEL-7** Widgets: desktops, current app, clock and calendar, media, tray, volume, brightness, battery, network, Bluetooth, notifications,
  power, search, settings, spacer, separator.
- **PANEL-8** The desktops on a bar are the ones of its own screen. *(Changes with `SCR-1`.)*
- **PANEL-9** The first island sits at the start, the last at the end, the others spread evenly between. One alone sits in the middle.
- **PANEL-10** Removing an island removes the widgets in it, at once. It can be undone for a few seconds. **changed**
- **PANEL-11** With no widget to show there's no bar at all. Super+I still opens Settings.
- **PANEL-12** A hidden bar stays out while one of its popups is open.
- **PANEL-13** Media shows the player that's playing, else the first one.
- **PANEL-14** Volume's popup: speaker, microphone, and each app that makes sound, each with its own mute. The speaker and
  the microphone are chosen there too. **new** *(the choosing)*
- **PANEL-15** The clock follows a pattern you choose. The calendar's week starts as in the system's language.
- **PANEL-16** Tray icons: left click opens, middle click and scrolling go to the app. One that only has a menu shows it on left click.
- **PANEL-17** The current app is shown only on the screen where it is, and clicking it does nothing.
- **PANEL-18** One setting for 12 or 24 hours, starting from the language, used everywhere, the login screen included. **changed**

### Menus

- **MENU-1** While a shell menu is open, no shortcut reaches the windows, and a click outside only closes it. A drop-down list inside a page is
  different: that click also does what it was aimed at.
- **MENU-2** Escape, Super+Q, Super+I and Super+R close it. Media keys and "restart the shell" still work.
- **MENU-3** If the shell dies with a menu open, the keyboard comes free.
- **MENU-4** Menus open on the screen in use. A right-click menu has its corner at the pointer, and stays on the screen.
- **MENU-5** Search and Settings close other menus when they open.
- **MENU-6** A popup sits 8 pixels from what opened it, away from the screen's edge.
- **MENU-7** A hint appears after 600 ms of rest.
- **MENU-8** In a text field, Enter or leaving it accepts, Escape puts the old text back. A password is only sent by Enter or its button.

### Search (Super+R)

- **FIND-1** It finds apps as you type. Best first: the name starts with it, then a word of the name, then anywhere in the name, then the
  description and keywords.
- **FIND-2** Arrows or Tab pick, Enter opens, Escape closes. The pointer picks only once it *moves*, so a resting one changes nothing.
- **FIND-3** Apps and Oblio's settings are found together, shown as two groups. **proposed**
- **FIND-4** It opens empty and shows nothing until you type. "No apps match" when there's nothing.
- **FIND-5** It closes as soon as the app is asked to start. If the app is gone, it stays open and says nothing. **open** (Q20)

### Notifications

- **NOTE-1** A card stays 7 seconds, or as long as the app asks, but at least 3. Critical ones stay until closed. One that asks to
  stay until closed does too. **changed** *(those got 7 seconds)*
- **NOTE-2** A line shows the time left. It stands still while the pointer is on the card.
- **NOTE-3** Every card folds away, never vanishes.
- **NOTE-4** Clicking a card does what the app meant by it; without that, it closes.
- **NOTE-5** Cards come in the corner on the bar's side, on the screen in use, and stay on that screen.
- **NOTE-6** The bell keeps the last 100, across restarts. Opening it marks them read.
- **NOTE-7** Notices for the moment only (`MODE-7`) aren't kept.
- **NOTE-8** Do Not Disturb hides cards and still keeps them in the list. Critical ones show anyway.
- **NOTE-9** An app replacing its notification updates the card instead of adding one.
- **NOTE-10** A card shows two lines of title and five of text; the list shows two.
- **NOTE-11** "Clear all" empties the list at once, and can be undone for a few seconds. **changed**
- **NOTE-12** The shell's own messages, like a file that couldn't be copied, are ordinary notifications.
- **NOTE-13** Age is written as "now", "5 min ago", then the time, then the day.
- **NOTE-14** Pictures an app sends along aren't kept after a restart.

### Icons on the desktop

- **ICON-1** They're the files of the Desktop folder, over the wallpaper and under every window. On by default.
- **ICON-2** They use the free room between bar and dock, and follow when it changes.
- **ICON-3** Anywhere, or snapped to a grid. "Keep arranged by" name, kind, date or size sorts them as files come and go.
- **ICON-4** Click selects, double click opens. More than 10 at once asks first.
- **ICON-5** Ctrl+click adds, Shift+click takes a range, a drag on empty space draws a band, typing picks by name.
- **ICON-6** Enter opens, F2 renames, Delete moves to the trash, Shift+Delete asks and then deletes for good, Ctrl+A/C/X/V as everywhere.
- **ICON-7** Dragging inside the desktop only moves icons. Files change at release. Over an app or past the edge it becomes a real drag.
- **ICON-8** Onto a folder: moves into it. Ctrl copies. Escape cancels.
- **ICON-9** **A launcher runs only if it's executable *and* you allowed it.** Until then it shows its real file name. *(Otherwise a downloaded
  "Invoice.pdf" could run a command.)*
- **ICON-10** Each icon keeps its place per screen. If the screen is gone, it borrows a spot on the one in use, and goes back later.
- **ICON-11** A new file takes the first free cell on the screen in use, never one that's taken. A renamed file keeps its place.
- **ICON-12** A name that's taken becomes "name (2)". Nothing half-copied ever shows under its real name.
- **ICON-13** Names are white with a soft shadow, readable on any wallpaper. A cut name shows whole when selected or pointed at.
- **ICON-14** A copy that's stopped halfway says so.
- **ICON-15** Sorted: folders first; dates newest first; sizes largest first; "2" before "10". Turned off, icons stay where they are.
- **ICON-16** Menu of a file: Open, Open with (four apps at most), Rename, Copy, Cut, Move to Trash, Allow Launching, Show in Files.
- **ICON-17** Menu of the empty desktop: New Folder, Paste, Arrange by, Keep Arranged, Open Terminal Here, Change Wallpaper, Desktop Settings.
- **ICON-18** **No file is ever overwritten.** Copies run one at a time, in order. A move to another disk removes the original only when the copy is
  complete.
- **ICON-19** The clipboard is shared with Files. After a cut, the files leave their old place only once they've arrived.
- **ICON-20** Something dropped from another program is copied, unless that program asks for a move.
- **ICON-21** A copy that takes more than a second or two shows how far it is. **changed**
- **ICON-22** A new folder is named right away. Renaming selects the name without its ending. A name with "/" or one that's taken is refused.
- **ICON-23** Only what lies directly on the desktop can be trashed or deleted from it. Nothing has an undo; the trash is the way back.
- **ICON-24** Several icons carried together keep their arrangement. One whose place is taken goes to the nearest free one.
- **ICON-25** If the folder disappears, or can't be read completely, the places are kept until it can. If the Desktop folder *is* the home folder,
  there are no icons.
- **ICON-26** Videos get a picture, made one at a time. One that fails isn't tried again.
- **ICON-27** Starting an untrusted launcher asks. "Trust and Run" allows it for good.

### Settings

- **SET-1** Every setting is defined once: its name, default, range and description. Pages are drawn from that.
- **SET-2** Everything lives in one folder, `~/.config/oblio/`, always in step with the Settings window. **changed** *(it was a state file)*
- **SET-3** A slider shows its effect while you drag, and saves when you let go.
- **SET-4** A settings file with a mistake in it is left alone, never written over, and the running settings stay. **changed** *(it was
  set aside with its date, but now people edit it by hand while Oblio runs)*
- **SET-16** How windows look and their title bars are in `~/.config/oblio/desktop-settings.toml`. When Oblio changes a value there,
  your comments and everything else stay as you wrote them. **new**
- **SET-17** When a new Oblio has settings your file lacks, it adds them with their explanation, at their default. **new**
- **SET-5** A number outside its range is pulled in, a wrong value skipped, an older file brought up to date.
- **SET-6** Display and wallpaper wait for Apply. Closing the window drops what wasn't applied.
- **SET-7** What's offered is what exists: no scripts, no hidden switches.
- **SET-8** `[defaults]` in the settings file says which app is the terminal, the files and the browser, by app id: the name of its
  desktop file, the same id as for title bars. No app's name is in the code. **changed** **open:** passing them on to the standard
  file that other apps read, so a link in any app opens the same browser
- **SET-9** The window: 880 × 600 pixels, moved by its top, resized from any side. The rest of the screen is dimmed, and any click there closes it.
- **SET-10** It opens on the page you left, until the shell restarts.
- **SET-11** Pages: Display, Bar, Dock, Windows, Appearance, Wallpaper, Input, Default apps, Battery, Desktop, Search.
- **SET-12** Closing it also puts back a display change that wasn't confirmed.
- **SET-13** It had no search of its own and no "reset everything"; only the screens could go back to defaults.
- **SET-14** A settings file changed by hand takes effect at once. If that breaks it, the running settings stay.
- **SET-15** Default apps: browser, mail, files, terminal, text, pictures, video, music, PDF. An app that can't open that kind is refused, with
  the reason.

### Look

- **LOOK-1** Light or dark, one accent colour and the fonts apply everywhere: shell, apps, icons, terminal, login screen. Dark by default.
- **LOOK-2** Text on the accent is dark or white, whichever can be read.
- **LOOK-3** A *style* is a material (solid, blur or glass), a tint, an opacity and an outline. Only "Default" ships.
- **LOOK-4** Every part of the shell follows Default until it's given another style. **Apps never do by themselves**; they're added by hand.
- **LOOK-5** A part or app is in one style only. All menus are one part.
- **LOOK-6** Never glass on glass.
- **LOOK-7** Glass appears with the thing it belongs to, by bending more light, not by fading in.
- **LOOK-8** The shell states the exact shapes of its glass. Nothing is guessed. *(Guessing turned the whole screen to glass.)*
- **LOOK-9** Glass and what's drawn on it change in the same frame, and moving glass never shimmers.
- **LOOK-10** Budget on the integrated graphics, per frame: under 1 ms at rest, 3 ms busy.
- **LOOK-11** A failure in the glass never ends the session; plain colour takes over.
- **LOOK-12** A window's shadow only darkens. It never glows.
- **LOOK-13** Fonts were SF Pro and JetBrains Mono, icons WhiteSur. **open** (Q12)
- **LOOK-14** A style sets: opacity, a tint for dark and one for light, outline 0 to 4 pixels, blur 0 to 12, brightness, contrast, saturation, noise.
  Glass adds how it bends light, its edge, its own corners, colour fringes and a highlight, which may follow the pointer.
- **LOOK-15** Nine accent colours, or your own.
- **LOOK-15b** The look of everything Oblio draws itself is in one place, `[theme]` in the settings: accent, background, surface, text,
  dimmed text, font and text size. Nothing has a copy of its own. The accent is for everything that stands out: the border of the
  window in use, the row you're on in a menu. `[menu]` has how round menus are. **new**
- **LOOK-15c** Text is in Inter, unless you choose another font. Not in SF Pro, which isn't open. **new**
- **LOOK-15d** The shell has one menu type. A menu is only a list of rows, and its size follows from them. The rows' icons are
  WhiteSur's. **new**
- **LOOK-15e** No animations yet, anywhere: first everything has to work. **new**
- **LOOK-16** A new style is called "Style 1", "Style 2" and so on, with blur at 70 % opacity. Removing one asks nothing and can be
  undone for a few seconds; its parts go back to Default, which can't be removed. **changed** *(the undo)*
- **LOOK-17** On an app, opacity covers the whole window, and the app keeps its own colours.
- **LOOK-18** Open apps change look at once. Some newer GNOME apps get the nearest accent now and the exact one when they next start.
- **LOOK-19** A font that isn't installed becomes the system's own font for text, and Settings says so.
- **LOOK-20** What's behind glass is redrawn at most 30 times a second.
- **LOOK-21** The look files of apps belong to Oblio: changes made there by hand are overwritten.

### Wallpaper

- **WALL-1** The lock screen shows the desktop's picture, or one of its own.
- **WALL-2** A new picture fades in over the old one. A change during a fade waits for it.
- **WALL-3** A picture fills the screen and is cropped to fit. Without one, there's a plain colour.
- **WALL-4** Pictures come from Pictures/Wallpapers or a folder you choose, or are dropped from Files.

### Motion

- **MOVE-1** One speed setting, 50 to 200 % or off, for windows and shell alike.
- **MOVE-2** Waiting times (`DOCK-9`) aren't animations and don't scale.
- **MOVE-3** Two paces in the shell: 150 ms for what answers the pointer, 220 ms for the rest.
- **MOVE-4** Windows open quickly, without a bounce. Moving may have a spring.
- **MOVE-5** Only one side animates a thing, never both. Nothing invisible keeps animating.

### Sound, brightness, battery, network

- **HW-1** Volume goes in steps of 5 %, never above 100 %. Changing it unmutes, from the bar and with the keys.
  **changed** *(the keys didn't)*
- **HW-2** Brightness never goes below 1 %: a black screen can't be fixed with a slider.
- **HW-3** Volume and media keys work in menus, on the lock screen, and without the shell. Brightness needed the shell. **open** (Q10)
- **HW-4** Low battery: one critical alert at 20 %. Charged: one at 80 %, off by default. Each comes once, and again only after the charge
  moved 3 % back or the cable changed.
- **HW-5** The power profile is chosen from the battery's popup.
- **HW-6** Opening the network list looks for networks once; nothing keeps scanning.
- **HW-7** Disconnecting or forgetting a Wi-Fi network takes a second click. A stray click never drops the connection. Forgetting a
  Bluetooth device can be undone for a few seconds. **new**
- **HW-8** A Wi-Fi password is kept in memory for that one connection. Never on a command line, never in a log.
- **HW-9** A wrong password opens its field again and says so.
- **HW-10** A sleeping second graphics chip is never woken without a reason.
- **HW-11** Brightness steps look equally big to the eye, and every step changes something.
- **HW-12** Volume and brightness show what the computer reports, never what was asked for.
- **HW-13** Only the built-in screen has brightness.
- **HW-14** One network action at a time. Connecting gives up after 40 seconds, waiting for a password after 90, anything else after 10.
- **HW-15** A cable goes before Wi-Fi. "Connected" means there's really a way out, not just a signal.
- **HW-16** A password question that Oblio didn't cause is refused.
- **HW-17** Hidden networks can be joined from the desktop. **changed** Company networks once NetworkManager is in use. **later**
- **HW-18** Bluetooth: a click connects, disconnects or pairs; a paired device is trusted. It searches only while its popup is open, and leaves out devices
  without a name.

### Session, login and lock

- **SES-1** No key ends the session. Log out, restart and shut down are in the power menu, and take a second click. Sleep doesn't.
  The second click may come any time later, until something else is asked; on the login screen, within 4 seconds.
- **SES-2** The login screen remembers the last person and session, and shows that person's wallpaper, picture, colours and mode.
- **SES-3** Nothing on it moves while it waits.
- **SES-4** If it fails to appear twice within a minute, a plain text login takes over. **You can always log in.**
- **SES-5** It opens a person's pictures safely: a strange file there can't freeze it or reveal anything.
- **SES-6** Locking, screen off and suspend never existed in the old desktop. The lock screen should look like the login screen, and stays locked if
  its program crashes. **proposed**
- **SES-7** If the shell crashes, it isn't restarted by itself; Super+Shift+R does it. **open** (Q1)
- **SES-8** Login: the card is on the first screen, the picture on all. Every screen at 100 %, the keyboard as in the text console.
- **SES-9** The list of people shows only if there's more than one. The password field is ready to type in; an eye shows what's typed.
- **SES-10** A wrong password shakes the field and says so. Further questions, like a one-time code, use the same field.
- **SES-11** Its clock follows the system's language, and there's no Sleep.
- **SES-12** Every installed session whose program exists can be chosen.

---

## Keys

Super is held unless written otherwise. In a virtual machine it's Alt, because the computer outside keeps Super.

| Keys | Does | Keys | Does |
|---|---|---|---|
| Return · E · W | terminal · files · browser | arrows | use the window that way |
| R · I | search · settings | Shift+arrows | move the window that way |
| Q | close | Ctrl+Shift+arrows | resize, 40 pixels a step |
| D · F | maximise · fullscreen | 1 to 0 | go to that desktop |
| C · Alt+C | minimise · bring back the last | Shift+1 to 0 | take the window there |
| Shift+D | show desktop | Ctrl+left, right, down | previous, next, an empty desktop |
| B · Shift+B | title bar for this app · for all apps | | |
| T · V | new windows tiled or floating · this window tiled or floating | wheel · Shift+wheel | desktops · window to the next screen |
| X or J | split the other way | P · Shift+P | scratchpad · send there (Q3) |
| Shift+J | keep a tiled window's own size | + and - | zoom, 1 to 3 times |
| left-drag · right-drag | move · resize | S · Print | picture of an area · of the screen |
| Escape, then click | kill a frozen app | Shift+I | pick a colour |
| Shift+R | restart the shell | Ctrl+Shift+Escape (no Super) | task manager |
| **Tab** (**new**) | tap: last window. Hold: all, in the order opened | Alt+Tab (no Super) | next window (Q8) |

- **KEYS-1** Every key is in one list, with a description. The same keys twice is reported, never silently doubled.
- **KEYS-2** App keys follow the default apps.
- **KEYS-3** A picture of the screen is saved in Pictures/Screenshots and copied.
- **KEYS-4** The keyboard layout is the one chosen at installation.
- **KEYS-5** Three fingers: sideways changes desktop, up is fullscreen, down closes. **open** for down (Q5)
- **KEYS-6** Natural scrolling is on for the touchpad, off for the mouse.
- **KEYS-7** Volume and brightness repeat while held. Next, previous and play don't.
- **KEYS-8** Zoom goes in steps of 0.3 and follows the pointer.

---

## Overview and switcher

- **OVER-1** The camera steps back and everything stays where it is, minimised windows small underneath. **proposed**
- **OVER-2** From it you can close, minimise, restore, and move windows between desktops, each with undo. No free resizing. **new**
- **OVER-3** Opening and closing it changes nothing. **proposed**
- **OVER-4** The switcher marks minimised windows, and can close them. Choosing one brings it back. **proposed**

---

## How it's built

The full engineering standard of the old desktop was for C++, QML and Hyprland. These are the parts that hold in any language.

- **CODE-1** Priorities, in order: correct · never cut the person off · light · smooth · simple · measured.
- **CODE-2** Ask, then watch. A click is a wish; the state changes when its owner says so.
- **CODE-3** States that exclude each other are one value, not several switches. Impossible combinations can't be written down.
- **CODE-4** One way in for every change. A request is checked, and refused with a reason if it doesn't fit.
- **CODE-5** Late, doubled or crossed messages do no harm.
- **CODE-6** Wait for events; don't keep asking. No helper programs running at rest.
- **CODE-7** Nothing slow happens where drawing happens.
- **CODE-8** Files are written whole and swapped in. A crash leaves the old one or the new one, never half.
- **CODE-9** Text from outside (titles, file names, notifications) is shown as plain text. *(A window title once made the shell fetch a picture
  from the internet.)* One exception: a notification's text may be bold or italic and hold links, but only web and mail links, never pictures.
- **CODE-10** No secrets in command lines or logs. No commands glued together from text.
- **CODE-11** Failures are visible: one feature stops, a message says why, the rest goes on.
- **CODE-12** Every number has a name or a measurement behind it. "Faster" needs a before and an after.
- **CODE-13** Each rule here gets a test when it's built. Moving things are compared frame by frame; matching still pictures prove nothing.
- **CODE-14** A test that shows nothing proves nothing.
- **CODE-15** Only signed downloads are unpacked or run. A failed build or update keeps the last one that worked.

**Installing and updating it**

- **INST-1** What a person set in Settings is never touched by an update.
- **INST-2** A file the person edited is kept as a dated copy before Oblio's version replaces it.
- **INST-3** Oblio's browser, terminal and file manager become the defaults only if none were chosen.
- **INST-4** Another login screen isn't replaced without asking.
- **INST-5** The shell restarts last, and only if something it uses changed.

The hard rules about commits, releases and the computer you work on are in [PRINCIPLES](../PRINCIPLES.md).

---

## The base system

The Arch base (packages, installer, updates, boot) has been replaced by Oblio's core on Debian. Its rules are kept in one place each and aren't
repeated here: [DECISIONS](../DECISIONS.md) and [parts/](../README.md). What happened to the big ones:

| Arch-based Oblio | Now |
|---|---|
| The base is a complete terminal system; the desktop is added after | kept |
| Nothing touches the disk before the summary is confirmed; Escape goes back a step | kept |
| A snapshot before and after every update, bootable from the menu | kept, with fewer: the last 3 updates and 3 installs |
| One command updates everything, shows what changes, and asks | kept: `oblio-update` |
| Packages signed with Oblio's key | kept, with a new key |
| Incoming connections blocked | kept: the firewall is on |
| Secure Boot had to be off; Limine | works with it on; GRUB |
| iwd and networkd | NetworkManager |
| CachyOS kernels and tuning | Debian's kernel |
| The desktop built parts of itself on the person's computer | packages are built once, for everyone |

---

## Gone

Rules that no longer apply, so nobody brings them back by accident.

- Each screen with its own desktop. *Replaced by `SCR-1`.*
- A terminal hiding while an app it started is open. *Not a default elsewhere, and it caused more special cases than anything else.*
- Minimised windows living on a hidden desktop. *It's a state of the window.*
- The picture staying 250 ms over a restored window, and the fixed 160 ms wait before it flies. *Both worked around Hyprland.*
- Glass pinned to one exact Hyprland version, message files between shell and window manager, the settings file it generated.
- Every change landing on the computer it was written on. *Now nothing is tested there.*
- "Never create `~/.config/oblio`". *It's now the one place for settings.*

---

## Default values

What a new person gets, from the old settings file. All of them can be changed.

| What | Default | Range |
|---|---|---|
| Bar | on, top, always shown, floating, islands on their own, whole edge, 35 pixels | 24 to 56 |
| On the bar | left: settings · middle: brightness, volume, clock, desktops, media, notifications, network, Bluetooth, battery · right: power | any |
| Dock | bottom, always shown, floating, fits its icons, 52 pixels, divider on, icons grow | 40 to 96 |
| Pinned | Files, terminal | any |
| Keyboard goes to a window | by clicking; scrolling reaches the one under the pointer | 3 choices |
| Between windows / at the edges | 10 / 20 pixels | 0 to 60 / 0 to 60 |
| Border / corners | 2 / 10 pixels | 0 to 6 / 0 to 24 |
| Title bars | off, 32 pixels high; per app: no choice of its own | 24 to 48 |
| Look | dark, accent `#e6c784`, text 13 pixels | 8 to 20 pixels |
| Default style | blur 6, opacity 30 %, contrast 89 %, saturation 112 %, noise 6 | see `LOOK-14` |
| Window shadow | 93 %, 4 pixels, firm edge | 0 to 100 %, 1 to 60, 4 choices |
| Animations | on, 100 % | 50 to 200 % |
| Low / charged alert | on at 20 % / off, 80 % | 5 to 50 / 50 to 100 % |
| Key repeat | 25 a second, after 600 ms | 10 to 60, 150 to 1000 ms |
| Icons on the desktop | on, placed anywhere, 64 pixels, 2 lines of name, hidden files off | 32 to 128, 1 to 3 |
| Search | 560 pixels wide, 6 results, 20 % down the screen, descriptions on | 400 to 900, 3 to 12, 5 to 50 % |
| Wallpaper | none; the lock screen shows the same | any |

---

## Questions for the maintainer

Where two rules collide or one is missing. The proposals are only that.

| # | Question | Why it's open | Proposed |
|---|---|---|---|
| Q1 | If the shell crashes, does it restart by itself? | the old decision was **no**, by hand only. The new plan ([COMPOSITOR](COMPOSITOR.md)) says it restarts and catches up | yes, but stop after a few crashes in a row; the key stays |
| Q2 | Does picture-in-picture stay on top? | "the window being used is in front of every other" would bury a video you're watching | yes, the one exception besides dialogs |
| Q3 | Keep the scratchpad? | the old desktop had it; no plan or idea mentions it | keep, after the first usable desktop |
| Q4 | May a dock click minimise an app with several windows? | clicks only go round | no, as before |
| Q5 | Three fingers down closes a window? | easy to do by accident, and it can lose work | no |
| Q6 | An app asks for attention? | it was off and never decided | mark it in the dock, never take the keyboard |
| Q7 | The last window on one screen is minimised, another screen still shows some. Where does the keyboard go? | one desktop covers both | to the last used window there |
| Q8 | Alt+Tab, now that Super+Tab exists? | the old one went to the next window, without minimised ones | the same as Super+Tab |
| Q9 | How does someone with only a mouse minimise or maximise? | title bars are off, and an app's own maximise button does nothing | **answered:** that button works now, and so do ours on the title bar, for whoever turns it on |
| Q10 | Should brightness keys work without the shell? | volume does; `LAW-10` suggests it | yes |
| Q11 | A window opens while another is fullscreen? | the old desktop never said | **answered:** it ends fullscreen, and that window gets maximised (`FULL-7`) |
| Q12 | Which fonts and icons? | SF Pro is Apple's and may not be passed on; the old desktop downloaded it on each computer | something Oblio may ship, chosen with pictures |
| Q13 | Does an empty desktop vanish? | it did; the idea of a [+] needs ones that stay | made by hand: stays. Otherwise it goes |
| Q14 | One tiled layout for all, or one per desktop? | the mode is per desktop, the layout wasn't | per desktop |
| Q15 | Are modes and places remembered after logging out? | they weren't | the mode yes; places when apps come back, later |
| Q16 | Which size wins for a floating window: its last place, the app's remembered size, or a rule for that app? | three owners for one fact, against `LAW-1` | its last place, then the app's size, then the rule |
| Q17 | Icons: undo with Ctrl+Z, and double click on empty space? | left open in the old list | no, and nothing |
| Q18 | Minimised windows with their own dock spot: the default, or a choice? | an idea of the maintainer's; it changes where a window flies and what dots and clicks mean | a choice, after the old way works |
| Q19 | You change desktop while a window is flying? | no rule existed | it lands at once, on its own desktop |
| Q20 | Should the dock and search show that an app is starting, or can't? | nothing showed it | yes, small, and a message if it can't start |

**Answered** on 2026-12-22, each as proposed: Q21 to Q30. They're `KEY-7`, `HW-1`, `LAW-13`, `DOCK-19`, `PANEL-18`, `PANEL-14`, `HW-17`, `APP-11`,
`NOTE-1` and `ICON-21`. On 2026-12-23: Q31, not as proposed (`KEY-2`), and what Shift+number does (`DESK-2`).

## Not checked

- Nothing was run. Where the old window manager stepped in by itself, a rule could differ from what a person saw.
- Several real screens were never tested in the old desktop, only virtual ones.
- The code was read: windows, shell, settings, login screen, files, network, notifications, title bars, setup. Left out: how the glass is drawn (its
  shaders and measuring tools) and the tests.
- The old audit's 4,000 lines were searched for decisions, not read in full. So were the installer's scripts, whose rules are kept elsewhere.
