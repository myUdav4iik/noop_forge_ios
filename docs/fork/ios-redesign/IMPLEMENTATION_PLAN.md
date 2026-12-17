# NOOP Forge · iPhone performance, sleep and ASCII Horizon

Planned 2026-12-16. Implementation started 2026-12-16 (phases 0–3). Check a box only after verifying the result.
Record evidence and remaining gaps in [STATE.md](../STATE.md). Track individual screens in the
[inventory](INVENTORY.md).

Analysis migration required: no. This checkpoint documents the plan. Phase 5 has a separate decision
if the investigation leads to a scoring change.

Use [STYLE.md](../../../STYLE.md) and the [original redesign plan](PLAN.md) for visual details.
The December 16 brief replaces two earlier header choices. Lead with the date and show only a sliders
icon for customization. Follow the [fork rules](../AGENT_RULES.md) for Apple platforms and verification.

## 0. Local checkpoints before every change

- [x] Inspect staged, unstaged and untracked work on the current branch. Preserve existing work and
      identify unrelated changes before staging anything. Capture baseline screenshots and measurements.
- [x] **Before every UI or backend change, create a local checkpoint commit** and record its hash and
      scope. Repeat within a phase when starting another change. Keep UI and backend work separate.
- [ ] After each change, run focused checks, inspect the diff and commit the verified result locally.
      Keep unrelated work out of feature commits. No push, release or tag is part of this plan.

## 1–2. Reproduce and fix scrolling problems first

- [ ] Profile Today, Sleep, Deep Timeline and a long dashboard on an iPhone. Repeat while syncing,
      receiving live heart rate, opening the editor and returning from a detail screen.
- [x] Record the device, OS, data volume, refresh rate, frame stalls and main-thread work in Instruments.
      Distinguish dropped frames from a gesture intercepting the drag.
- [x] Inspect `ForgeTodayView` for repeated refreshes, pinned-bar updates, automatic scrolling and
      high-priority long presses. Check chart drags, tile menus and editing gestures separately.
- [x] Fix measured causes. Limit live updates to affected views, move expensive reads and calculations
      off the main thread, reuse chart geometry and artwork, and defer offscreen work where useful.
- [ ] Repeat the same trace after each fix and after adding artwork. A vertical swipe starting on a
      dial, chart or tile should scroll without opening the editor. Sync must preserve scroll position.

Proposed targets are smooth 60 fps, up to 120 fps on ProMotion when available, immediate tab feedback
and under 200 ms to show cached details. Report measured results and remaining hitches.

## 3–4. Investigate the sleep mismatch and explain the score

A score above 80 was reported for a night that felt closer to 30. Start with the December 15,
2026 report and confirm the local wake date. The actual night has not been inspected.

- [x] Trace the displayed value through `DashboardRestScore`. Identify the source, wake date, last
      completed sync and whether the score was imported, calculated locally or carried from an earlier night.
- [x] Compare the detected start and end, time awake, gaps between sleep fragments, naps, missing
      measurements and corrections with the overnight timeline. Check whether quiet wakefulness was
      counted as sleep. Keep the investigation on device.
- [x] For local scores, reproduce the breakdown from the stored inputs used by `AnalyticsEngine.Rest`.
      Current weights are duration versus need 50%, efficiency 20%, deep and REM contribution 20%,
      and consistency 10%. Do not apply this breakdown to an imported percentage.
- [x] Show the night, source and data coverage beside the score. Label older readings and pending sync.
      Explain any confidence warning using observed gaps. Avoid an invented confidence percentage.
- [x] Surface the existing *How did you sleep?* choices (Poorly, Okay, Rested) beside the measured
      result. Preserve the journal response separately. Offer **Review night** and **Correct sleep times**.
- [ ] Verify the same night and source across Today, Sleep, Trends, widgets and Watch. Cover partial
      sync, imported nights, missing stages, fragmented sleep, manual corrections and day rollover.

## 5. Change analysis only if the evidence supports it

- [x] Classify the mismatch as a display issue, source selection, sleep detection, score calculation
      or a difference between the estimate and the wearer's experience. Record unresolved causes.
- [x] Reproduce any defect with regression tests. Evaluate proposed formula changes across multiple
      varied nights. Keep personalized estimates experimental until validated.
- [x] Record the migration decision. Presentation-only work requires no migration. If stored results
      can become stale, follow the current analysis recipe and rebuild rules, preserve raw inputs and
      wearer corrections, and verify downstream Recovery. Recheck release status before any version bump.

Status 2026-12-16: phases 1–2 fixed the measured causes (chart gestures, Today's page-wide refresh, Apple Health
sync on the main thread, the night chart's gradient); still open there are traces while syncing, with live heart
rate, opening the editor and returning from a detail page, and a long dashboard on the wearer's data. Phase 5: the
mismatch was the estimate (sparse staging reads deep and REM high) plus score weighting; the owner chose a steeper
shortfall, long wake-ups, slow onset and half deep and REM credit on sparse staging (`1378ec0bd`, rides on AI-40,
GRDB v122). Phase 3–4: the Sleep page asks how the night felt beside the score with **Correct sleep times**, names
the score's source, reads its score through `DashboardRestScore` like Today, and Today's Sleep dial says
"rough estimate" on a sparse night. **Review night** is the Sleep page itself; the cross-surface check is open.
Phase 7: the date leads Today, Customize is the sliders icon, and calibration is said once under the Recovery
dial with the explanation on the Recovery page (`0f421ae14`); repeated advice in the day card and feed is not yet
checked. Phase 8: the compact Deep Timeline entry sits under the dials (`ac38cc494`) and the page has one name across
Home, Health and search; keeping the selected date and scroll position on return is not yet checked. Deep Timeline audit, first round (`4cfeeb0cc`): heart rate breaks at
missing data on every pulse curve, zoom in/out, Night and Whole day buttons stand in for the gestures, meals
have a lane, the day label and readout follow the app's language and clock, and a direct open no longer lands
on an old day. Still open: synchronized inspection between the lanes and the chart, time-range presets beyond
Night, and gaps on the sparse non-heart signals.

## 6. Shared ASCII components

- [ ] Audit existing `ScoreRing`, `ForgeKit`, `ForgeAscii` and StrandDesign components before adding any.
      Reuse semantic tokens, system monospaced figures, native symbols and localized units.
- [ ] Standardize circular scores in ASCII mode with the 60 intervals, partial final tick and clockwise
      sweep from STYLE.md. Preserve the existing score scale, formatter and other saved ring styles.
- [ ] Provide shared segmented bars, histograms, heatmaps, sparklines and metric tiles where needed.
      Distinguish loading, missing, zero and populated values visually and through VoiceOver.

## 7. Rebuild the home screen

Proposed reading order, with illustrative data and abbreviated controls for the sketch only.

```text
Wed, Dec 16  ⌄                   Alerts   +   Settings

             .  :+###*:.      .    .
       .:++**###%%%%%%###*++:.   .
          .  .  :-===-: .  .

       72                41                82
    Recovery           Strain            Sleep

● Connected · 84%                          Sliders icon

Deep Timeline                                       ›
  ─────╮    ╭──╮      ╭╮   ╭──────╮
       ╰────╯  ╰──────╯╰───╯      ╰────
  00       04       08       12       16       20

HRV                Resting HR             Steps
48 ms              56 bpm                 7,482
▂▃▂▅▆▄▇            ▆▅▄▃▅▂▃                ▂▃▅▆▇██

Your day
14:32   Walking                              24 min
12:15   Lunch                              620 kcal
```

- [x] Remove the redundant Today heading. Keep date navigation, unread indicator, Add and Settings.
- [x] Use an icon-only sliders button with a 44 × 44 pt hit target and a **Customize Today** VoiceOver
      label. Preserve long press, Cancel, Add a widget, Done and accessible alternatives to dragging.
- [ ] Keep one shallow illustration, three equal dials, compact connection and battery status, then
      the Deep Timeline entry. Preserve saved layouts, visibility choices and the pinned score bar.
- [ ] Show calibration progress once near its dial. Put the explanation behind a tap. Resolve repeated
      advice from the same data and clock so it never appears twice in the day card and feed.
- [ ] Use aligned statistics, short trends and a chronological event feed. Check the narrowest layout,
      large text, empty data and the final row above the tab bar.

## 8. Give Deep Timeline a one-tap entry

- [x] Reuse `ForgeDayHeartWidget` and `TabRoute.fullDayChart` for a full-width preview below the dials.
      Avoid duplicating an existing tile. Keep a direct entry when the event feed is hidden.
- [ ] Use **Deep Timeline** consistently in Home, Health and search. Keep **Your day** for the event
      feed. Preserve the selected date and return to the same scroll position.
- [ ] Audit `FullDayChartView` and fill gaps in zoom, reset, day navigation, time ranges, metric layers,
      synchronized inspection and sleep, workout, meal and journal annotations. Show missing intervals.
- [ ] Test one-handed scrolling, deliberate chart inspection and an accessible alternative to gestures.

## 9–10. Backgrounds and chart consistency

- [x] Start with original ASCII clouds and a blue-white halftone texture inspired by the
      [dot pattern](https://pl.pinterest.com/pin/533113674656469072/) and
      [clouds](https://pl.pinterest.com/pin/1073123417614163313/). Compare against the actual images
      during design review. Only the public preview descriptions were available during planning.
      Done (`b7abe7d07`): Today's backdrop can be the day-cycle scene or one of five skies drawn in code over
      the whole page: Clouds and Halftone slide; Cloudscape, Ocean (fish) and Dot wave are ASCII animations
      whose characters change place and shape. Animated or Static, still under Reduce Motion and while the page
      scrolls. Scrolling with a drawn sky is not yet measured on a cool phone.
- [x] Offer Horizon, Clouds, Halftone and Minimal first. Explore Solar, Night Sky, intensity, density,
      time-of-day variants and optional on-device photo conversion later. Preserve existing themes and photos.
      Done (`b7abe7d07`): Settings › Today picture, under the ASCII ring style; photo backdrops keep precedence.
- [x] Fade artwork into the canvas above the readings. Exclude decoration from hit testing and VoiceOver.
      Keep detail forms quiet. Check contrast in both themes. Done: photographed in dark and light on the phone;
      the header band is dimmed under a page sky, and light pages draw dense glyphs in the stronger blue.
- [ ] Add a few more static backgrounds, original and drawn in code like the others, each checked in both
      themes behind real cards. Candidates: Night sky (sparse stars, a thin moon, a faint constellation line),
      Dunes (halftone ridges in sand tones), Contour (topographic lines, as Training's scene), Rain (slanted
      ASCII strokes thinning toward the bottom), Aurora (soft halftone bands), Blueprint (a fine grid with
      measured ticks). The ASCII scenes (Cloudscape, Ocean, Dot wave) already work as stills via Static.
- [ ] Later, not now (owner, 2026-12-16): animated backgrounds that stay smooth. Findings so far:
      - Drawing the ASCII scenes live (`ForgeAsciiSceneView`, 700–900 text glyphs a frame at 7–9 fps) costs
        the main thread; Static feels clearly faster on the owner's phone. Pausing while scrolling and an
        equatable scene view did not visibly fix it (unmeasured: the phone was warm and locked).
      - Tried: rendering each scene into a 16 s seamless loop (crossfade over the first 2 s) as HEVC with
        alpha, 2x, 15 fps, played by `AVQueuePlayer` + `AVPlayerLooper` (`Tools/ascii-backdrops/make.sh`,
        parked on the local branch `wip/ascii-video-backdrops`, `90d4e1a6d`). About 2–3.5 MB a video, 16 MB
        for three scenes in two themes. On the owner's iPhone the sky did not move: undiagnosed. Check first
        whether the player ever reaches `play()` (the `onAppear` inside `ForgeBackground`, `scenePhase`), then
        whether AVPlayerLayer shows HEVC alpha there at all.
      - Other routes to weigh: fewer glyphs per frame with pre-resolved symbols, a short pre-rendered frame
        loop in a `CALayer` (memory-bound), or motion limited to the cheap layer drift Clouds and Halftone use.
      - Until one works, Background motion could default to Static.
- [ ] Audit every circular graphic across Recovery, Sleep, Strain, Health, Training, Nutrition, goals,
      Day Reserve and widgets. Use the same dial conventions wherever the value represents progress.
- [ ] Keep precise continuous heart-rate traces. Align ticks, units, labels and cursor behavior. Use
      segmented bars for load and progress, stage bands for sleep and compact histograms for weekly data.

## 10a. The theme across the app and the other screens (current focus, owner 2026-12-16)

Today has the date-led header, the ASCII dials, the picture and the drawn skies; the other tabs were redesigned
in the 2026-12-14 section round ([PLAN.md](PLAN.md)) and have not been revisited since. Bring them to the same
standard before more Today work. Track each page in the [inventory](INVENTORY.md) (`Design status`, `Verified`).

- [ ] Photograph every tab and its main pages on the phone in dark and light, read-only with launch arguments,
      and write one difference list against Today and the section directions in PLAN.md: page head, accent
      use, card surface and radius, type (mono figures, title sizes), spacing, empty and loading states.
      First pass 2026-12-17 on the simulator: [THEME_REVIEW.md](THEME_REVIEW.md), 16 items with proposed rules,
      waiting for the owner's confirmation. Still to capture: 25 core pages, You in dark, the Nutrition tab
      past its setup sheet.
- [ ] One overall theme: the same header pattern on every tab (title or date, one actions row), the same card
      surface, chips, buttons and section titles from the shared kit (`ForgeTheme`, `ForgeKit`,
      `ForgeComponents`), and no page with its own one-off colours or sizes. Check Increase Contrast and Reduce
      Transparency.
- [ ] Backgrounds beyond Today: decide whether the chosen sky or static background shows on the other tabs
      too, quieter, or each section keeps its own scene (Sleep's night sky, Training's contour, Health's pulse).
      Settings and detail forms stay without art.
- [ ] Training, Sleep, Health, Nutrition, then You, Coach and Journal: fix the difference list one tab at a
      time, one commit each, with a photo of every changed page in both themes.
- [ ] Then the dial audit and chart consistency above, across the same pages.

## 11. Make the existing inactivity buzz easier to use

Current iPhone path is **Settings → Alerts and reminders**. Both **Enable wrist alerts** and
**Enable inactivity reminder** must be on. The detector infers stillness from motion during history
sync, so the buzz can lag by one or more syncs.

- [ ] Surface **Move reminder** in settings search and offer a Home shortcut. Reuse `InactivityPrefs`,
      `SedentaryDetector` and the existing vibration path. Keep it opt-in.
- [ ] Group the threshold (15–120 minutes, default 45), repeat interval, strength, active hours and
      quiet hours. Show the last check and the reason a buzz is blocked when known.
- [ ] Verify worn status, cooldown, sleep and workout suppression, stale motion, reconnect and quiet
      hours across midnight. Add missing safeguards and test a user-triggered vibration and one-hour snooze.
- [ ] Verify timing, delivery and duplicate prevention on a real strap. Record model, sync timing and
      observed results. Consider optional movement-break history after verification.

## 12. Add restrained motion

- [ ] Follow [Apple motion guidance](https://developer.apple.com/design/human-interface-guidelines/motion)
      and STYLE.md. Use a single artwork entrance, score sweep and subtle press feedback. Keep digits
      readable immediately. Try a native transition from the preview into Deep Timeline.
- [ ] Keep cloud drift brief and let it settle. Avoid looping decoration, replay on scrolling and
      moving controls. Stop offscreen work. Respect Reduce Motion, Low Power Mode and quiet motion.
- [ ] Recheck scrolling before considering extra day transitions or a brief goal celebration.

## 13. Optional follow-ups

These are suggestions for later prioritization. Assess analysis impact separately for each.

- [ ] Personal energy check-ins compared with experimental Day Reserve.
- [ ] Yearly heatmap for sleep, recovery, strain, stress, HRV and training.
- [ ] Score explanations and data coverage across all metrics.
- [ ] Morning, Work, Training, Evening and Minimal dashboard profiles.
- [ ] Sleep discrepancy history pairing journal ratings with that night's score and source.

## 14. Final verification

- [ ] Run focused package and app tests, source hygiene and localization checks. Build NOOPiOS and,
      for shared changes, Strand on macOS. Verify affected widgets and Watch surfaces.
- [ ] Capture before-and-after iPhone screenshots for every changed screen with matching data. Check
      light and dark themes, narrow widths, large text, long translations, VoiceOver, Reduce Motion,
      Increase Contrast and Reduce Transparency.
- [ ] Test full scroll range, editor cancel and save, deep links, offline use, sync, missing records,
      saved appearances and layout persistence. Repeat the performance traces from phases 1–2.
- [ ] Record test results, hardware coverage, unresolved sleep findings and local checkpoint hashes
      in the project state. Leave unverified work unchecked.
