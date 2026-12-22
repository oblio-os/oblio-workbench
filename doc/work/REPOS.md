# Repositories

All under the GitHub organization **`oblio-os`** (created 2026-12-18; `oblio` was taken). The maintainer owns it; every commit
follows the hard rules (PRINCIPLES).

Splitting rule: a repository = something with its own deliverable and its own release lifecycle. Start with few; split
only when something earns it.

| Repository | Holds | Produces | Releases |
|---|---|---|---|
| `oblio-core` | the base system's Debian source package: `debian/`, `files/` (laid out as on `/`), `tools/deb-build`, `tools/release` | 11 `.deb`s | tag `vVERSION` → immutable GitHub release; then lines into `oblio-archive` |
| `oblio-installer` | the installer, the ISO build, the source collection | the installer package + ISO + source | tag `vYYYY.MM.DD` → immutable pre-release; then lines into `oblio-archive/installers` |
| `oblio-workbench` | the working environment: `./wb`, the lab (VMs, tests), the working docs (`doc/`) | nothing installable | not released: `main` is what people clone |
| `oblio-archive` | channels, `installers`, the key's public part and `make-key`, the publish tools, the site | the signed apt archive and installer list on Pages | every push to `main`, after the maintainer approves the signing |

Settings that matter: immutable releases on `oblio-core` and `oblio-installer`; environment `archive` on
`oblio-archive` (branch `main` only, reviewer tudorblank, secret `OBLIO_SIGNING_KEY`); Pages from Actions; org 2FA on;
plan Free, no payment method. GitHub Actions are pinned by commit.

Not yet, on purpose:
- A front door (`oblio`: what Oblio is, docs for people using it, release notes): once there's something solid to use.
  The working docs are public already, here in the workbench (decided 2026-12-22).
- `oblio-iso`: folded into `oblio-installer` (the maintainer, 2026-12-21).
- `oblio-backports`: only when the system itself needs a newer package.
- `.github` (org profile, shared workflows).
- With the desktop: the compositor, the shell, apps, artwork.

Also there: `oblio-installer-trial` (private), the trial run of the first installer release; it can be deleted.
`tudorblank/oblio` (the Arch system) is retired; its copy is `oblio-arch/` locally. Before it goes private, any machine
still running Arch Oblio needs its `[oblio]` block removed from `/etc/pacman.conf`.

## Locally

The workbench holds the rest: `./wb setup` clones the three repositories into its `src/`, or next to itself when `oblio-core` is
already there (how the maintainer has them: four repositories side by side); VMs, sticks and caches go in
its data folder ([WORKBENCH](WORKBENCH.md)).
