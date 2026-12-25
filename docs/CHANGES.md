# What this fork changed

Everything on this page is different from [NOOP Forge](https://github.com/DX23876/noop_forge) 13.2.0, as it was on
24 December 2026. All other features come from that project and from [NOOP](https://github.com/ryanbr/noop), and the
[feature guide](FEATURES.md) lists them. The pictures show demo mode with made-up numbers.

## In short

| Area | Change |
|---|---|
| Look | New design drawn in text characters, five skies, two app icons |
| Today | The date on top, heart rate right under the rings |
| Heart rate | Gaps in the recording stay visible |
| Sleep | A stricter score, which says when it is only an estimate |
| Speed | Less work while you scroll, sync or come back to the app |
| Android | Removed |

## New look

<table>
  <tr><th>NOOP Forge 13.0</th><th>This fork</th></tr>
  <tr>
    <td><img src="assets/screenshots/v13.0.0/today-light.webp" width="300" alt="Today in NOOP Forge 13.0, with a photo of a mountain lake behind glowing rings"></td>
    <td><img src="assets/screenshots/v13.2.0/today-light.webp" width="300" alt="Today in this fork, with mountains drawn in text characters above segmented rings and the heart rate of the day below"></td>
  </tr>
</table>

- Pictures on Today, Sleep, Health and Training are drawn from text characters.
- The large "Today" heading is gone. The date leads the page, and a tap on it opens the timeline.
- The heart rate of the day sits right under the rings and opens the Deep Timeline.
- While the app is still learning what is normal for you, the Recovery ring says so once, instead of a second line on top.

### Five skies for Today

<p align="center"><img src="assets/screenshots/v13.2.0/skies.webp" width="940" alt="Today in dark mode with five different skies: Clouds, Halftone, Cloudscape, Ocean and Dot wave"></p>

From left to right: Clouds, Halftone, Cloudscape, Ocean and Dot wave. They move slowly or stand still, as you choose, and
they pause while you scroll. You find them in Settings → Appearance.

### Two app icons

<p align="center"><img src="assets/screenshots/v13.2.0/icons.webp" width="560" alt="Four app icons: Default, Navy, White and ASCII"></p>

White and ASCII (the two on the right) are new.

## Sleep

<img src="assets/screenshots/v13.2.0/sleep.webp" width="280" align="right" alt="The Sleep page with 8:15 hours asleep, a score of 94 and the question How did you sleep">

**The score is stricter.** A night of under six hours could score above 80 before. Now:

- Sleep far below your need costs more. Under 85 % of your need, points drop three times as fast.
- From the second long wake-up on, each one costs 2 points, up to 10. Long means five minutes or more.
- Taking longer than 20 minutes to fall asleep costs up to 10 points.
- If the strap recorded little movement, deep and REM sleep count only half.

**The score is more honest.** The page says when it is only a rough estimate, and where it comes from.

**You can answer.** "How did you sleep?" sits next to the score. Your answer never changes the score, but the page tells
you when the two do not match.

<br clear="right">

## Heart rate

- When the strap recorded nothing, the line stops. Before, it was drawn straight through the gap.
- The Deep Timeline has buttons for zooming, so you do not need gestures.
- It opens on today, and it marks when you ate.

## Speed

- Changing a setting updates only the pages that use it. Before, every open page was built again.
- The Apple Health sync no longer holds up the screen.
- Coming back to the app reads the last few days from Apple Health instead of 30.
- Sleep, Training and the heart rate chart no longer redraw with every heartbeat.
- Today's Strain is calculated once and shared by the app, the widgets and the Watch.

## Removed

The Android app and everything that belonged only to it. If you need it, use
[NOOP Forge](https://github.com/DX23876/noop_forge) or [NOOP](https://github.com/ryanbr/noop). [Why](ANDROID.md)

## An experiment

**Day reserve** is a card for Today that you can switch on in Settings → Lab. It is off by default and changes no score.

## For developers

- The documents are rewritten for this fork.
- After a merge, a script removes the Android files again ([fork guide](FORK_GUIDE.md)).
- 600 unused translation entries are gone.
- The full history is in the [commits](https://github.com/myUdav4iik/noop_forge_ios/commits/main).

## More pictures

| Today, dark | Health | Training |
|---|---|---|
| <img src="assets/screenshots/v13.2.0/today-dark.webp" width="260" alt="Today in dark mode"> | <img src="assets/screenshots/v13.2.0/health.webp" width="260" alt="Health with a drawn pulse and four vitals in their usual range"> | <img src="assets/screenshots/v13.2.0/training.webp" width="260" alt="Training with the start button and the plans"> |
| **Nutrition** | **Recovery** | **Muscles** |
| <img src="assets/screenshots/v13.2.0/nutrition.webp" width="260" alt="Nutrition with calories, protein, carbs and fat of the day"> | <img src="assets/screenshots/v13.2.0/recovery.webp" width="260" alt="The Recovery page with a score of 84 and the reasons for it"> | <img src="assets/screenshots/v13.2.0/muscles.webp" width="260" alt="The muscle map with the share of each muscle"> |
| **Strength** | **Week plan** | **Add entry** |
| <img src="assets/screenshots/v13.2.0/strength.webp" width="260" alt="Strength with the next workout and the weekly volume"> | <img src="assets/screenshots/v13.2.0/week-plan.webp" width="260" alt="The plan of the week with done and planned days"> | <img src="assets/screenshots/v13.2.0/log.webp" width="260" alt="The Add entry sheet"> |
