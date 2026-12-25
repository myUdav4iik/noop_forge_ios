<p align="center">
  <img src="docs/assets/forge-icon.png" alt="noop_forge_ios" width="112">
</p>

<h1 align="center">noop_forge_ios</h1>

<p align="center">
  <b>Your strap. Your numbers. No subscription.</b><br>
  Recovery, sleep and training from a WHOOP 4.0, 5.0 or MG strap, worked out on your own device.<br>
  For iPhone, iPad, Mac and Apple Watch. No account, no cloud.<br>
  <sub>By <a href="https://github.com/myUdav4iik">myUdav4iik</a></sub>
</p>

<p align="center">
  <a href="docs/IOS.md"><b>Install</b></a> ·
  <a href="docs/FEATURES.md"><b>Features</b></a> ·
  <a href="docs/FAQ.md"><b>FAQ</b></a> ·
  <a href="docs/PRIVACY_SECURITY.md"><b>Privacy</b></a> ·
  <a href="docs/README.md"><b>All docs</b></a>
</p>

> [!NOTE]
> **This is a personal fork, not the original.** It is based on
> [NOOP Forge](https://github.com/DX23876/noop_forge) by DX23876, which is based on
> [NOOP](https://github.com/ryanbr/noop) by ryanbr. Most of the work here is theirs. For ready-made
> downloads or an Android app, use their projects. Please report problems with this fork here, not to them.

> [!WARNING]
> **Keep your strap away from the official WHOOP app.** It installs firmware updates by itself. On WHOOP
> 5.0 and MG, firmware **50.43.1.0** and **50.43.2.0** are reported to hold back data from independent apps,
> and WHOOP offers no way back.
> [How to check your strap](docs/FAQ.md#should-i-update-my-whoop-50-or-mg)

<p align="center">
  <img src="docs/assets/screenshots/v13.2.0/hero.webp" width="940" alt="Four screens of this fork in demo mode: Today with the Recovery, Strain and Sleep rings, the Sleep page, the Training page, and Today in dark mode with the Halftone sky">
</p>
<p align="center"><sub>Version 13.2 in demo mode, with made-up numbers. <a href="docs/CHANGES.md#more-pictures">More pictures</a></sub></p>

## What it does

The app reads your strap over Bluetooth and works out how well you recovered, how hard your day was, how
you slept and how your training is going. Everything is calculated and stored on your device.

| Area | What you get |
|---|---|
| **Today** | Recovery, Strain and Sleep at a glance, tiles you arrange yourself, a timeline of the day, one Log sheet for everything |
| **Sleep** | Sleep stages against your usual night, sleep debt, a bedtime for tonight, editing and adding nights, a silent strap alarm |
| **Health** | Vitals in your own range, stress by the hour, guided breathing, trends, a journal and what goes together with your good days |
| **Training** | A strength logger, 1,324 exercises, plans for strength, running, cycling and triathlon, GPS workouts, a muscle map, training load |
| **Nutrition** | A food log with barcode and label reading, pots and recipes, a diet plan, calories and nutrients |
| **Body and goals** | Weight trend and forecast, tape measurements, progress photos, daily to long-term goals |
| **ECG** | Readings on a WHOOP MG (experimental, not a medical device) |
| **AI coach** | Optional and off by default, with your own key, server or ChatGPT plan, and you choose what it may read |
| **Around the app** | Home and Lock Screen widgets, Live Activities, Siri and Shortcuts, an Apple Watch app, a Mac app with a menu bar item |
| **Your data** | Imports from WHOOP, Apple Health, Hevy, Strong, Oura, Garmin, Fitbit and others, one backup file, export of everything |

No strap? An Apple Watch can stand in for it (beta). Every feature in detail:
[feature guide](docs/FEATURES.md).

## What is different in this fork

<p align="center">
  <img src="docs/assets/screenshots/v13.2.0/skies.webp" width="940" alt="Today in dark mode with five different skies: Clouds, Halftone, Cloudscape, Ocean and Dot wave">
</p>

- **A new look.** Pictures drawn in text characters, and five skies for Today, moving or still.
- **A stricter sleep score.** Short nights, long wake-ups and slow onsets cost points, and the app says when a score is
  only an estimate.
- **A clearer Today.** The date leads the page, and the heart rate of the day sits right under the rings.
- **Honest heart rate charts.** The line stops where the strap recorded nothing.
- **Faster.** Less work while you scroll, sync or come back to the app.
- **Two more app icons,** White and ASCII.
- **Apple devices only.** The Android app is removed.

All changes with pictures: **[What this fork changed](docs/CHANGES.md)**

## Install

There are no ready-made downloads of this fork yet, so you build it yourself on a Mac with Xcode:

```bash
git clone https://github.com/myUdav4iik/noop_forge_ios.git
cd noop_forge_ios
brew install xcodegen
Tools/bootstrap-nomic.sh     # once: files for the coach's on-device memory
xcodegen generate
open Strand.xcodeproj
```

Choose the scheme **NOOPiOS** and your iPhone, or **Strand** for the Mac, then press Run. A free Apple ID is
enough, but the app then has to be installed again every seven days. On your phone the app is called NOOP Forge.
Step by step:
[iPhone and iPad](docs/IOS.md), [Mac and everything else](docs/BUILD.md).

| Device | Needs |
|---|---|
| iPhone, iPad | iOS or iPadOS 17 |
| Mac | macOS 13 |
| Apple Watch | watchOS 10, together with the iPhone app |

## Privacy

There is no NOOP server and no account, and nobody but you can see your data. The app goes online only for
a daily update check, which you can switch off, and for things you turn on or press yourself, such as the
coach, food lookups or a Hevy connection. No ads, no tracking, no analytics. The full list is in
[privacy and security](docs/PRIVACY_SECURITY.md).

## Read more

| You want to | Read |
|---|---|
| find an answer quickly | [FAQ](docs/FAQ.md) |
| know how a score is calculated | [Analytics](docs/ANALYTICS.md) |
| set up the coach | [Coach guide](docs/fork/COACH.md) |
| understand the code | [Architecture](docs/ARCHITECTURE.md) · [Build](docs/BUILD.md) |
| change something | [Contributing](docs/CONTRIBUTING.md) · [Fork guide](docs/FORK_GUIDE.md) |
| know how the strap talks | [Protocol](docs/PROTOCOL.md) |

## Help

Found a bug or have an idea? Open an [issue](https://github.com/myUdav4iik/noop_forge_ios/issues) and attach the
strap log. [SUPPORT.md](SUPPORT.md) says how to save it.

## Credits

This fork would not exist without [ryanbr/noop](https://github.com/ryanbr/noop) and
[DX23876/noop_forge](https://github.com/DX23876/noop_forge). If the app is useful to you, you can
[support DX23876 on Ko-fi](https://ko-fi.com/dx23876).

The Bluetooth work builds on community research:
[`johnmiddleton12/my-whoop`](https://github.com/johnmiddleton12/my-whoop) (WHOOP 4.0),
[`b-nnett/goose`](https://github.com/b-nnett/goose) (WHOOP 5.0/MG) and
[OpenStrap](https://github.com/OpenStrap) (MG ECG). Storage uses
[`groue/GRDB.swift`](https://github.com/groue/GRDB.swift). Everyone else is named in
[ATTRIBUTION.md](ATTRIBUTION.md).

> [!IMPORTANT]
> This is not a medical device. Its scores, ECG readings and health values are estimates for personal use,
> not medical advice or a diagnosis. If you have health concerns, talk to a doctor. The project is not
> affiliated with WHOOP.

## License

[PolyForm Noncommercial License 1.0.0](LICENSE): free for personal, non-commercial use. Anyone who passes on
any part of this code, changed or not, has to include the license terms and both of these lines:

```
Required Notice: Copyright 2026 NoopApp
Required Notice: Copyright 2026 DX23876 (NOOP Forge) – https://github.com/DX23876/noop_forge
```

See also [NOTICE](NOTICE).
