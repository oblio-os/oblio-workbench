# The desktop

> **What it is:** the planning of Oblio's own desktop. The first version is in the `oblio-next` channel.  
> **Connects to:** [Core](../parts/CORE.md) (what it can rely on) · [Archive](../parts/ARCHIVE.md) (how it will arrive)

The other docs describe what *is*. This folder is the exception: it holds a plan while there's one to make. As pieces
get built they get their own file in `parts/`, and the plan for them is deleted.

| | |
|---|---|
| [GOALS](GOALS.md) | why Oblio makes its own desktop, what's decided, what it should feel like |
| [QUESTIONS](QUESTIONS.md) | what the plan still has to answer, the two big ones first, and the traps |
| [RULES](RULES.md) | **every rule the desktop has today**, old and new, with a code for each, and what's still open |
| [COMPOSITOR](COMPOSITOR.md) | the proposed philosophy, architecture and order of work for `oblio-compositor`, with every idea placed |
| [WHO-DOES-WHAT](WHO-DOES-WHAT.md) | what the compositor does and what the shell does |
| [SPACE](SPACE.md) | fixed and infinite desktops, the minimap, the free canvas: decided, proposed, open |
| [STEP-1](STEP-1.md) | the plan for the first piece: the window logic of one fixed desktop |
| [COMPOSITOR-RESEARCH](COMPOSITOR-RESEARCH.md) | what nine compositors and the big desktops do, with sources |
| [IDEAS](IDEAS.md) | new concepts to explore; none of them promised |
| [OLD-DESKTOP](OLD-DESKTOP.md) | the Arch-based desktop: what it did, and how to choose what carries over |
| [DEBIAN-STACK](DEBIAN-STACK.md) | the versions Debian 13 offers, and what follows from them |

## How the planning goes

1. **Plan first, always.** Every decision is presented to the maintainer as a plan, reviewed, and only then built.
   Small steps, one at a time.
2. **The two big questions first**: how the shell is drawn, and what the compositor draws with (QUESTIONS 1 and 2).
3. **A feature inventory** of the old desktop: keep, change, drop or later (OLD-DESKTOP 2).
4. **Research, one topic at a time**: what exists, what others chose and why, what it costs Oblio to own. Checked on
   Debian in containers and VMs, with sources.
5. **Proposals**: options, honest trade-offs, a recommendation. The maintainer decides; it goes into
   [DECISIONS](../DECISIONS.md) the same day.
6. **Small experiments, each with a yes**, to check one risky assumption at a time.

## Where it runs while it's unstable

- Oblio's releases stay a terminal system until there's a desktop worth using.
- First in VMs. Then on the test laptop (AMD and NVIDIA graphics together, a 165 Hz screen): the only real hardware
  there is, and the machine the old desktop's numbers were measured on.
- Never in the session of the computer you work on.
- Code can be written and built on the machine it runs on: [Working on the desktop](../work/DESKTOP.md).
