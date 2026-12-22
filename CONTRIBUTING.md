# Contributing

Thanks for wanting to work on Oblio. This repository is the way in: it's how the maintainer works too.

## How a change goes

1. **Set up** with `./wb setup` (README).
2. **Talk first about anything big**: open an issue in the repository it concerns. Oblio is deliberately slow and
   opinionated ([doc/PRINCIPLES.md](doc/PRINCIPLES.md)); a short conversation saves a long pull request.
3. **Change it** in that repository's clone (`src/`, or next to the workbench), on a branch of your fork.
4. **Test it in the lab**, never on your own machine: build, install or update a VM, check what you changed. Say in
   the pull request what you tested and how, and what you couldn't test.
5. **Update the docs** in this repository's `doc/`: the part you changed ([doc/README.md](doc/README.md), "Keeping
   them true"). A change that makes a doc wrong isn't finished.
6. **Open a pull request** in that repository, with the doc change as a pull request here.

The maintainer reviews, and decides what goes in and when it's released. Releases follow
[doc/work/RELEASING.md](doc/work/RELEASING.md).

## Commits

- One plain line that says what changed, written by you.
- **No tool or vendor names** anywhere: no `Co-Authored-By` trailers, no "Generated with" lines, in commits, pull
  requests, code, comments, docs or file names. If a tool adds them by default, switch that off. This is a hard rule.
- New shell scripts: bash, `set -euo pipefail`, clean with shellcheck. Keep each script's first comment saying what it does
  and how to run it.

## Making the workbench better

Found a better way to do something? A test that should exist, a step that's still done by hand, a VM setup others
would need? Add it here: that's what this repository is for.

- New lab scripts go in `lab/` (tests of one area in a subfolder). Get paths from `lib/env`, never from your own
  home folder: the first lines of any lab script show how.
- Something used often gets a `./wb` command, and a line in [doc/work/WORKBENCH.md](doc/work/WORKBENCH.md).
- Keep it changing nothing outside the workbench and its data folder, and never using sudo.
- Before sending it: a fresh clone with an empty data folder (`OBLIO_WB_DATA=/tmp/wbtest ./wb setup`) still gets
  through setup and your new path.
