# Documentation

All documents of this fork, sorted by what you want to do. For what the app is and how it differs from the
projects it is based on, start with the [README](../README.md).

## Use the app

| Document | What it answers |
|---|---|
| [Install on iPhone and iPad](IOS.md) | How to build, sign and update the app |
| [What this fork changed](CHANGES.md) | Every difference to NOOP Forge, with pictures |
| [Features](FEATURES.md) | What every page does, on iPhone, Mac and Watch |
| [FAQ](FAQ.md) | Scores, steps, backups, firmware, bug reports |
| [Privacy and security](PRIVACY_SECURITY.md) | What is stored, and every case in which the app goes online |
| [AI coach](fork/COACH.md) | Setup, providers, what it may read, its tools and memory |
| [Android](ANDROID.md) | Why there is no Android app here, and where to find one |
| [Homebrew](HOMEBREW.md) | Why there is no `brew install` |

## Understand the numbers

| Document | What it answers |
|---|---|
| [Analytics](ANALYTICS.md) | How each score is calculated, with sources |
| [Fitness Age](FITNESS_AGE.md) and [AgeLess](AGELESS.md) | The two age estimates and their limits |
| [Training load](fork/TRAINING_LOAD_PLAN.md) | Strength, cardio and session load |
| [Muscle analytics](fork/MUSCLE_ANALYTICS.md) | [Balance](fork/MUSCLE_BALANCE.md), [fatigue](fork/MUSCLE_FATIGUE.md) and [strength](fork/MUSCLE_STRENGTH.md) |
| [Sleep heart-rate contrast](sleep-heart-rate-contrast.md) | One signal behind the sleep stages |
| [Validation protocol](VALIDATION_PROTOCOL.md) | How a new formula is checked before it is trusted |

## Change the code

| Document | What it answers |
|---|---|
| [Build](BUILD.md) | Tools, builds, tests and releases |
| [Contributing](CONTRIBUTING.md) | Rules for Bluetooth, design, migrations and pull requests |
| [Fork guide](FORK_GUIDE.md) | What is different here, taking changes from the other projects, CI, translations |
| [Architecture](ARCHITECTURE.md) | How the packages and apps fit together |
| [Platforms](CROSS_PLATFORM.md) | What is shared between iPhone, Mac and Watch |
| [Package library](LIBRARY.md) | What each Swift package offers |
| [Data model](DATA_MODEL.md) | Database tables and migrations |
| [Scope](SCOPE.md) | What belongs in the app and what does not |
| [Copy guide](fork/COPY_GUIDE.md) | How texts in the app are written |
| [Agent rules](fork/AGENT_RULES.md) | Rules for AI agents working in this repository |
| [Test matrix](fork/TEST_MATRIX.md) | Which test runs where (generated, do not edit) |
| [Safeguards](SAFEGUARDS.md) | How automation on GitHub stays bounded |

## Data in and out

| Document | What it answers |
|---|---|
| [Apple Health](fork/health-sync.md) | What is read and written |
| [Native training](fork/opengym-integration.md) and [live strength workouts](fork/LIVE_STRENGTH_WORKOUTS.md) | Routines, logger and history |
| [Training program import](LIFT_LOG_PROGRAM_IMPORT.md) | The spreadsheet format |
| [Exercise content](fork/EXERCISE_CONTENT_AND_MEDIA.md) and its [notices](fork/THIRD_PARTY_NOTICES.md) | Where names, texts and pictures come from |
| [intervals.icu](fork/intervals-icu/PLAN.md) | What is exchanged and when |
| [Food block format](FOOD_BLOCK_FORMAT.md) | Text the food log can read |
| [Push protocol](PUSH_PROTOCOL.md) and [agent bridge](AGENT_BRIDGE.md) | Sending data to your own server |
| [Raw data capture](RAW_DATA_CAPTURE.md) | Recording sensor data for research |

## Straps and other devices

- **WHOOP:** [overview](PROTOCOL.md), then [concepts](PROTOCOL_CONCEPTS.md),
  [transport](PROTOCOL_TRANSPORT.md), [commands](PROTOCOL_COMMANDS.md),
  [configuration](PROTOCOL_CONFIGURATION.md), [sensors](PROTOCOL_SENSORS.md), [alarms](PROTOCOL_ALARMS.md),
  [ECG](PROTOCOL_ECG.md), [firmware updates](PROTOCOL_UPDATES.md),
  [implementation](PROTOCOL_IMPLEMENTATION.md), [WHOOP 4.0](PROTOCOL_WHOOP4.md) and
  [WHOOP 5.0/MG](PROTOCOL_WHOOP5.md)
- **Research notes:** [reverse engineering](BLE_REVERSE_ENGINEERING.md),
  [5.0/MG deep data](WHOOP5_DEEP_DATA.md), [5.0/MG optical experiment](WHOOP5_OPTICAL_EXPERIMENT.md)
- **Oura:** [Bluetooth protocol](OURA_PROTOCOL.md)
- **More devices:** [driver architecture](DEVICE_DRIVER_ARCHITECTURE.md),
  [support roadmap](DEVICE_SUPPORT_ROADMAP.md)

## Records

These describe a moment in the past. They are kept as they were written and are not updated:

- [`fork/decisions.md`](fork/decisions.md): decisions in order of date. A later one can replace an earlier one.
- [`fork/STATE.md`](fork/STATE.md): the running work log, newest first.
- `fork/releases/` and `releases/`: release notes of NOOP Forge and of NOOP.
- `superpowers/`, `fork/agent-runs/`, `fork/code-health/`, `fork/research/`, `fork/design/`,
  `fork/ios-redesign/`, `fork/lebendig/`, `fork/training-studio/`: plans, reviews and research.
- `fork/redesign-briefing.md`, `fork/redesign-prompts.md`, `fork/feature-spec.md`,
  `fork/LIQUID_TODAY_REDESIGN.md`, `fork/ONBOARDING_PLAN.md`, `fork/STRESS_PLAN.md`,
  `fork/TESTING-13.0.0.md`, `fork/HANDOVER-2026-12-22.md`, [`RR-OPTIMIZATION.md`](RR-OPTIMIZATION.md) and
  other dated notes.

Many records speak of "the fork" and "the owner". Up to December 2026 that means NOOP Forge and DX23876.

If two documents disagree, the source code is right, then the newest decision, then the guide.
