# The compositor and the shell

> **What it is:** the line between the two programs, so every new feature has one clear home.  
> **Connects to:** [COMPOSITOR](COMPOSITOR.md) (how they talk, and what happens when one fails) · [RULES](RULES.md)

**The compositor runs the desktop. The shell is what you see of it besides the windows.** They are two programs in two
folders, `oblio-compositor` and `oblio-shell`. Neither uses the other's code.

## Where does something go?

1. **Must it still work when the shell has crashed?** Then it's the compositor's: moving windows, switching, closing.
2. **Is it a picture that isn't a window, its border, its title bar or the cursor?** Then the shell draws it.
3. **Is it a program you open, use and close?** Then it's an app with a normal window, like Settings.

Some features need both. Then the compositor *does* it, and the shell *shows* it or *asks* for it.

## The list

| | Compositor | Shell |
|---|---|---|
| **Windows** | where they are, how big, which is in front, minimised, maximised, fullscreen | a dock or a menu that asks for it |
| **Border, title bar, cursor** | draws them, and handles clicks on them | the menu when you right-click a title bar |
| **Desktops** | which there are, and which one is on the screen | shows it in the bar, and asks to switch |
| **Mouse and keyboard** | decides who gets them | handles only what lands on its own pictures |
| **Shortcuts** | catches every key first | opens the launcher when the compositor says so |
| **Background, bar, dock, notifications** | puts them in their spot and keeps their room free | draws them, and says which spot it wants |
| **Menus** | puts them in place, closes them when you click elsewhere | draws the desktop's own, all with one menu type, so they always look the same. An app draws its own menus |
| **Overview, window previews** | draws the windows in them | draws the controls around them |
| **Blur** | makes it: only the compositor sees what's behind | says where it wants it |
| **Clock, sound, network, battery** | nothing | all of it |
| **Opening apps** | the shortcuts for your default apps (`[defaults]` in the settings file), so you're never stuck | everything else, like a launcher |

## How they talk

- They share one file: `~/.config/oblio/desktop-settings.toml`. The compositor makes it and keeps it up to date, the shell
  only reads it. That's how the accent colour is the same everywhere.
- Through Wayland, like any app. That's enough for the background, bars and menus: the compositor doesn't know our shell from
  another one.
- Desktops, minimising and the overview need more than that. They get [a channel of their own](COMPOSITOR.md), later.

## When one stops

- **The shell stops:** the windows stay and work. The background is the compositor's plain colour until the shell is back.
- **The compositor stops:** the shell stops too. It has nothing to be on.
