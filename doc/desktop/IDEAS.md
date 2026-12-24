# Ideas to explore

New concepts for the desktop. An idea here is not decided, planned or promised; the first usable desktop doesn't wait
for any of them. One that's taken on moves into the plan and leaves this file.

For each: what the person would see, why it's worth it, what it would ask of the design, what's unknown.

## An infinite canvas of windows [Navigation Mode]

- **What:** windows live on a surface larger than the screen, and you move across it.
- **Why:** more room than workspaces give, and a feel of Oblio's own. niri does something related: windows in columns
  on an endless strip.
- **Asks of the design:** a window's place shouldn't be tied to the screen's edges from the start, or this gets
  expensive to add later.
- **Unknown:** how it lives together with tiled and floating modes, desktop icons and several screens.
- **State:** never built, in the old Oblio either.

**EXTRA NOTES (from me):**
- What is the desktop? Is the screen the whole world or is the screen just a glimpse into the desktop world?
- Niri already introduces this concept, in a sense. while KDE / Windows / Hyprland make THE SCREEN be the world, Niri was among the first to give navigation beyond the screen. An app can sit at the very end of the scroll, and you never have to swtich the workspaces.
- So therefore, we must organize and understand what a truly headache-free "infinite canvas" world would entail for a desktop and how can the user navigate it, without losing themselves in it? How do they keep track over a desktop world, when the world can go not just left to right, the way niri does, but maybe even up and down? that would be a step that hasn't yet been fully integrated yet ALONGSIDE the user experience.

## Tiled mode [Navigation Mode]

- Classic behaviour, fully featured and dynamic. Adapts based on your current layout. All features that exist should be implemented, from all window managers, not just hyprland alone, but stuff like Niri too - "all featuers", as in what you'd find from the main competition of window managers such as Hyprland, Niri, Dwm, Mango etc.

## Floating mode [Navigation Mode]

- Partly already implemented. Leading titans for the classic desktop floating mode: Windows, KDE, macOS, even Gnome.
- States are remembered between these navigation "modes", like tiled and floating. And the layouts shall not interfere with one another.

## Minimizing windows

- Should always be available, no matter the navigation mode you are currently in. heavily dependent on the existence of a "dock", since the dock is one of the main ways to to access running apps, even if minimized. 
- Oblio-Arch already has extremely solid logic behind how everything should work, and we shall take in consideration the general architecture of it. We shouldn't take as gospel its IMPLEMENTATION, but rather its philosophy, which is good philosophy. It came from many trials and errors, and there shall not be a single aspect of it that is missed (to reiterate: logic only, not ALSO implementation necessarily)
- New, unadded idea: minimized apps could be separated in their own spots in the dock, the same way Apple's macOS does it. it's extremely interesting and fun as an idea. imagine you minimize, and then your app, with its "preview" that is also found in its preview-card-on-hover takes, but leaves it in its own spot, so you may always be able to bring it back, without having to hover over. obviously, this would entail the removal of our current "preview card" logic, but that's not an issue, necessarily. maybe we may have various modes on how "minimized apps" can be displayed. this is an idea to keep ruminating on. proper organization of minimized apps is definitely good

## Searcher

- already implemented in QML. it's super clean, simple. our own rofi, but extremely clean and useful, without any headache
- new idea for "searching" anything, either directly in the searcher or in a Launcher: have a comprehensive list of all installed apps, and SEPARATE THEM from the list of system settings, preferences, like "Wallpaper" or "Appearance" or "Settings" <- these are desktop/shell related

## SUPER+TAB App Carrousel / GTA-like Running-apps wheel (regardless of their minimized status)

- To expand further on accessing apps, let's talk about two ways, one which i feel hasn't been done before: the SUPER+TAB Carrousel. 
- There shall be a classic way, the way both Windows and KDE do it through SUPER/WIN + TAB. scrolling through active minimized/unminimized apps regularly. left, to right, in the order they've been opened by the user. simple.
- Secondary way: Wheel, GTA Weapon wheel style. Imagine if instead of an array-like carrousel, that goes from left to right, you had a WHEEL. i think it'd be a lot more interesting, and even faster, potentially.
- the SUPER+TAB menu, regardless of its form, should give you the ability to also close them. would be cool if you also had some form of indicator, showing you if that app is currently minimized or not.

## KDE's Overview / macOS' Mission Control / macOS App Expose ... => The Workspace Editor

- This is the most complicated and experimental side to everything, even though "Infinite Canvas" is literally written above it.
- Overview / Expose try to achieve something, yet the struggle is still there: get a glimpse at every active app, and decide where to go next on your desktop. 
- Main issue i have with it is the fact that it just always feels hard to navigate, like it's hard to track down my apps. why do i need the Mission Control / Expose / Overview, when i could literally implement the app wheel and have it be faster and easier to read? because, in my opinion, the overview is trying to "organize spatially" what you have, yet it always feels arbitrary and there's no hard rule or true "organization" behind it. just a presentation, and you have to figure out what exactly is in there
- My pitch: what if you simply zoom out, the way overview/expose does, everything REMAINS organised on your desktop the way you know it, but you also get your minimized windows, maybe in a "smaller" format, letting you know "HEY! don't forget about these" kinda like

if your desktop looks like this...

TWO MAIN WINDOWS, split, fullscreened (non minimized), alongside 3 other MINIMIZED windows:
-------------------
|        |        |
|        |        |
|        |        |
|________|________|

       _ _ _ <- minimized apps
       
then, the overview zooms out:

     ------ ------
     |    | |    |
     |____| |____|
     
      □   □   □  <- actually previewable

it's extremely difficult to comprehend fully how the infinite canvas would work in tandem with the overview. because the infinite canvas would have its own state that would temporarily be violated by the overview if the overview steps into the world of the infinite canvas...

POTENTIAL SOLUTION:
- keep infinite canvas as its own, extended world of the normal floating / tiled classic desktop. paired in navigation to the similarities of something like niri
- keep overview / mission control / expose as a small "workspace of apps"
- the potential overview features: the ability to GROUP and organise certain programs yourself. close one program that is grouped or favorited? no problem, it becomes a simple icon that can be launched from the overview at any moment.
- the example above STAYS relevant for an overview mode. overview mode is NOT infinite, whereas the infinite canvas IS. what would happen if you go from infinite canvas -> overview? simple. infinite canvas enters a "fit to screen" mode, and underneath it you also have your minimized apps, small, the exact same way it's described above. so overview literally takes ANY [navigation mode] and turns it into a "fit to screen", macOS style (mission control / expose), while minimized apps show, but smaller
- therefore, NO navigation mode may lose its state or be altered directly from overview. rather, overview becomes a mini "desktop organizing / navigating tool" that already accesses the current navigation mode

QUESTIONS:
- should the overview / expose have a direct way into EDITING the layouts? in any way? all a classic expose does is it basically gives you another way to preview and navigate things, albeit not that "solid" of an experience, really. SHOULD it be able to edit the layouts, or not? that is a really profound and important question that must be answered, in some sense.

## Navigating Workspaces / Multiple Desktops

- so, say you go into overview. you have the classic KDE / macOS style "desktop rectangles above", AND maybe also the [+], which tells you you may add as many desktops as you wish. that's good!
- BUT - what if we include the niri option of having the "navigation towards a different desktop" also be a spacial thing? 
- KDE already has this sort of animation, and ultimately, switching from one desktop to another is only a matter of a visual component, because all a desktop is is basically a state-driven grouping of windows. it would make no difference if we gave it the illusion of having them all be part of the same "spacial world"

## Workspace / Desktop Minimap

- experimental concept. it would allow the user to navigate their workspace / possibly other workspace through a small minimap. it should allow the user to move windows around.

**Pond, by Butterfly:**
- to study: Pond OS by Butterfly [https://github.com/bflycomputer]
- unfortunately, the minimap that PondOS incorporates is super primitive
- even though Pond ships Niri by default, Niri does allow you to still tile windows, similarly to the way Hyprland does. problem is that Pond ignores that, and it confuses you: moving an app "down", underneath another app only means that you move it into a completely different desktop. inefficient, weird, confusing. not really good UX. though, the idea of a minimap is really cool

- STILL NEEDS RESEARCH / development of philosophy / architecture. user friendliness

## The Launcher

- includes the features that the "Searcher" does. otherwise, it's pretty useless.
- you can shutdown / log out / sleep / restart from here too!
- pretty obvious that we need a classic Windows/KDE style launcher. need researching about how much a classic windows launcher can do for you and what is the extent that stuff like windows/kde/cinnamon has done to make it a pleasant experience (things such as categories, pinned apps etc.)
- potential macOS / Gnome style launcher too? ability to switch? how would that work? would it be cool to be able to categorize this style of a launcher on folders too, or pin, or favorite? just like a mini-desktop of "apps"? this style of launcher is basically the equivalent of what an Android phone does when you go to the "Apps search" function and you can see all of them in one spot. i just wonder what could entail the ability to personalize this space
- potential hybrid launcher that also shows active apps and the ability to manage them? the concept of switching between workspaces in your laucher is very Gnome-esque. not sure what macOS does, but that's something to think about
- generally, a launcher is simply a flat list, not something interactive, the way Overview is.

## Other small cool things

- screenshot tool
- shaking your mouse starts making it bigger, KDE style
- super+ctrl+mousewheel scroll = zoom in / zoom out on the desktop where the mouse is (really cool)
- more small cool features to be discussed / researched...
