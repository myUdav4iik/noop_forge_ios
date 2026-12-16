# iOS redesign: ASCII Horizon across the app

Next round · [Implementation plan and checklist](IMPLEMENTATION_PLAN.md) (2026-12-16)

Started 2026-12-14. Direction: [STYLE.md](../../../STYLE.md). Screen checklist: [INVENTORY.md](INVENTORY.md).
Analysis migration required: no. Presentation only: no scoring, storage, sync, Bluetooth or preference meaning changes.
Android is left alone in this round (owner's brief), so commits need `Android-follow-up:` lines.

## Rules for everyone working on it

- Preserve every feature, action, setting, route, gesture, accessibility label and localized string. Logic, bindings,
  `@AppStorage` keys, `NavigationLink` values and data reads stay as they are. Never remove functionality to look
  minimal; move it behind progressive disclosure instead.
- Comments that record an owner decision ("owner 2026-11-28: ...") stand. Do not reverse one; work within it.
- Tokens only: `ForgeColor`, `ForgeSection`, `ForgeFont`, `StrandFont`, `NoopMetrics`, `ForgeRadius`, `ForgeOpacity`,
  `NoopMotion`. No new hex literals outside `ForgeTheme.swift` / `ForgeAscii.swift`.
- No new user-facing strings unless unavoidable (each one needs translations; `Tools/i18n_audit.py --ci`).
- No type nested in a view named like a SwiftUI property wrapper (`State`, `Binding`, ...): the pinned Xcode 26.6
  rejects it.
- No Xcode builds by section agents: one checkpoint build at a time, run by the coordinator.

## Design system (coordinator owns these files)

| Part | File | Use |
|---|---|---|
| Section identity (accent, scene) | `StrandiOS/Forge/ForgeAscii.swift` · `ForgeSection` | `section.accent` for what can be pressed, `section.scene` for the one illustrated moment |
| ASCII scenes | `ForgeAscii.swift` · `ForgeAsciiArt(scene:height:columns:tint:thinking:)` | `.nightSky` Sleep, `.contour` Training, `.pulse` Health, `.bloom` Recovery, `.harvest` Nutrition, `.orb` Coach; Today keeps the raster horizon |
| Readout | `StrandiOS/Forge/ForgeKit.swift` · `ForgeReadout` | mono figure, unit beside, "–" when missing |
| Measured rule | `ForgeKit.swift` · `ForgeTickRule` | instrument pages only, under an illustrated head or between instrument groups |
| Illustrated head | `ForgeKit.swift` · `ForgeSceneHead(section:height:tint:content:)` | one per page at most |
| Actions | `ForgeKit.swift` · `ForgePrimaryButtonStyle`, `ForgeSecondaryButtonStyle` | 48 pt, card radius, STYLE.md press |
| Empty / working states | `ForgeKit.swift` · `ForgeEmptyState`, `ForgeWorkingGlyphs` | empty areas, waiting |
| Score dial | `Strand/Liquid/ScoreRing.swift` · `ScoreRing`, `SegmentedScoreDial` | every score ring follows the wearer's ring style |
| Surfaces, header, titles, chips | `StrandiOS/Forge/ForgeTheme.swift` | `forgeCard`, `ForgeLargeHeader`, `ForgeSectionTitle`, `ForgeChip` |
| Rows, tiles, badges | `ForgeComponents.swift`, `ForgeTileKit.swift` | `ForgeGroup`, `ForgeRow`, `ForgeMetricTile`, `ForgeTileHeader` |

## Section directions

- **Today**: the ASCII mountain horizon, segmented dials, one organized overview (done in the 2026-12-14 checkpoint;
  this round polishes).
- **Recovery**: the bloom scene in the score's colour, organic forms, precise figures, calm feedback.
- **Training**: orange accent for every action, strong type, precise timers, the contour scene on the start hero.
- **Sleep**: violet and midnight, the night-sky scene in the head, quiet charts.
- **Nutrition**: warm sand and olive, clean breakdowns, the existing food photography; the harvest scene only where
  no photograph stands.
- **Health**: scientific precision, the pulse trace, measured ticks, instrument detail.
- **Coach**: minimal conversation, the orb as its identity, the restrained thinking band while writing.
- **Settings**: native grouping and controls, excellent type, no art.

## Ownership for the section round

| Owner | Files |
|---|---|
| Coordinator | `ForgeTheme.swift`, `ForgeKit.swift`, `ForgeAscii.swift`, `ForgeComponents.swift`, `ForgeTileKit.swift`, `Strand/Liquid/**`, `Packages/StrandDesign/**`, `StrandiOS/App/**`, `docs/**` |
| Sleep | `ForgeSleep*.swift`, `ForgeNightBreakdown.swift`, `ForgeStageLanes.swift`, `ForgeBedtimeRegularityCard.swift`, `ForgeSimilarNightsCard.swift` |
| Training | `ForgeTraining*.swift`, `ForgeWorkout*.swift`, `ForgeStrengthView.swift`, `ForgeWeekPlanView.swift`, `ForgeLoadCalendar.swift`, `ForgeFitnessProgress.swift`, `StrandiOS/Forge/Studio/**` |
| Health and scores | `ForgeHealth*.swift`, `ForgeVital*.swift`, `ForgeCycle*.swift`, `ForgeAge*.swift`, `ForgeEnergyView.swift`, `ForgeTrendsView.swift`, `ForgeFocusView.swift`, `ForgeChargeDetailView.swift`, `ForgeScoreDetailViews.swift`, `ForgeDriver*.swift`, `ForgeWearCalendar.swift` |
| Nutrition | `StrandiOS/Forge/Food/**`, `ForgeNutritionWidget.swift` |
| Coach, You, Settings | `ForgeYouView.swift`, `ForgeSettings*.swift`, `ForgeWatchSettingsView.swift`, `ForgeCoach*.swift`, `ForgeHelpView.swift`, `ForgeSearchView.swift`, `ForgeWeeklyReportView.swift`, `ForgeJournalView.swift`, `ForgeLogSheet.swift`, `ForgeMorningSheet.swift` |

Shared Apple screens under `Strand/Screens/**` also compile for macOS; a section agent edits one only when it is
reached from its section, keeps it compiling for both platforms (guard iOS-only code), and lists it in its report.

## Status

Tracked per screen in [INVENTORY.md](INVENTORY.md) (`Design status`, `Verified`). Checkpoints are recorded in
[`docs/fork/STATE.md`](../STATE.md).
