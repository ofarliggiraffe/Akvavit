# Akvavit

**This is [Madeira](https://github.com/willfaust/Madeira), by Will Faust and its
contributors.** Madeira runs Windows PC games on a non-jailbroken iPhone, with
FEX-Emu, Wine and DXMT. All of that work is theirs. Akvavit is a fork that
packages Madeira for building and installing on your own iPhone, with its own
app and a few fixes on top. The first target is Railroad Tycoon 3 on an iPhone Duo.

Madeira's own README, which explains how it works, is in [MADEIRA.md](MADEIRA.md).

> [!NOTE]
> This is a personal project in an early state, built on a research project.
> Expect rough edges. The changes are tested on one device.

## What Akvavit changes

- Builds and signs the app with your own developer account and bundle ID.
- Works around build problems on a current Mac (Python version for Mesa,
  Homebrew's Rust).
- **JIT without other apps:** a loopback VPN built into the app
  (`akvavit/Tunnel`) replaces LocalDevVPN and the JIT shortcut. Pair the
  iPhone once in setup (Madeira's own in-app pairing, iOS 27), allow the VPN
  once, and Enable JIT works by itself. The VPN only carries traffic to the
  iPhone itself. It stays on by default (Settings › JIT), so JIT also works
  offline. The one rule: JIT can't start while the iPhone uses cellular data,
  so use Wi-Fi, or turn on airplane mode for a moment.
- **StikJIT built from source** (`akvavit/scripts/build-stikjit.sh`):
  StikJIT 1.9.0 and the idevice library inside it (v0.1.68), pinned as
  submodules in `akvavit/vendor`, replace the prebuilt framework Madeira
  ships. The build checks that the result has the same public interface as
  the prebuilt one, and lists the licences of every Rust crate inside it in
  the app's `legal` folder.
- **No log uploads.** Madeira's app sends game logs to its developers unless
  you turn that off. Akvavit doesn't include that code: logs stay on the
  iPhone.
- **Every colour mode at 32, 16 and 8 bits** for old DirectDraw games, as on
  Windows. Railroad Tycoon II needs them to start.
- **Shared memory at a fixed address in 32-bit programs**, which Wine's
  DirectPlay asks for. Anno 1602 needs it to start.
- **Steam's one-time installs:** Visual C++ installers that come as batch
  files run, runtimes the app already supplies are skipped, 32-bit games get
  Microsoft's MFC, and the folders a game's install script copies are copied.
- **Steam sign-in** survives approving it in the Steam app.

Several earlier fixes are gone, because Madeira 0.3 has its own: 32-bit
OpenGL, 32-bit program images on iOS's 16 KB pages, the C runtimes' delay
imports, directory listings with several Windows programs running, and Steam's
shared redistributables.

Akvavit's own code lives in `akvavit/`. Changes to Madeira's files are kept
small, so updates from Madeira merge easily.

Planned:

- **Older Direct3D and DirectDraw:** open-source wrappers such as d3d8to9 and
  cnc-ddraw, built from source, bundled and applied per game automatically.

## The app (work in progress)

`akvavit/Akvavit` is Akvavit's own app on Madeira 0.3.2's engine: FEX-Emu, Wine
and DXMT as Madeira ported them to iOS, with Madeira Dock and Madeira's Steam
library. It has a game library, downloads from Steam and GOG, on-screen controls
you can design yourself, and settings per game. The picture follows folding
and unfolding the iPhone Duo.

Akvavit's own code is written for it; Madeira's code is used where it is,
never copied. [`akvavit/Akvavit/PROVENANCE.md`](akvavit/Akvavit/PROVENANCE.md)
lists exactly what is Akvavit's and what is Madeira's. Madeira's own app is
still in `app/`, as Madeira ships it, but Akvavit doesn't build it.

## Requirements

- macOS with Xcode 27.1 or later (iOS 27.1 SDK), Homebrew, Git, Python 3.10 or
  later from Homebrew, and Rust (`brew install rustup && rustup default stable`).
  The build installs XcodeGen with Homebrew if it's missing.
- A **paid** Apple developer account. The app needs the Increased Memory Limit
  and Extended Virtual Addressing capabilities, and the built-in VPN needs
  Network Extensions.
- About 40 GB of free disk space for the checkout and the build.
- An iPhone on iOS 26 or later; see [MADEIRA.md](MADEIRA.md) for JIT
  requirements.

## Building

```sh
git clone --recurse-submodules https://github.com/ofarliggiraffe/Akvavit.git
cd Akvavit
cp local.config.example local.config   # then fill in your team ID and bundle ID
akvavit/scripts/setup.sh               # hooks, submodules, signing settings
akvavit/scripts/build-native.sh        # about an hour the first time
```

Then open `akvavit/Akvavit/Akvavit.xcodeproj` in Xcode (`setup.sh` generates it
from `project.yml` with XcodeGen), choose the **Akvavit** scheme and your
device, and build in the Debug configuration (Madeira's docs say Release builds
have crashed games). The bundle ID is `APP_BUNDLE_ID` in `local.config`, or
`BUNDLE_ID` with `.app` appended. A build signed with a paid account is valid
for a year.

## Updating from Madeira

```sh
git fetch upstream
git merge upstream/main
```

FEX, DXMT and Madeira Dock come from the forks Madeira's `.gitmodules` names,
at the commits Madeira pins. `wine` points to
[Akvavit's Wine](https://github.com/ofarliggiraffe/wine/tree/akvavit), whose
files are now the same as Madeira's: if Madeira moved its pointer, merge that
commit into the `akvavit` branch in `wine/` and commit the new pointer here.
Then rebuild.

## Keeping personal information out

`local.config` holds your team ID, bundle ID, device UDID and any words that
must never be published. It is git-ignored, and so is
`app/Signing.local.xcconfig`, which `setup.sh` writes from it.
`akvavit/scripts/setup.sh` installs git hooks (`akvavit/githooks`) that run
`akvavit/scripts/check-personal.sh` on every commit, commit message, merge and
push (tags included), with fallback copies in `.git/hooks` in case
`core.hooksPath` is ever unset. The pre-push hook also runs Madeira's own.

The check covers what Akvavit adds on top of Madeira: commits that aren't in
Madeira's history, files that only Akvavit has (whole, binary ones too), and
in Madeira's files only what Madeira's version doesn't already contain. It
refuses:

- the values in `local.config`, which it requires
- device UDIDs, home directory paths (macOS, Linux, Wine), email addresses
  other than noreply ones, Xcode team IDs, device and host names that start
  with someone's name, private keys and access tokens
- files that never belong in the repository: signing material, crash logs,
  Xcode user data, build output, Wine prefixes, Steam login data
- changed copies of Madeira's binary files, which a local build rewrites
- commits and tags whose author, committer or tagger is not a GitHub noreply
  address

A GitHub Actions workflow runs `check-personal.sh --everything` on every push,
with the generic checks. It finds a leak after it has been pushed. The hooks
are what prevent it, so commit and push from a terminal, where they run.

For Claude Code, `.claude/hooks/guard-git.sh` refuses commands that would skip
the hooks (`--no-verify`, `git commit -n`, changing `core.hooksPath`), and
checks the text of `gh` PRs, issues and releases.

## AI-assisted work

Akvavit's changes were written with AI assistance (Claude Code). Like
Madeira's forks, they must not be sent to FEX-Emu, which doesn't accept
AI-generated code. Check each upstream project's contribution policy before
proposing anything to it.

## License

GPL-3.0-or-later, the same as Madeira, including Madeira's
[Converter Exception](LICENSE-EXCEPTION.md). See [LICENSE](LICENSE) and
[CONTRIBUTING.md](CONTRIBUTING.md). The engine glue includes parts by BCD under
GPL version 3 only ([LICENSE-BCD.md](LICENSE-BCD.md)), so a built app as a whole
is under version 3. Commits are signed off under the
[Developer Certificate of Origin](https://developercertificate.org/).

## Credits

All credit for running Windows games on iOS goes to Madeira and its
contributors (see [MADEIRA.md](MADEIRA.md)), and to the projects it builds on:
FEX-Emu, Wine, DXMT, StikJIT, StikDebug and idevice.

Includes work from BCD by thebcd69 (https://github.com/thebcd69/bcd-games).

Akvavit is not affiliated with Madeira.
