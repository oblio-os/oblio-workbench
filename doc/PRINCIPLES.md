# Principles

The tests every decision goes through, written down when the rewrite on Debian began (2026-12-18), with the working
rules carried over from the Arch version. When a principle here and a proposal disagree, the principle wins or gets
changed on purpose, with the maintainer.

## Hard rules

These come before everything else below, and before any default of any tool.

- **No footprints.** Commits, pull requests, code, comments, docs and file names never name a tool, an assistant or a
  vendor that helped make them: no `Co-Authored-By` lines, no "Generated with". A commit is one plain line, by a
  person. The maintainer commits as `tudorblank <118472364+tudorblank@users.noreply.github.com>`, never with a public
  email. This overrides any tool's default attribution.
- **Nothing goes out without the maintainer's yes.** Every push to an `oblio-os` repository, tag, release, channel
  change, new repository or repository setting, whatever its nature, a test or a one-line fix included: built and
  tested locally first, then a **review** (what changed, what was tested, what wasn't, what could go wrong, and exactly
  what would be sent where), then the maintainer's explicit yes. A yes covers that one thing only, never the next one.
  Contributors send pull requests; the maintainer decides. Steps: [work/RELEASING](work/RELEASING.md).
- **Plan first.** Every decision is a plan the maintainer reviews before anything is built. Small steps, one at a time.
- **Never on the machine you work on.** Oblio is tested in VMs and containers. Never restart, log out or crash the
  session of the computer you're working on, never turn off its network, never write to its disks outside the
  workbench's folders, never install on it without asking its owner.

## What Oblio is

1. **A calm, public distribution.** For anyone who is done distro hopping. It serves the user and never makes them
   responsible for keeping it working. "Coming home": you learn it once and never think about it again.
2. **Stable first, always.** Stability > efficiency > newness. The bleeding edge gives less than it costs.
3. **Still alive.** Calm doesn't mean frozen. Oblio keeps experimenting (tiled + floating, desktop icons, glass, an
   infinite canvas), but only what is stable ships to users.
4. **Opinionated, not a framework.** Customizable within Oblio's own clear limits, like Mint (and Gnome to a degree).
   What's offered is what exists; there's no escape hatch into arbitrary scripting. This prevents fragmentation and
   maintenance that grows forever.
5. **Minimal and compatible.** No bloat, nothing unneeded. Runs on as many machines as possible. Both at once, the way
   the Arch core did.
6. **Owns what it depends on.** The diagnosis behind the whole rewrite: the old system was fragile because it leaned
   on projects outside Oblio's control (Hyprland most of all). Each outside dependency is a promise someone else has to
   keep. *Test for every new piece: does this add a promise we can't check, or one Debian already keeps for us?*

## The rules of the base

7. **Debian stays Debian underneath.** Debian's quality checks are the safety net, and they only hold if Oblio
   doesn't fork Debian. Oblio *adds* packages; it doesn't rebuild or replace Debian's (no same-named package at a higher
   version) unless there's a written reason in DECISIONS.md. No packages from testing or unstable on a user's system.
   Backports only for a short, named list of packages.
8. **Configure through drop-ins, never by editing Debian's files.** Use `/etc/X.d/`, `/usr/lib/systemd/*.d/`,
   `sysctl.d`, udev rules, owned by an Oblio package. Editing a Debian config file makes dpkg stop and ask the user
   during an upgrade, which is exactly the kind of thing Oblio must never do. A file with no drop-in mechanism:
   `dpkg-divert`, sparingly, with a reason.
9. **The core stands alone.** After installing it, a user has the core only: a complete, fast terminal system. Anyone
   can build their own desktop on it. No desktop is forced on them.
10. **Releases only when stable.** A release happens because things are ready, not because a date came. Buggy, untested
    or "wacky" isn't a release. A user's space is never disrupted.

## The desktop (decided directions, details later)

11. Rust throughout where Oblio writes code: the compositor (on Smithay) and the shell's backend. The shell's frontend
    is still **open**.
12. The shell is its own process with its own channel to the compositor, so a problem in the shell never takes the
    session down. What the compositor draws with (wgpu or OpenGL) is **open** ([desktop/QUESTIONS](desktop/QUESTIONS.md)).
13. The liquid glass effect stays. So do desktop icons and optional title bars.
14. Config: one `~/.config/oblio/` folder, always in sync with the Settings UI. That's the full extent.

## How the work is done

- **Slow and deliberate.** Think it through, research, analyze, then build. This is meant to last and to stay
  maintained. Nothing gets rushed.
- **Tested, not assumed.** Say when something couldn't be tested. Facts about Debian get checked on a real Debian
  system (a VM) before anyone relies on them; until then they're marked *to verify*.
- **Plain language.** Not everyone working on Oblio knows Linux internals. Explain the why.
- **One source of truth.** No duplicated logic, no magic numbers, every limit named or measured.
- **Measure speed claims.** Every "faster" or "lighter" comes with a before and an after number (the old system's
  MEASUREMENTS.md discipline carries over).
