# Archive

> **What it is:** where Oblio's packages live, how they get there, and how machines trust them: the signed apt archive and its key.  
> **Lives in:** `oblio-archive`: `channels/`, `installers`, `tools/`, `keys/`, `.github/workflows/publish.yml`  
> **Connects to:** [Core](CORE.md) (its packages) · [Installer](INSTALLER.md) (its ISOs) · [Updates](UPDATES.md)

## 1. How it works

- **Packages are built once, never rebuilt.** `oblio-core`'s release run builds the `.deb`s and attaches them to an
  immutable GitHub release. The archive only collects them.
- **A channel is a text file in git**: `channels/oblio-stable`, one line per package:
  `SOURCE VERSION FILE SHA256`. Adding a release = pasting the lines from the release notes, a reviewed commit. Moving
  a package from one channel to another (promotion) = copying lines. The history lives in git forever.
- **Every push to `main` rebuilds the whole archive** from those files: download each listed `.deb`, check its
  sha256 and its own name and version, `apt-ftparchive` the indexes, sign, check, publish to GitHub Pages. Nothing
  stateful to back up: the archive is rebuilt from git in minutes.
- **The installer's files are vouched for the same way**: the file `installers` lists every published ISO file with its
  sha256; the archive downloads each one, checks it as it streams, and publishes a signed `installer/SHA256SUMS`
  (signature in `SHA256SUMS.sign`).
- **Signing waits for the maintainer**: the run's signing job is in the environment `archive` (only `main`, reviewer
  tudorblank, secret `OBLIO_SIGNING_KEY`).

| Tool (`tools/`) | Does |
|---|---|
| `build-archive` | fetches and checks every listed file; one version per package per channel; `apt-ftparchive` |
| `sign-archive` | refuses a key holding the primary secret, belonging to another primary, or expiring within 6 months; writes `InRelease`, `Release.gpg`, the installer list's signature; verifies with sqv |
| `check-archive` | a private apt (`Error-Mode=any`) trusting only the keyring must accept every channel and download every package intact; the installer list must verify and name exactly the listed files |
| `test-archive` | all of that with a throwaway key, then a changed Release, a changed package list, a stranger's signature and an ISO one byte off must each be refused (runs on pull requests) |
| `in-container` | runs any of them in the pinned Debian container (`tools/in-container tools/test-archive`) |

Layout: Debian's normal one, `pool/` + `dists/<channel>/main/binary-{amd64,all}/`, `Origin: Oblio`, `Label: Oblio`.

## 2. Channels

| Channel | For | State |
|---|---|---|
| `oblio-stable` | what's released; machines follow it (`oblio-apt-source`, from 0.4.2) | oblio-core 0.4.1 |
| `oblio-dev` | its old name, a link to it: machines older than 0.4.2 read it, and move with a normal update | the same |
| `oblio-testing` | nothing | empty |

**`oblio-next`** is a separate archive (repository `oblio-next`): the newest commit of the compositor and the shell, built and
signed without approval. Three things keep it away from stable:
- its own key, which machines accept for that archive only; stable's key isn't there;
- `NotAutomatic`, and a rule that `oblio-next on` puts in `/etc/apt/preferences.d` (priority 1): neither `oblio-update` nor
  plain apt installs or updates anything from it;
- versions like `0.1.0~git20261224103012.02a0232`, older than the real `0.1.0`, so stable always replaces them.

Its key has no paper part and no passphrase. If it leaks: a new one, shipped through stable.

## 3. The key

| Part | What | Where |
|---|---|---|
| Primary | Ed25519, certify only, OpenPGP v4, expires 2036-12-15. Fingerprint `0C2D 4988 F252 36E4 9F1E  1ECD 6E4D 1AEB 58A4 B43C` | **on paper only** (paperkey + revocation certificate, printed twice, two places), behind the maintainer's passphrase. Never on a daily machine, never on GitHub |
| Signing subkey | Ed25519, sign only, expires **2028-12-17** | only the GitHub secret `OBLIO_SIGNING_KEY`. The paper copy can make a new one |
| Public key | `keys/oblio-archive-keyring.pgp` / `.asc`, on the site, in `oblio-keyring` | `/usr/share/keyrings/oblio-archive-keyring.pgp` on machines, used only for Oblio's source (`Signed-By`) |

Made with `keys/make-key` in a container with no network, secrets in memory only. Why Ed25519: apt 3 in Debian 13
checks every signature with Sequoia (`sqv`), whose policy drops RSA-2048 in 2030 and SHA-1 already; Debian's own trixie
key is Ed25519. Keyrings are shipped as exported `.pgp` files (sqv doesn't read GnuPG's keybox format).

**The one trap: expiry.** A machine whose key copy has expired refuses Oblio's updates, the one carrying the new key
included. So: extend the subkey a year ahead, ship the new `oblio-keyring` months before the date. `sign-archive`
refuses to sign within 6 months of it. Not yet tested on an installed machine (TEST).

## 4. Hosting

GitHub Pages, from an Actions artifact (no binaries in git). Limits: 1 GB site, about 100 GB a month: far away, the
archive holds only small packages and checksum lists, never an ISO. Later, with a domain: `archive.<domain>` pointing at
Pages, or a CDN if bandwidth ever matters; `oblio-apt-source` would carry the new address in an update. Why
`apt-ftparchive` and not reprepro (Debian rolled its 5.4 back after a database bug) or aptly (a database that must live
between CI runs, promotion history inside it instead of git).

## 5. Open

- **`Valid-Until`**: without it someone in the middle could keep serving an old, validly signed archive. Needs a
  scheduled re-signing.
- A domain (none for now): GitHub redirects a Pages site to its custom domain and apt follows redirects; to verify then.
- Bootstrapping a plain Debian by hand (what the installer does for users): `ca-certificates`, then `oblio-keyring`
  and `oblio-apt-source` from the release, then `apt install oblio-core`.
