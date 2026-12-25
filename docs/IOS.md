# iPhone and iPad

How to install, update and build the app for iPhone and iPad (iOS 17 or later).

There is no App Store version, no TestFlight and, so far, no ready-made download of this fork. You build it on a
Mac and put it on your own phone with your own Apple ID. That is free.

> If you want a download instead, use the project this fork is based on:
> [NOOP Forge's install guide](https://dx23876.github.io/forge/install/). That is DX23876's app, without the
> changes made here.

## Install with Xcode

You need a Mac with Xcode 26 or newer, [XcodeGen](https://github.com/yonaskolb/XcodeGen), a cable and your
iPhone. The simulator shows the screens but cannot reach a strap.

1. **Get the code and generate the project.**

   ```bash
   git clone https://github.com/myUdav4iik/noop_forge.git
   cd noop_forge
   brew install xcodegen
   Tools/bootstrap-nomic.sh
   ```

   The last line downloads the model for the coach's on-device memory and checks it. Do this before the next
   steps, because the project lists those files when it is generated.

2. **Choose your own app identifier.** Two people cannot use the same one. Create the file
   `Config/BundleIdSecrets.xcconfig` with one line. Git ignores this file, so it stays on your Mac.

   ```xcconfig
   BUNDLE_ID_PREFIX = com.example.yourname
   ```

3. **Generate and open the project.**

   ```bash
   xcodegen generate
   open Strand.xcodeproj
   ```

4. **Pick a team.** In Xcode, choose your Apple ID as the team for `NOOPiOS`, `NOOPiOSWidgets`, `NOOPWatch` and
   `NOOPWatchComplications`.
5. **Run.** Choose the scheme `NOOPiOS`, your iPhone, and press Run.
6. **Allow it on the phone,** if iOS asks: Settings → General → VPN & Device Management → your Apple ID → Trust.
   Developer Mode must be on (Settings → Privacy & Security → Developer Mode).

### With a free Apple ID

- The app stops opening after **seven days**. Press Run in Xcode again; your data stays.
- The app, its widgets, the Watch app and the complications each use one of the few App IDs that a free account
  may create per week.

## Update

Make a backup first: Settings → Data & Backup → Backup & Sync → **Back up now**. Then:

```bash
git pull
xcodegen generate
```

and press Run. The new version replaces the old one and keeps your data, as long as the app identifier and the
team stay the same. After some updates the app recalculates your history once in the background. The release
notes say when.

**Never delete the app to update it.** Deleting it deletes its database.

## Build on the command line

```bash
xcrun xctrace list devices          # find your iPhone's identifier
xcodebuild -project Strand.xcodeproj -scheme NOOPiOS \
  -destination 'platform=iOS,id=<identifier>' \
  -allowProvisioningUpdates DEVELOPMENT_TEAM=<your team> build
```

Name a device instead of `generic/platform=iOS`: it builds less and needs less disk space. Keep about 15 GB free
for a build from scratch.

## What the project contains

| Target | What it is |
|---|---|
| `NOOPiOS` | The app |
| `NOOPiOSWidgets` | Widgets, Control Center controls and Live Activities |
| `NOOPWatch` | The Watch app |
| `NOOPWatchComplications` | The Watch complications |

The iPhone screens are in `StrandiOS/`, code shared with the Mac is in `Strand/`, and calculations and storage are
in `Packages/`. `project.yml` decides what goes where. More in [Platforms](CROSS_PLATFORM.md).

## Apple Health

Apple Health is optional. The app asks only for the types a feature needs, and each kind of data it writes has
its own switch. It marks what it wrote, so it never reads its own values back as new ones. What is read and
written: [Apple Health](fork/health-sync.md). When the app goes online: [Privacy](PRIVACY_SECURITY.md).

## Publishing a download

A GitHub workflow can build unsigned files for AltStore, SideStore and other signers. Nobody has run it in this
fork yet. [Build](BUILD.md#releases) describes it.
