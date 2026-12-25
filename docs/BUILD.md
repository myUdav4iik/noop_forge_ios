# Build

How to build, test and release the apps. For installing the iPhone app on your own phone, follow
[iPhone and iPad](IOS.md) instead.

- [What you need](#what-you-need)
- [Get the code](#get-the-code)
- [Mac](#mac)
- [iPhone, iPad and Watch](#iphone-ipad-and-watch)
- [Tests](#tests)
- [Tests on Linux](#tests-on-linux)
- [Releases](#releases)

## What you need

| Tool | Version | For |
|---|---|---|
| macOS | one that runs your Xcode | Building the apps |
| Xcode | 26 or newer | The apps; the iPhone app uses the iOS 26 SDK |
| XcodeGen | current, `brew install xcodegen` | Creating the Xcode project |
| Swift | 5.9 or newer, part of Xcode | Building and testing single packages |

Keep about 15 GB free before you build an app from scratch.

The GitHub workflows use Xcode 26.6. A newer Xcode accepts some code that 26.6 rejects, so a build that works on your
Mac can still fail there.

## Get the code

```bash
git clone https://github.com/myUdav4iik/noop_forge_ios.git
cd noop_forge_ios
git config core.hooksPath .githooks     # checks before each commit and push
Tools/bootstrap-nomic.sh                # once: llama.cpp and the coach's memory model
xcodegen generate
```

- `Tools/bootstrap-nomic.sh` puts its files into `Vendor/Nomic/`, which Git ignores. The iPhone app needs them, the
  Mac app does not. Run it **before** `xcodegen generate`. `--check` only verifies the files.
- `Strand.xcodeproj` is generated from `project.yml`. Never edit it by hand. Generate it again after you add, move or
  delete a file, or change `project.yml`.

All other libraries come through Swift Package Manager in fixed versions: GRDB.swift, ZIPFoundation, swift-crypto and
MarkdownUI.

## Mac

To check that everything compiles:

```bash
xcodebuild -project Strand.xcodeproj -scheme Strand \
  -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO build
```

To get an app you can start:

```bash
xcodebuild -project Strand.xcodeproj -scheme Strand -configuration Debug \
  -destination 'platform=macOS' -derivedDataPath build \
  CODE_SIGN_IDENTITY="-" build
open "build/Build/Products/Debug/NOOP Staging.app"
```

- The file is called **NOOP Staging.app**, the app calls itself **NOOP Forge**. It keeps its data apart from the
  original NOOP.
- It is signed "ad hoc", so you need no Apple account. macOS asks for Bluetooth on the first start.
- Keep the strap away from the official WHOOP app while you pair it, and wear it: off the wrist it reports no pulse.

The database is in `~/Library/Containers/<app identifier>/Data/Library/Application Support/OpenWhoop/whoop.sqlite`.
After you change an importer, `Tools/Backfill` can read your export files into it again. Copy the database first and
name both files, because the tool's own default path belongs to the original NOOP:

```bash
cd Tools/Backfill
NOOP_DB_PATH=<database> WHOOP_EXPORT_PATH=<export.zip> swift run backfill
```

## iPhone, iPad and Watch

Bluetooth does not work in the simulator, so anything with a strap needs a real iPhone.

```bash
xcodebuild -project Strand.xcodeproj -scheme NOOPiOS \
  -destination 'platform=iOS,id=<your iPhone>' \
  -allowProvisioningUpdates DEVELOPMENT_TEAM=<your team> build
```

The scheme builds the app, its widgets, the Watch app and the complications. `Config/BundleIdSecrets.xcconfig` sets your
own identifier ([how](IOS.md#install-with-xcode)). It is ignored by Git, like everything else that names your team.

For the simulator, name one device, for example `-destination 'platform=iOS Simulator,name=iPhone 17 Pro'`.

## Tests

```bash
# One package. This is the fastest check.
cd Packages/StrandAnalytics && swift test

# Python tests of the tools. Some need PyYAML.
cd Tools && python3 -m unittest discover -p 'test_*.py'

# Translations: every text in every language
python3 Tools/i18n_audit.py --ci origin/main

# Everything a push to main needs
Tools/local-tests.sh
```

`Tools/local-tests.sh` finds out what changed since `origin/main`. It tests those packages, all packages that use them,
and the Mac and iPhone apps. Commit first, because it records the result for exactly that state, and the push hook looks
for that record. It takes long and needs the simulator `iPhone 17 Pro`; `NOOP_IOS_SIMULATOR` chooses another one.

[Test matrix](fork/TEST_MATRIX.md) lists every test suite and where it runs.

**What no test covers:** the connection to a real strap. If you change it, try it on a strap and say which one.

## Tests on Linux

All packages except `StrandDesign` and `MuscleMap` also build and pass their tests on Linux. Those two need SwiftUI.

```bash
Tools/core-linux.sh                 # all of them
Tools/core-linux.sh WhoopStore      # only this one
```

You need Swift 6 or newer, a C compiler, `curl` and `unzip`. The script builds its own SQLite once, because the one in
most distributions lacks the snapshot function that GRDB uses. If `swift test` stops with "Could not parse output of
`/usr/sbin/ld -version_details`", add `--build-system native`.

## Releases

Nobody has made a release of this fork yet. The workflows come from NOOP Forge. All of them start by hand in the
**Actions** tab, which has to be switched on first.

| Workflow | Makes |
|---|---|
| Publish unsigned iOS release (`publish-ios-release.yml`) | The public release `v<VERSION>-dx`: two iPhone files, the Mac zip, checksums |
| Testing build (`fork-testing-build.yml`) | One rolling test release, `testing-latest` |
| Release build (`fork-release.yml`) | The older way: raises the version itself, no checksums |

To publish:

1. Set `MARKETING_VERSION` in `project.yml` and raise `CURRENT_PROJECT_VERSION`.
2. Write `docs/fork/releases/v<VERSION>.md`, then run `Tools/appchangelog-gen.py` on it. That fills "What's New" in the
   app.
3. Pass `Tools/local-tests.sh`, commit and push to `main`.
4. Start **Publish unsigned iOS release** on `main` with that version. In the repository settings, Actions must be
   allowed to write.

The files are not signed by Apple:

- `NOOP-ios-unsigned-v<VERSION>-dx.ipa` is for AltStore and SideStore. It has no Watch app.
- `NOOP-ios-full-unsigned-v<VERSION>-dx.ipa` includes the Watch app and needs a signer that can handle all four parts.
- `NOOP-macos-v<VERSION>-dx.zip` runs on Apple silicon and Intel.

The workflow then adds the version to `altstore-source.json`. **Before the first release,** change the addresses and
identifiers in that file: they still belong to NOOP Forge.

To check a download:

```bash
shasum -a 256 -c NOOP-ios-v<VERSION>-dx.sha256
gh attestation verify <file> --repo myUdav4iik/noop_forge_ios
```
