# Fixed and infinite: how a desktop uses space

> The maintainer's design, 2026-12-22, with what the research says about it. **Decided**, **proposed** and **open** are kept
> apart. Nothing is built, and the infinite part comes **after** the old desktop has been recreated.
> Evidence: [COMPOSITOR-RESEARCH](COMPOSITOR-RESEARCH.md) · the rest of the plan: [COMPOSITOR](COMPOSITOR.md)

## The model (decided)

A desktop is one of two things, and that decides how you move around it:

| | **Fixed**: the screen is the whole desktop | **Infinite**: the screen is a glimpse of it |
|---|---|---|
| **Tiled** | classic tiling | scrolling, as in niri, but going further (below) |
| **Floating** | the classic desktop | the free canvas |

- Scrolling isn't a mode of its own: it's the way to move around an infinite tiled desktop.
- Fixed is the default. Each keeps its own arrangement and order, so tiled and floating remember how they looked, as in
  the old desktop.

## Infinite and tiled (the maintainer's concept)

niri's strip is exactly as long as its windows. It never sets aside space in screen sizes. Oblio would:

1. **Space grows one screen at a time.** On a 16:9 screen, going right or left adds another 16:9 screen, and another if you
   want more. Going up or down adds one screen too, not a whole row.
2. **Sideways the camera is free. Up and down it sticks to a row.** That's niri's feel, but up and down are *more of the same
   desktop*, not another desktop.
3. **It's one real space.** Up, right, then down ends in the same place as going right:

   ```
   ┌─────────┐   ┌─────────┐
   │    2    │ → │    3    │      start at 1
   └─────────┘   └─────────┘      up → 2, right → 3, down → 4
        ↑             ↓           the same 4 as: 1, right
   ┌─────────┐   ┌─────────┐
   │ 1 start │   │    4    │
   └─────────┘   └─────────┘
   ```
4. **The minimap appears when you leave the first screen**, never on a fixed desktop. It grows with the space and shows where
   your programs are. Moving programs from the minimap itself is probably wanted, but that's for later.
5. **Zooming out shows more rows**: two, for example, instead of one. You can still move around freely.
6. **A new window snaps into the arrangement**, also while zoomed out. *(The maintainer's first guess, not settled.)*

**Infinite to fixed:** what lies outside the fixed screen is minimised. *(First answer, details open.)*

## What the research says about it

**For it**
- Losing windows out of view is the main complaint about strips. A minimap that appears by itself answers that directly.
- "The world grows with what you use" is where Muse ended after trying an endless canvas, and what a driftwm user asked for.
- A small, orderly 2D space is still missed by users of the old macOS Spaces grid. Endless seems to be the problem, not 2D.
- It makes fixed and infinite one mechanism: a fixed desktop is a space of one screen that doesn't grow. *(Our reading.)*

**To watch**
- No project was found that does this. One attempt on niri planned a shared sideways camera and never connected it: every row
  kept its own, so going down landed somewhere else. Rule 3 needs **one sideways position for all rows**, from the start.
- Free window sizes, undisturbed neighbours, rows that line up: every strip studied gives up one. Here **the screens line
  up, not the windows**, and the price is empty space. A window opening in one row must not move the other rows.
- A minimap wasn't shown to be enough alone: a PaperWM user still lost windows with one. Search and Super+Tab stay the second way.
- X11 apps: Smithay cuts their positions to 16 bits, so past about 32,000 pixels they wrap. That's 17 screens of 1920 pixels
  sideways, or 8 of 3840. The space needs a limit, or those apps their own handling.

## One engine, split in two (decided)

Every arrangement shares the floor and keeps its own rules. "Design A" of three:

| Shared | Each arrangement's own |
|---|---|
| camera, pointer and touch, drawing, animation, overview, minimap, search, undo, frame timing | where a new window goes, what neighbours do, resizing, dropping, what the arrow keys mean |

- **A. Slots and points (chosen).** A desktop owns its windows and keeps one arrangement and one camera for each way of using
  it. Tiled stores *slots*, floating stores *points*. The most code, and no finished example was found.
- **B. Rooms on one ground (kept possible).** Every desktop is a room on one huge plane. Two rules keep the door open: an
  arrangement can fill any rectangle, and a camera can look at any world.
- **C. One plane, modes push windows around (rejected).** The least code, but a window remembers only one place.

**From the first version, even for a fixed desktop**
- One place converts between world and screen. Rounding to whole pixels happens once, at the end, and knows the zoom.
- Every arrangement hands the drawing the same list of placed windows.
- A camera has x, y and zoom, even where nothing uses them yet.
- Unseen windows still get about one frame a second. "Unseen" depends on where they are, not on their desktop.
- The overview never writes to a desktop's camera or arrangement, except through a deliberate edit with undo.

## The free canvas

Infinite and floating. **Built last, and only shipped if it survives weeks of real use** (decided). Proposed for it:
- It grows by screens and shows the minimap, like the tiled one, so it always has an edge.
- Nothing moves by itself. A new window takes a free spot near the focused one.
- One key goes home, another goes back to where you were. Work happens at 100 %; zooming out is for looking around.
- Mouse alone and keyboard alone are both enough.

## Order (decided)

1. **Recreate the old desktop**, on the new compositor, fully working: fixed, tiled and floating. The scrolling layout it
   offered isn't part of this: it needs the same foundations as infinite space, so it comes with that.
2. **Then** try infinite and tiled, with its minimap.
3. **Last**, the free canvas.

## Open questions

None of these block the first part.

| Question | Proposed |
|---|---|
| If up and down are more space, how do you reach another desktop? | shortcuts, a gesture of its own, and the overview's row of desktops |
| When does an added screen go away? | when it's empty, at the edge, and you've left it |
| Does a new window split the screen you're on, or open beside and grow the space? | open beside, as in niri; only that row moves |
| Up and down with windows stacked in a column? | first through the column, then to the next row |
| May a window lie across two screens? | yes: sideways the camera is free |
| Back to infinite: do the minimised windows return? | yes, those the switch itself minimised, to their old places |
| Several screens? One desktop covers all of them (decided), but a shared infinite space was hard elsewhere: menus of older apps, different scales | open: to be worked out before infinite space is planned |
| Portrait screens? | the same, turned: free up and down, sticking sideways |
| How long does the minimap stay? | shown while moving, then fades; can be pinned |
| How much zoom, and is it for working or only looking? | looking; to be tried |
