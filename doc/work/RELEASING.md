# Releasing

How anything leaves the maintainer's PC. Three kinds of release, each in steps; every step marked **(yes)** waits for the maintainer's
explicit yes, given for that step only.

## The rules (PRINCIPLES)

1. **Built and tested locally first.** Nothing is pushed "to see if it works".
2. **A review for the maintainer** before every outward step: what changed and why, what was tested and how it went, what was
   *not* tested, what could go wrong and how to undo it, and exactly what goes where (repository, tag, channel).
3. **Ask, and wait.** Silence isn't a yes; a yes to one step isn't a yes to the next. Pushing code, tagging a release
   and adding it to a channel are three steps, unless the review names all three. Creating a repository or changing a
   repository setting is a step too.
4. **No footprints.** Before every push:
   ```sh
   git log -n 5 --format='%an <%ae> | %cn <%ce> | %s%n%b'      # author and committer tudorblank, one line, nothing else
   git grep -liE 'co-authored-by[:]|generated with \[[a-z]'   # nothing; also grep for the names of any tool you used
   git ls-files                                     # no such names in file names either
   ```
   After pushing: `gh api repos/oblio-os/REPO/contributors --jq '.[].login'` lists only people: no tool, no bot.
5. **The changelog's date must have passed** when packages are built (`SOURCE_DATE_EPOCH` comes from it).
6. **TEST.md** is gone through before each release; what matters goes into the review.

## oblio-core (a new version of the system packages)

1. Change the code; a new entry in `debian/changelog` (what's new for a person, plainly), dated before the build.
2. `tools/deb-build` → `build/*.deb` (in a pinned Debian container; lintian must be clean).
3. Lab ([WORKBENCH](WORKBENCH.md)): a VM of the previous release updating through a local archive (`./wb archive`,
   `./wb update`), a fresh install from a test stick (`./wb build stick`, `./wb install`), whatever the change needs.
4. Review → **(yes)** → commit (one plain line), footprint check, push. `build.yml` must be green.
5. Review → **(yes)** → `git tag vVERSION` (`~` becomes `_`, `:` becomes `%`), push the tag. `build.yml` builds and
   publishes an immutable release with `SHA256SUMS` and the channel lines in its notes.
6. Check: a clean build of the tag here gives the same checksums as GitHub's.
7. Review → **(yes)** → paste the lines into `oblio-archive/channels/oblio-stable`, `tools/in-container
   tools/test-archive`, commit, footprint check, push. The maintainer approves the signing run on GitHub.
8. Check, as a machine would: in a clean Debian container, apt trusts the key and offers the new version.

## oblio-installer (a new ISO)

1. `debian/changelog`: version = today's date in UTC (`2026.12.22`), the entry's time already passed.
   `tools/release --check vDATE`.
2. Lab: a test stick from the same recipe (`./wb build stick`: a serial console added), installs through the lab
   (`./wb install`, `lab/installer-tests/`). The release ISO has no serial
   console, so lab scripts can't drive it.
3. The final local build: `tools/deb-build && iso/build`. Compare its `.packages` with the last release's.
4. Review → **(yes)** → commit, footprint check, push.
5. Review → **(yes)** → tag `vDATE`, push. `release.yml` builds the package, the ISO and the source and publishes an
   immutable pre-release (about 15 minutes).
6. Check: GitHub's ISO = the local build of the tag (a fresh clone, no cache).
7. Review → **(yes)** → paste the release notes' lines into `oblio-archive/installers`, `test-archive`, commit, push.
   The maintainer approves the signing run.
8. The stranger's check: the README's commands, exactly as written, in a clean container, on the downloaded ISO.

## oblio-archive only (a channel change, a fix to its tools)

`tools/in-container tools/test-archive` → review → **(yes)** → commit, footprint check, push → the maintainer approves the run →
`check-archive`'s result in the run, and a look as a user.

## oblio-workbench (the lab, `wb`, the docs)

No releases: `main` is what people clone, so it must always work. A change to the scripts is tried from a fresh copy
with an empty data folder (setup, then the path it touches); a doc change is checked against the code. Review →
**(yes)** → commit, footprint check, push.

## When something goes wrong

- A pushed commit that's wrong: a new commit that fixes it. Never rewrite pushed history.
- A tag whose release run failed before publishing: delete the tag, fix, tag again (nothing was published). A published
  release is immutable: a fix is a new version.
- An archive run waiting for approval that shouldn't go out: reject it; revert the commit.
