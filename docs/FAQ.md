# FAQ

- [Scores and numbers](#scores-and-numbers)
- [Strap and firmware](#strap-and-firmware)
- [Your data](#your-data)
- [Installing and updating](#installing-and-updating)
- [Help and bug reports](#help-and-bug-reports)

## Scores and numbers

### Why is my resting heart rate lower than in the WHOOP app?

The two apps measure different things in the same night. This app shows the **lowest level your heart held for
five minutes**. The WHOOP app's number is closer to the **average of the whole night**, which is a few beats
higher. A gap of 5 to 8 bpm is normal, and neither number is wrong.

You can check it in the strap log:

```
rhr day=2026-07-16 floor=44 nightMean=50 inBedSamples=30247
```

`floor` is what this app shows, and `nightMean` is close to the WHOOP app. If their difference matches the
difference you see, your data is fine.

### Why is my HRV different from the WHOOP app?

HRV comes from the time between heartbeats, and small differences in which beats count change the result. A small
gap is normal. If the value is about **twice** as high, report it with this line from the strap log:

```
hrv diag day=2026-07-16 rmssd=52ms sdnn=98ms coverage=2.54 collapsedCov=1.99 dupBeats=62
```

A `coverage` above 1.0 means that more beats arrived than fit into the time, so some were counted twice.

### Why does a score say "Calibrating"?

A score compares you with yourself, so it needs a few nights first. The app shows how many are missing. Do not
press **Reset Recovery baseline** to speed it up: that starts the count from zero.

### Why does my sleep score say it is an estimate?

The strap recorded too little that night, for example without movement data. The app still gives a score, but tells
you not to rely on it.

### Which numbers are measured and which are estimated?

- **Measured by the strap:** heart rate, the time between beats, skin temperature, movement, and steps on a WHOOP
  5.0 or MG.
- **Calculated from that:** resting heart rate, HRV, breathing rate, sleep times and sleep stages.
- **The app's own scores:** Recovery, Strain, Sleep, stress, Fitness Age, Vitality and AgeLess.

[Analytics](ANALYTICS.md) explains each one. In the app, "How accurate is Forge?" (Settings → About) shows how the
sleep results compare with a sleep lab. If a value needs something your strap cannot measure, the app says so
instead of guessing.

### Why are my steps missing, marked "est." or wrong?

- **WHOOP 4.0** sends no steps. The app estimates them from movement and marks them "est.". It tunes the estimate
  with your phone's count, and a real count from the phone wins. Adjust it under Settings → Strap → Steps.
- **WHOOP 5.0 and MG** count steps. If the total is always off by the same factor, use **Step correction** in the
  same place.

The total can differ from Apple Health for two reasons. A day here ends after your night, not at midnight. And if
your iPhone and Apple Watch both counted a walk, the app takes the higher count instead of adding them.

### Is this a medical device?

No. All values are estimates for personal use, not a diagnosis.

## Strap and firmware

### Should I update my WHOOP 5.0 or MG?

**Keep the strap away from the official WHOOP app.** It installs updates by itself, and there is no way back.
Firmware 50.43.1.0 and 50.43.2.0 are reported to hold back data from apps like this one. Uninstall the WHOOP app
from the phone you use here.

This app never updates firmware. It shows your version on the Devices page, and says there when a strap is
locked. DX23876 collects reports and what helps on the
[firmware page](https://dx23876.github.io/forge/firmware/).

### Can I use the app without a strap?

Yes, as a beta. During setup, choose the Apple Watch. Its heart rate, HRV and sleep are then scored instead. You
can also import your history and look at it without any device.

### Does it work with other devices?

Any Bluetooth heart-rate strap works for live heart rate and workouts. Oura, Amazfit, Mi Band and Garmin are
experimental. See [Devices](FEATURES.md#devices).

## Your data

### Does my data leave my device?

Not on its own. There is no server and no account. The app goes online for the daily update check, which you can
switch off, and for things you turn on or press yourself, for example the coach, food lookups, Hevy or
intervals.icu. [Privacy](PRIVACY_SECURITY.md) lists every case.

### How do I bring in my history?

Settings → Data & Backup. Everything is read on your device.

- **WHOOP:** ask for your data export at app.whoop.com, then import the zip.
- **Apple Health:** connect it directly, or import the export from the Health app for the full history.
- **Training:** Hevy, Liftosaur, Strong and FitNotes, and GPX, TCX and FIT files.
- **Others:** Oura, Fitbit, Garmin and Mi Fitness exports, and food from Cronometer or MacroFactor.

### Can I use a backup from NOOP or NOOP Forge?

**Into this app: yes.** It opens backups (`.noopbak`) from ryanbr's NOOP and from NOOP Forge.

**Back from this app: do not count on it.** This app's database is newer and nobody has tested the way back.
Keep the old backup before you switch.

### Where should I keep a backup?

Choose a folder under Settings → Data & Backup → Backup & Sync, for example in iCloud Drive. The app then saves
one a day when you open it. The file is not encrypted, so keep it somewhere only you can open.

## Installing and updating

### How do I install or update it?

You build it with Xcode: [iPhone and iPad](IOS.md), [Mac](BUILD.md#mac). Updating keeps your data. With a free
Apple ID you have to install it again every seven days.

### "Check for updates" offers me a version. Should I take it?

No. The check still looks at the releases of NOOP Forge, the project this fork is based on. That is a different
app and it would not have the changes made here. You can switch the check off under Settings → About. To update
this fork, use `git pull`.

### Is there an Android app?

Not here. See [Android](ANDROID.md) for the projects that have one.

### Why is some text in English?

The app speaks ten languages. Exercise instructions stay in English. If you find other English text, please
report the page and your language.

## Help and bug reports

[SUPPORT.md](../SUPPORT.md) says where to ask and what to include. The most important part is the strap log:
Settings → Strap → Connection diagnostics → Strap log.

### How can I help?

- Report what breaks, with the log.
- Say what is confusing and what would be better.
- Correct a translation.
- Change the code: read [Contributing](CONTRIBUTING.md) first.
- Support DX23876, who wrote most of this app, on [Ko-fi](https://ko-fi.com/dx23876).
