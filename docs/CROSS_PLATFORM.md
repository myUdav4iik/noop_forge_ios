# Platforms: iPhone, iPad, Mac and Apple Watch

All apps use the same Swift packages, so the same data gives the same numbers on every device. This page says
what is shared, what is not, and where platform code belongs.

## The apps

| Target in `project.yml` | What it is | Code | Needs |
|---|---|---|---|
| `NOOPiOS` | iPhone and iPad app | `StrandiOS/`, most of `Strand/`, `Packages/` | iOS 17 |
| `NOOPiOSWidgets` | Home and Lock Screen widgets, controls, Live Activities | `StrandiOSWidgets/`, `StrandiOSShared/` | iOS 17 |
| `Strand` | Mac app | `Strand/`, `Packages/` | macOS 13 |
| `NOOPWatch` | Watch app | `NOOPWatch/`, `Packages/` | watchOS 10 |
| `NOOPWatchComplications` | Watch face complications | `NOOPWatchComplications/` | watchOS 10 |

The iPhone has five tabs: Today, Training, Nutrition, Sleep and Health. The iPad uses the same layout. The Mac
has a sidebar and the older "classic" screens.

`project.yml` decides which file belongs to which app. `Strand.xcodeproj` is generated from it with
`xcodegen generate` and is never edited by hand.

## The packages

| Package | Job | Platforms |
|---|---|---|
| `WhoopProtocol` | Read and build WHOOP Bluetooth messages | iOS 16, macOS 13 |
| `OuraProtocol`, `PolarProtocol` | The same for Oura rings and Polar sensors | iOS 16, macOS 13 |
| `WhoopStore` | Database, migrations and caches | iOS 16, macOS 13 |
| `StrandAnalytics` | HRV, scores, sleep, load and workout maths | iOS 16, macOS 13, watchOS 10 |
| `StrandImport` | Read exports of other apps and services | iOS 16, macOS 13 |
| `StrandTraining` | Exercises, routines, plans and the workout engine | iOS 16, macOS 13, watchOS 9 |
| `StrandCore` | Daily analysis, rebuilds, backups, food, energy, journal, sync | iOS 16, macOS 13 |
| `StrandPush` | Sending data to a server you own | iOS 16, macOS 13 |
| `StrandUtterance` | Understand what someone wrote or said when logging | iOS 16, macOS 13, watchOS 10 |
| `StrandWatchLink` | Messages between iPhone and Watch | iOS 16, macOS 13, watchOS 10 |
| `StrandDesign` | Colours, type, components and charts | iOS 16, macOS 13, watchOS 10 |
| `MuscleMap` | Body drawings (third party, MIT) | iOS 17, macOS 13, watchOS 10 |
| `SemanticMemory` | The coach's on-device search | iOS 17, macOS 13 |
| `NoopLocalAccess` | Read-only command line access on the Mac | macOS 13 |

A package can support an older system than the app does. The app's own minimum counts.

## Where code belongs

- **Calculations, storage, protocols and imports** go into a package, with a test.
- **Screens for iPhone and Mac** go into `Strand/`. Small differences use `#if os(macOS)` or `#if os(iOS)`,
  or go through `Strand/System/Platform.swift`.
- **iPhone only** goes into `StrandiOS/`: the Forge screens, Apple Health, background tasks, quick actions.
- **Mac only** stays in `Strand/` and is limited to the Mac target in `project.yml`: the sidebar and the menu
  bar item.
- **Watch only** goes into `NOOPWatch/`. The Watch never opens the phone's database. The phone sends it a small
  summary, and the Watch sends its sessions and entries back.

## Adding a feature

1. Put the logic into a package and test it there.
2. Use the same code on iPhone and Mac where that makes sense.
3. Add it to the Watch only if the summary from the phone holds what it needs.
4. Build both `Strand` and `NOOPiOS`, because a shared file has to compile for both.
5. Run `Tools/local-tests.sh` before you push.

More: [architecture](ARCHITECTURE.md), [build](BUILD.md), [contributing](CONTRIBUTING.md).
