# Contributor guide

The full rules for changing this code. The short version is [CONTRIBUTING.md](../CONTRIBUTING.md) in the main folder.

- [Ground rules](#ground-rules)
- [Where code belongs](#where-code-belongs)
- [Build and test](#build-and-test)
- [Screens and design](#screens-and-design)
- [Code style](#code-style)
- [The strap: safety rules](#the-strap-safety-rules)
- [Recipes](#recipes)
- [Tests](#tests)
- [Commits and pull requests](#commits-and-pull-requests)

## Ground rules

1. **Offline first.** No server, no account, no tracking. A new connection needs a decision first; see
   [Scope](SCOPE.md) and [Privacy](PRIVACY_SECURITY.md).
2. **Never destructive on the strap.** See [the safety rules](#the-strap-safety-rules).
3. **Open math.** Every score names its method and is called an estimate. No medical claims.
4. **Nothing of WHOOP's.** No firmware, decompiled code, logos or pictures. The name only says which hardware is meant.
5. **Give credit.** Keep the existing credits in the code and in [ATTRIBUTION.md](../ATTRIBUTION.md).

## Where code belongs

The closer something is to raw bytes or to math, the deeper it goes into `Packages/`, where it can be tested without an
app or a strap.

| Your change | Goes to |
|---|---|
| Reading WHOOP bytes, checksums | `Packages/WhoopProtocol` |
| Oura or Polar bytes | `Packages/OuraProtocol`, `Packages/PolarProtocol` |
| Database tables and queries | `Packages/WhoopStore` |
| Formulas for scores, sleep, heart rate, energy | `Packages/StrandAnalytics` |
| The daily calculation, backup, journal, food logic, project data | `Packages/StrandCore` |
| Exercises, plans, sets, timers | `Packages/StrandTraining` |
| Reading files from other apps | `Packages/StrandImport` |
| Colours, fonts, cards, charts | `Packages/StrandDesign` |
| Messages between iPhone and Watch | `Packages/StrandWatchLink` |
| Understanding a spoken set | `Packages/StrandUtterance` |
| Push to your own server | `Packages/StrandPush` |
| Bluetooth | `Strand/BLE`, `Strand/Collect` |
| Screens for both Mac and iPhone | `Strand/Screens` |
| Screens and system features only on the iPhone | `StrandiOS/` |
| Watch | `NOOPWatch/`, `NOOPWatchComplications/` |

[Architecture](ARCHITECTURE.md) explains how these parts work together.

- Never import `CoreBluetooth`, `UIKit` or `AppKit` in the pure packages. Where a package needs one, guard it with
  `#if canImport(…)`.
- A file in `Strand/` is usually part of the Mac **and** the iPhone app. Build both.
- `Strand.xcodeproj` is generated. Change `project.yml` and run `xcodegen generate`.
- Ask before you add a library.

## Build and test

[Build](BUILD.md) has the commands. The short loop is `swift test` in the package you changed.

| Check | When |
|---|---|
| `swift test` in the changed package | After every step |
| Build of `Strand` and `NOOPiOS` | After changes to app code |
| `python3 Tools/i18n_audit.py --ci origin/main` | After changes to visible text |
| `cd Tools && python3 -m unittest discover -p 'test_*.py'` | After changes to tools, texts or docs |
| `Tools/local-tests.sh` | Once at the end, before a push to `main` |

A green package test does not show that the apps compile, and a green build says nothing about the strap.

## Screens and design

Use only what `StrandDesign` offers. No colours, font sizes or distances written into a screen.

- **Colours** come from `StrandPalette`, **fonts** from `StrandFont`, **distances** from `NoopMetrics`, **movement**
  from `StrandMotion`.
- Use the existing cards, tiles, rings and charts. If something is missing, add it to `StrandDesign` with a
  `#Preview`.
- Show each value once per screen. If there is no data, show no empty tile.
- Respect Reduce Motion, larger text sizes and VoiceOver.
- Optional features start switched off.

**Text.** Every visible text exists in all ten languages, in the same commit. The
[copy guide](fork/COPY_GUIDE.md) covers tone, and [Localization](FORK_GUIDE.md#localization) covers the files and
checks.

## Code style

- Swift, four spaces, no spaces at line ends. Follow the file you are in.
- Comments say **why**, and where a fact about a device or a formula comes from.
- Keep calculations free of side effects, so that they can be tested.
- Values for the screen belong on the main actor, long work does not.
- Resolve one fact in one place. Two screens must never show different answers to the same question.

## The strap: safety rules

The strap is real hardware on somebody's arm. A change that breaks one of these rules is not merged.

### 1. Never add a destructive command

`Strand/BLE/Commands.swift` lists everything the app can send, and it is kept short on purpose. Firmware updates,
erasing, forced trimming, ship mode, power cycling and resetting the battery gauge are not in it and must not be added.

Restarting the strap is the one special case: it loses no data, the person has to confirm it, and the app never does it
by itself.

For any other new command, open an issue first. Explain why it can be undone, what the bytes mean and how you checked
it on a strap.

### 2. Trust only complete messages

A message is used only if its **whole** check passes: header, length and payload
([details](PROTOCOL_IMPLEMENTATION.md#frame-integrity-verdict)).

```swift
let parsed = parseFrame(frame, family: family)
guard parsed.ok else { return }
```

Do not write a second, weaker check next to it. Never skip the check to make a recording work.

One exception goes the other way: code that decides whether a raw message must be **kept** before the strap forgets it
keeps the ones that failed.

### 3. Leave the connection steady

The connection code in `Strand/BLE/BLEManager.swift` was hardened against real faults, which its comments describe.

- Do not change the order of the first commands. The clock is set before anything that depends on it.
- Do not switch on the fast sync mode. The app only switches it off.
- `didBond` has many readers. Check all of them before you let a strap stay unpaired on purpose.
- Tell the strap to forget data only after that data is safely stored.
- Test every change on a real strap, and write down which one.

## Recipes

### A new value

1. Calculate or import it in a package and store it with `upsertMetricSeries` under one key.
2. Add it to `Strand/Data/MetricCatalog.swift` with exactly the same key. The Explore and Compare pages then show it.
3. Add a test. If a value never appears, compare the keys first.
4. If existing results change their meaning, read
   [Analysis changes](fork/AGENT_RULES.md#analysis-changes-and-upstream-updates).

### A new screen

- **Mac:** add a case to `NavItem` in `Strand/App/RootView.swift`, with its icon and its view.
- **iPhone:** add it to a tab in `StrandiOS/App/RootTabView.swift` or to `MoreCatalog.swift`.
- Read data through `Repository`. A screen never talks to Bluetooth or the database itself.

### A new command for the strap

After the safety rules above: add it to `WhoopCommand` with a comment about its bytes, its effect and how you tested it.
Send it with `BLEManager.send`, never by hand.

### A new table or column

Tables are defined as numbered migrations in `Packages/WhoopStore/Sources/WhoopStore/Database.swift`.

1. Never change an existing migration. It has already run on people's devices.
2. Add a new one at the end, with the next number and a short name, such as `v134-short-name`.
3. Only add. Do not delete or rewrite rows across a whole table.
4. Add a migration test and update `schema_oracle.json`.
5. Describe the table in [Data model](DATA_MODEL.md).

## Tests

- Tests live next to their package, in `Packages/<Name>/Tests`. Tests of the apps are in `StrandTests` (Mac) and
  `StrandiOSTests` (iPhone).
- Use recorded messages and small sample files, kept in the `Resources` folder of the tests. Never commit your own
  health data.
- `decoder_oracle.json` and `frame_integrity_oracle.json` hold the expected results for known messages. Extend them
  instead of starting something new.
- [Test matrix](fork/TEST_MATRIX.md) is generated and lists every suite.
- Changes to a score follow the [validation protocol](VALIDATION_PROTOCOL.md). One night that matches WHOOP proves
  nothing.

## Commits and pull requests

- One topic per pull request, in English.
- Say what you tested, and what you did not.
- Refer to issues with `Refs #12`. The owner closes them.
- Do not commit generated files, keys or signing files.
- Your change is published under the [PolyForm Noncommercial License](../LICENSE).
- The version is `MAJOR.MINOR.PATCH` in `project.yml`. The parts are counters: `2.0.10` comes after `2.0.9`.
