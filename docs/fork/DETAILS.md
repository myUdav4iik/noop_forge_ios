# Technical overview

A short tour for people who want to know how the project fits together before they read the code. For what the app does,
start with the [README](../../README.md).

## Three projects

| Project | What it contributed |
|---|---|
| [NOOP](https://github.com/ryanbr/noop) by ryanbr | The base: reading the strap, storage, the first scores, the Mac app |
| [NOOP Forge](https://github.com/DX23876/noop_forge) by DX23876 | The coach, the food log, native training, the journal, the Watch app and the new iPhone design |
| This fork | Apple only, its own Today page, stricter sleep score, speed ([list](../FORK_GUIDE.md#what-is-different-here)) |

NOOP keeps its Swift and its Android version identical, number for number. NOOP Forge gave that up on 2026-07-23 to move
faster, and this fork follows. What still holds: everything is on the device, with no server and no account.

## The layers

| Layer | Where | Job |
|---|---|---|
| Protocols | `WhoopProtocol`, `OuraProtocol`, `PolarProtocol` | Raw bytes into values. No Bluetooth code |
| Storage | `WhoopStore` | SQLite tables and queries |
| Math | `StrandAnalytics` | Heart rate variability, sleep, scores, load, energy |
| Core | `StrandCore` | The daily calculation, backup, journal, food |
| Training | `StrandTraining`, `MuscleMap` | Exercises, plans, sessions |
| Import | `StrandImport` | Files from other apps |
| Look | `StrandDesign` | Colours, fonts, charts |
| Apps | `Strand/`, `StrandiOS/`, `StrandiOSWidgets/`, `NOOPWatch*` | Bluetooth, screens, widgets, Watch |
| Coach | `Strand/AI/` | Chat, providers, tools, memory |

The rule behind it: the closer something is to bytes or to math, the deeper it sits in `Packages/`, and the better it can be
tested without an app or a strap. More in [Architecture](../ARCHITECTURE.md).

## The coach in one minute

The coach does not get all your data with every question. It has 51 tools and asks for what it needs. Each tool belongs to
one of ten purposes, and a tool whose purpose is switched off is not offered to the model at all.

`get_readiness`, `get_charge_drivers` and `get_training_load` use the same calculations as the screens, so the coach cannot
say something different from the page you are looking at. Tools that change something only write a draft that you accept.
The exceptions are small entries you ask for, such as a coffee or a weight, and what it remembers about you.

With Anthropic, the long fixed part of each request is cached, which lowers the cost. The settings show after every
question how many tokens it used and whether the cache worked.

Everything else is in [Coach](COACH.md).

## Calculating old days again

When a formula changes, stored results can be out of date. A version number, the *analysis recipe*, says which formulas the
stored results came from. If the app's number is higher, it calculates every day with raw strap data again, once, in the
background. It never changes raw data or anything you entered or imported.
[The rules](AGENT_RULES.md#analysis-changes-and-upstream-updates)

## Where to read on

- [Architecture](../ARCHITECTURE.md), [Data model](../DATA_MODEL.md), [Analytics](../ANALYTICS.md),
  [Protocol](../PROTOCOL.md)
- [Coach](COACH.md), [Apple Health](health-sync.md), [Strength workouts](LIVE_STRENGTH_WORKOUTS.md),
  [Muscle analytics](MUSCLE_ANALYTICS.md)
- [Decisions](decisions.md) and [release notes](releases/)
- [All documents](../README.md)

## Credits

The project stands on the work of others: [ATTRIBUTION.md](../../ATTRIBUTION.md).
