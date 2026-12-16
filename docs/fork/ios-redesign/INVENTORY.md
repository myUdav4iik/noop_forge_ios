# iOS redesign inventory (NOOP Forge, target NOOPiOS)

Date: 2026-12-15. Purpose: the persistent checklist for the full iOS visual redesign, following `STYLE.md` ("ASCII Horizon"). Every screen below starts at Design status `todo` and Verified `–`. Update both columns as a screen is redesigned and then photographed (iOS and Android side by side, per `docs/fork/AGENT_RULES.md`).

`revised` denotes a source and interaction pass. A dash in Verified means the revised screen still needs a fresh visual check.

Sources: `docs/fork/pages.json` (139 registered pages), the iOS UI code under `StrandiOS/`, `StrandiOSWidgets/` and the shared Apple views in `Strand/Screens/`, `Strand/Liquid/`, `Strand/Onboarding/`, `Strand/Forge/` that `project.yml` compiles into NOOPiOS (excluded for iOS: `Strand/App/ContentView.swift`, `RootView.swift`, `StrandApp.swift`, `Strand/MenuBar`, `Strand/Screens/NotificationSettingsView.swift`, `Strand/System/NOOPAppIntents.swift`). The app has two skins: Forge ("new design", default; `ForgeDesignPrefs.isEnabled()`) and the classic/Liquid skin. A redesign touches the Forge views first; the shared `Strand/Screens` views are rendered by both skins.

How to read the tables: "Primary file(s)" lists the repo-relative path and the main struct of each view. "How to open" gives the DEBUG launch argument when one exists (verified against `StrandiOS/App/RootTabView.swift` and `StrandiOS/App/StrandiOSApp.swift`); where it gives a navigation path instead, the path comes from reading the code and has not been captured on a simulator.

## How to open a screen in the simulator (DEBUG builds only)

Launch the NOOPiOS scheme on one named simulator with arguments, for example `xcrun simctl launch <udid> <bundle id> --demo-seed --demo-route charge`. Always add `--demo-seed` (or `--demo-data`): it fills the shared demo account, names the profile "Mika", and skips onboarding, Terms and What's New. A capture start (`--demo-tab`, `--demo-route`, `--demo-screen`) also suppresses the morning journal sheet. Light or dark: `-theme.appearance light|dark`. Batch capture tooling lives in `Tools/screens/` (`export_ios.sh`, `ios_plan.py`).

### `--demo-tab <name>` (opens a tab; handled in `RootTabView.init`)
`today` (tag 0), `trends` (tag 1, same as health), `health` (tag 1), `training` (tag 2), `sleep` (tag 3), `more` (tag 4, the You/More stack), `nutrition` (tag 5), `coach` (opens the coach sheet over Today; the coach has no tab). Forge tab order: Today, Training, Nutrition, Sleep, Health.

### `--demo-route <key>` (pushes a page on a tab stack; `RootTabView.init` and `demoAuditRoute`)
Matching is case-insensitive.

- Pushed on the Today stack (`ForgeRoute`): `charge`, `weekly`, `forgestrength`, `muscles`, `forgeworkouts`, `weekplan`, `search`, `forgeageless`, `forgecycle`, `forgefood`, `forgefoodadd`, `fitnessprogress`. Also `forge-effort` (Effort 13.5, Charge 38) and `forge-rest` (Rest 72) through `demoAuditRoute`.
- You / Settings sheet: `settings`, `you` (the You page), `settings-hub` (Settings hub inside You), `settings-strap`, `settings-devices`, `settings-scores`, `allfeatures` (`ForgeSettingsRoute`), `log` (Log sheet), `journal`, `journal-morning`.
- Settings subpages, `sub-<name>` (opened over their page): `sub-backupsync`, `sub-storage`, `sub-applehealth`, `sub-datasources`, `sub-testcentre`, `sub-limitations`, `sub-equipment`, `sub-exercisemedia`, `sub-heartratesharing`, `sub-bodymeasurements`, `sub-applewatch`, `sub-shortcuts`.
- Settings pages, `page-<SettingsPage rawValue lowercased>`: `page-roadmap`, `page-profile`, `page-goals`, `page-strap` (opens the Forge Strap page), `page-batteryrecording`, `page-strapactions`, `page-training`, `page-todaytrends`, `page-notifications`, `page-coach`, `page-siri`, `page-languageunits`, `page-appearance`, `page-calculations`, `page-databackup`, `page-help`, `page-lab`, `page-about`. Also `settings-page-<rawValue exact case>` (for example `settings-page-databackup`).
- Shared screens pushed from a tab (tab in brackets): `workouts`[2], `strength`[2], `cardio`[2], `trainingload`[2], `goals`[2], `plan`[2], `live`[2], `journey`[2], `insights`[1], `intelligence`[1], `rhythm`[1], `rhythmage`[1], `energyplan`[1], `fused`[1], `hydration`[1], `weight`[1], `energy`[1], `stress`[1], `ecg`[1], `body`[1], `ageless`[1], `labbook`[1], `breathe`[1], `explore`[1], `compare`[1], `trends`[1], `metric-hrv`[1], `focus-fitness`, `focus-sleep`, `focus-vitals`, `focus-body`, `focus-mind`, `focus-more`[1], `fullday`[1], `food`[1], `momentum`[0], `applehealth`[0], `miband`[0], `limits`[0], `testcentre`[0], `siri`[0], `powersaving`[0], `shortcutsexport`[0], `devices`[0], `backup`[0], `datasources`[0], `automations`[0], `howitworks`[0], `alarms`[3].
- Prefix forms (`demoAuditRoute`): `more-<key>` for `profile, devices, training, momentum, insightshub, intelligence, coach, coachsettings, goaljourney, insights, explore, compare, live, workouts, health, labbook, stress, breathe, rhythm, ecg, strength, cardio, trainingload, body, energyplan, ageless, rhythmage, fusedrecord, applehealth, miband, datasources, backupsync, shortcutsexport, nooplimitations, alarms, automations, testcentre, sirishortcuts, powersaving, settings, settingssearch`; `tab-<key>` for `fulldaychart, battery, metricexplorer, workouts, datasources, stress, sleep, health, hydration, coupled, weight, energy, strength, cardio, trainingload, coach, goals, trends`; `metric-<MetricCatalog key>`; `category-analysis|healthbody|tools`.

### `--demo-screen <name>` (one screen full-bleed in a NavigationStack, gates bypassed; `DemoScreens` in `StrandiOSApp.swift`)
`today` (classic), `liquidtoday`, `forgetoday`, `trendsdashboard`, `overviewdashboard`, `trends`, `sleep`, `forgesleep`, `live`, `stress`, `workouts`, `strength`, `strengthdetails`, `strengthsession`, `cardio`, `trainingload`, `traininghistory`, `body`, `bodysite`, `energyplan`, `health`, `insights`, `explore`, `compare`, `startworkout`, `addworkout`, `library`, `weighin`, `longtermsetup`, `onboarding`, `explainers`, `settings`, `forgesettings`, `forgestrap`, `forgesources`, `project`, `trainingsettings`, `moreanalysis`, `morehealth`, `moretools`, `chargebreakdown`, `devices`, `devicescatalog`, `fitnessage`, `vitality`, `addwizard`, `ouraonboarding`, `ouradevice`, `bondrefused`, `cardkinds`; plus the prefix forms `metric-<MetricCatalog key lowercased>` (for example `metric-sleep_total_min`) and `settings-<SettingsPage rawValue lowercased>`.

### Data and state flags
- `--demo-seed`: seed the deterministic demo data and profile, skip first-run gates. `--demo-data`: same gate bypass with the shared Android demo account.
- `--demo-hour <0-23>` pins Today to that hour's day-cycle frame. `--demo-hero <charge>,<effort>,<rest>` pins the three ring values (0-100).
- `--demo-sync` fakes a connected strap with a looping sync (Today header morph). `--demo-charging` fakes a charging battery. `--demo-live` fakes live heart rate. `--demo-activity` seeds a walk and a strength session.
- `--demo-cycle` seeds a cycle and turns cycle tracking on; `--demo-cycle-day <n>` sets the cycle day. `--demo-lab` seeds lab markers. `--demo-logger` seeds the strength logger. `--demo-your-week` opens the Studio week card. `--demo-analysis-banner` shows the analysis update banner. `--demo-skip-energy-onboarding` skips the energy onboarding. `--demo-status split-sharp|split-mild|both-high` overrides the Training load verdict.
- `--demo-scroll-bottom` or `--demo-scroll-to <id>` scrolls a `ScreenScaffold` page for a mid or end capture.

## Navigation enums (every case)

- `RootTabView` tabs (Forge): tag 0 Today (`ForgeTodayView`), 2 Training (`ForgeTrainingView`), 5 Nutrition (`ForgeFoodView`), 3 Sleep (`ForgeSleepView`), 1 Health (`ForgeHealthView`); the gear opens Settings with an adjacent You page (tag 4 stack). `ForgeTab`: today, training, sleep, health, nutrition.
- `ForgeRoute` (StrandiOS/Forge/ForgeChargeDetailView.swift): charge, effort(stored:charge:), rest, weeklyReport, strength, muscles, workouts, weekPlan, search, journal, settingsSection(SettingsSectionID), ageless, focus(ForgeFocusArea), workout(startTs:sport:), cycle, food, foodAdd, fitnessProgress.
- `ForgeFocusArea`: fitness, sleep, vitals, body, mind, more.
- `ForgeYouRoute` (StrandiOS/Forge/ForgeYouView.swift): settings, badges.
- `ForgeSettingsRoute` (StrandiOS/Forge/ForgeSettingsView.swift): allFeatures, scoringGuide, strap, devicesSources, appleWatch.
- `MoreDestination` (StrandiOS/App/RootTabView.swift): category(MoreCategory), profile, devices, training, momentum, insightsHub, intelligence, coach, coachSettings, goalJourney, insights, explore, compare, live, workouts, health, labBook, stress, breathe, rhythm, ecg, strength, cardio, trainingLoad, body, energyPlan, ageless, rhythmAge, fusedRecord, appleHealth, miBand, dataSources, backupSync, shortcutsExport, noopLimitations, alarms, automations, testCentre, siriShortcuts, powerSaving, settings, howItWorks, settingsSearch(String), settingsPage(SettingsPage).
- `MoreCategory`: analysis, healthBody, tools.
- `TabRoute` (Strand/App/TabRoute.swift): fullDayChart, battery, metric(String), effort(DashboardEffortReadout), metricSourced(key:source:), metricExplorer, workouts, workoutDetail(startTs:sport:), dataSources, stress, sleep, sleepAdd, health, hydration, coupled, weight, energy, strength, cardio, trainingLoad, coach, goals, periodGoal(UUID), trends.
- `SettingsPage` (Strand/Screens/SettingsSearchCatalog.swift): roadmap, profile, goals, strap, batteryRecording, strapActions, training, todayTrends, notifications, coach, siri, languageUnits, appearance, calculations, dataBackup, help, lab, about. Standalone screens: roadmap, goals, batteryRecording, strapActions, notifications, coach, siri.
- `SettingsSubpage` (Strand/Screens/SettingsSubpage.swift): bodyMeasurements, exerciseMedia, equipment, testCentre, dashboard(String), backupSync, appleWatchData, storage, heartRateSharing, appleHealth, dataSources, shortcutsExport, noopLimitations.
- `SettingsSheet` (Strand/Screens/SettingsSheet.swift): whatsNew, scoringGuide, acknowledgements, howNoopWorks, appleWatchSetup, heartRateZones, stepCalibration, diagnostics.
- `GoalsRoute` (Strand/Screens/Goals/GoalsOverviewView.swift): detail, longTermDetail, list, longTerm, archive, review, settings, setup, badges.
- `QuickAction` (RootTabView, sheet over the shell): menu, live, workout, journal, breathe, liveSession, battery, customizeToday, goals, forgeLog, addWorkout, activityStatus.
- `ForgeLogChoice` (Log sheet entries): coachWrite, coachSpeak, coachPhoto, workout, weight, journal, drink, energy, sleep, labMarkers, breathe, liveHeartRate, startWorkout, status.
- `ForgeTodayWidget.Kind` (Today widgets): measure, trainingLoad, goals, energy, water, liveHeart, momentum, lastNight, weekPlan, coachNote, ageless, lastWorkout, cycle, tonight, breathe, nextSession, changes, whatWorks, strap, dietGoal, nutrition, dayHeart.
- Food subpages (`ForgeFoodView`): score, badges, plan, nutrients. `HelpTarget`: today, todayEdit, momentum, updates, status, add, devices, sleep, metricHRV, dataSources, goals, coachSettings, backupSync, settingsHelp.

## Counts per area

| Area | Rows |
|---|---|
| Today (tab and dashboard widgets) | 46 |
| Recovery (Charge), Strain (Effort), Rest detail | 10 |
| Sleep (tab and subpages) | 19 |
| Training (workouts, Studio, library, live, intervals, import) | 45 |
| Nutrition / Food (tab, plan, add, setup) | 23 |
| Health (tab, focus areas, metrics, vitals, cycle, AgeLess, trends) | 40 |
| Journal and check-ins | 17 |
| AI Coach (chat, letters, memory, settings) | 14 |
| You / Profile | 7 |
| Devices, strap, battery | 18 |
| Settings (hub, pages, subpages) | 34 |
| Onboarding and permissions | 6 |
| Notifications, reminders, alarms, Siri | 8 |
| Search, Help, Weekly report | 4 |
| Widgets and Live Activities (StrandiOSWidgets) | 22 |
| Shared sheets, editors, pickers, dialogs | 12 |
| System states (loading, empty, error, offline) | 10 |
| **Total** | **335** |

## Today (tab and dashboard widgets)

Tab 0. Forge skin is the default; classic/Liquid skins are still compiled for iOS and reachable with `--demo-screen`.

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Today (Forge, default) | `StrandiOS/Forge/ForgeTodayView.swift` `ForgeTodayView` | `--demo-tab today`; `--demo-screen forgetoday` | revised | – |
| Today header (title and date, alerts, battery, coach, add, settings) and status below rings | `StrandiOS/Forge/ForgeTheme.swift` `ForgeLargeHeader`<br>`StrandiOS/Forge/ForgeTheme.swift` `ForgeHeaderBattery`<br>`StrandiOS/Forge/ForgeTheme.swift` `ForgeHeaderIcon`<br>`StrandiOS/Forge/ForgeActivityStatus.swift` `ForgeStatusChip`<br>`StrandiOS/Forge/ForgeActivityStatus.swift` `ForgeBellButton` | Top of every Forge tab (`--demo-tab today`) | revised | – |
| Today rings hero (Charge / Effort / Rest) | `Strand/Liquid/OrganicScoreRing.swift` `OrganicScoreRing`<br>`Strand/Liquid/ScoreRing.swift` `ScoreRing`<br>`StrandiOS/Forge/ForgeComponents.swift` `ForgeMiniRings` | `--demo-tab today`; `--demo-hero c,e,r` pins the three values | revised | – |
| Today timeline (food, drinks, journal, workouts, sleep) | `Strand/Forge/ForgeTimeline.swift` `ForgeTimeline` | Today, below the widget area | revised | – |
| Today hint banner | `StrandiOS/Forge/ForgeTodayHint.swift` `ForgeTodayHint` | Today, first launch | revised | – |
| Last night header (morning) | `StrandiOS/Forge/ForgeMorningSheet.swift` `ForgeLastNightHeader` | Today / morning sheet | todo | – |
| Widget area (edit, add, reorder, resize) | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeTodayWidgetArea`<br>`StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeTodayWidgetView`<br>`StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeTodayTile` | Today > Customize | revised | – |
| Widget gallery (add a widget) | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeWidgetGallery` | Today > Customize > Add a widget | revised | – |
| Widget: Measure tile (any catalog metric) | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeMeasureWidget` | Today widget kind `measure` | todo | – |
| Widget: Training load | `Strand/Liquid/LiquidTrainingLoadSection.swift` `LiquidTrainingLoadSection` | Widget kind `trainingLoad` | todo | – |
| Widget: Goals | `Strand/Screens/Goals/GoalsTodaySection.swift` `GoalsTodaySection` | Widget kind `goals` | todo | – |
| Widget: Energy | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeEnergyWidget` | Widget kind `energy` | todo | – |
| Widget: Water | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeWaterWidget` | Widget kind `water` | todo | – |
| Widget: Live heart rate (small and wide) | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeLiveHeartWidget`<br>`StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeLiveHeartWideWidget`<br>`StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeBeatingHeart` | Widget kind `liveHeart` | todo | – |
| Widget: Momentum | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeMomentumWidget` | Widget kind `momentum` | todo | – |
| Widget: Last night | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeLastNightWidget` | Widget kind `lastNight` | todo | – |
| Widget: Week plan | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeWeekPlanWidget` | Widget kind `weekPlan` | todo | – |
| Widget: Coach note | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeCoachNoteWidget` | Widget kind `coachNote` | todo | – |
| Widget: AgeLess (small and wide) | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeAgeLessWidget`<br>`StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeAgeLessWideWidget` | Widget kind `ageless` | todo | – |
| Widget: Last workout | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeLastWorkoutWidget` | Widget kind `lastWorkout` | todo | – |
| Widget: Cycle | `StrandiOS/Forge/ForgeTodayMoreWidgets.swift` `ForgeCycleWidget` | Widget kind `cycle` (needs `--demo-cycle`) | todo | – |
| Widget: Tonight (bedtime and alarm) | `StrandiOS/Forge/ForgeTodayMoreWidgets.swift` `ForgeTonightWidget` | Widget kind `tonight` | todo | – |
| Widget: Breathe | `StrandiOS/Forge/ForgeTodayMoreWidgets.swift` `ForgeBreatheWidget` | Widget kind `breathe` | todo | – |
| Widget: Next session | `StrandiOS/Forge/ForgeTodayMoreWidgets.swift` `ForgeNextSessionWidget` | Widget kind `nextSession` | todo | – |
| Widget: Changes | `StrandiOS/Forge/ForgeTodayMoreWidgets.swift` `ForgeChangesWidget` | Widget kind `changes` | todo | – |
| Widget: What works | `StrandiOS/Forge/ForgeTodayMoreWidgets.swift` `ForgeWhatWorksWidget` | Widget kind `whatWorks` | todo | – |
| Widget: Strap | `StrandiOS/Forge/ForgeTodayMoreWidgets.swift` `ForgeStrapWidget` | Widget kind `strap` | todo | – |
| Widget: Diet goal | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeDietGoalWidget` | Widget kind `dietGoal` | todo | – |
| Widget: Nutrition | `StrandiOS/Forge/ForgeNutritionWidget.swift` `ForgeNutritionWidget` | Widget kind `nutrition` | todo | – |
| Widget: Day heart rate | `StrandiOS/Forge/ForgeDayHeartWidget.swift` `ForgeDayHeartWidget` | Widget kind `dayHeart` | todo | – |
| Widget: Stress through the day | `StrandiOS/Forge/ForgeTodayWidgets.swift` `ForgeStressDayWidget` | Today widget area | todo | – |
| Tile board (customise Today tiles) | `StrandiOS/Forge/ForgeTileBoard.swift` `ForgeTileBoardView` | Settings > Today & Trends > Tile board; Today > Edit | todo | – |
| Page arrange board (Forge tab layouts) | `StrandiOS/Forge/ForgePageArrange.swift` `ForgeArrangeBoard`<br>`StrandiOS/Forge/ForgePageArrange.swift` `ForgeArrangeHint`<br>`StrandiOS/Forge/ForgePageArrange.swift` `ForgeArrangeFoot` | Any Forge tab > Arrange | todo | – |
| Today customization sheet (classic) | `Strand/Screens/TodayCustomizationSheet.swift` `TodayCustomizationSheet`<br>`Strand/Screens/DashboardExtraSectionsToggleList.swift` `DashboardExtraSectionsSheet`<br>`Strand/Screens/DashboardArrangeHint.swift` `DashboardArrangeHintSheet` | Classic Today > customise | todo | – |
| Updates inbox (letters, notices) | `Strand/Screens/UpdatesInboxView.swift` `UpdatesInboxView`<br>`Strand/Liquid/UpdatesMarkHint.swift` `UpdatesMarkHint` | Today header mark / bell | todo | – |
| Analysis update banner | `Strand/Screens/AnalysisUpdateBanner.swift` `AnalysisUpdateBanner` | `--demo-analysis-banner` | todo | – |
| Active workout indicator on Today | `Strand/Screens/TodayView.swift` `ActiveWorkoutIndicatorCard` | Start a workout, return to Today | todo | – |
| Today, classic style | `Strand/Screens/TodayView.swift` `TodayView` | `--demo-screen today` | todo | – |
| Today, liquid style | `Strand/Liquid/LiquidTodayView.swift` `LiquidTodayView` | `--demo-screen liquidtoday` | todo | – |
| Today, trends dashboard style | `Strand/Screens/TrendsDashboardView.swift` `TrendsDashboardView` | `--demo-screen trendsdashboard` | todo | – |
| Today, overview dashboard style | `Strand/Screens/OverviewDashboardView.swift` `OverviewDashboardView` | `--demo-screen overviewdashboard` | todo | – |
| Day picker (popover / sheet) | `Strand/Screens/TodayView.swift` `TodayView`<br>`Strand/Screens/EnergyDetailView.swift` `EnergyDetailView` | Today header date control | todo | – |
| Steps calibration sheet | `Strand/Screens/SettingsView.swift` `StepsCalibrationSheet` | Settings > Strap > Steps; Today steps tile | todo | – |
| Full-day heart rate | `Strand/Screens/FullDayChartView.swift` `FullDayChartView`<br>`Strand/Screens/FullDayChartView.swift` `WholeDayLanes` | `--demo-route fullday` | todo | – |
| Momentum | `Strand/Screens/MomentumView.swift` `MomentumScreen`<br>`Strand/Screens/MomentumView.swift` `MomentumView`<br>`Strand/Screens/MomentumCard.swift` `MomentumCard` | `--demo-route momentum` | todo | – |
| Morning suggestion card / pattern suggestions | `Strand/Screens/MorningSuggestionCard.swift` `MorningSuggestionCard`<br>`Strand/Screens/PatternSuggestionsCard.swift` `PatternSuggestionsCard`<br>`Strand/Screens/HiddenPatternsCard.swift` `HiddenPatternsCard` | Today cards | todo | – |

## Recovery (Charge), Strain (Effort), Rest detail

Pushed on the Today stack (ForgeRoute).

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Charge detail | `StrandiOS/Forge/ForgeChargeDetailView.swift` `ForgeChargeDetailView` | `--demo-route charge`; tap the Charge ring on Today | todo | – |
| Effort detail | `StrandiOS/Forge/ForgeScoreDetailViews.swift` `ForgeEffortDetailView` | `--demo-route forge-effort`; tap the Effort ring | todo | – |
| Rest detail | `StrandiOS/Forge/ForgeScoreDetailViews.swift` `ForgeRestDetailView` | `--demo-route forge-rest`; tap the Rest ring | todo | – |
| Score detail parts (header, daily chart, explainer, why rows) | `StrandiOS/Forge/ForgeScoreDetailViews.swift` `ForgeDetailHeader`<br>`StrandiOS/Forge/ForgeScoreDetailViews.swift` `ForgeDailyChart`<br>`StrandiOS/Forge/ForgeScoreDetailViews.swift` `ForgeExplainer`<br>`StrandiOS/Forge/ForgeScoreDetailViews.swift` `ForgeWhyRow`<br>`StrandiOS/Forge/ForgeScoreDetailViews.swift` `ForgeEffortTargetBar`<br>`StrandiOS/Forge/ForgeDriverScale.swift` `ForgeDriverScale` | Inside the three detail pages | todo | – |
| Charge breakdown (sheet) | `Strand/Screens/ChargeBreakdownFormat.swift` `ChargeBreakdownSection`<br>`Strand/Screens/ChargeBreakdownFormat.swift` `ChargeBreakdownDemoHost` | `--demo-screen chargebreakdown` | todo | – |
| Charge metric detail | `Strand/Screens/MetricExplorerView.swift` `MetricDetailView` | `--demo-route metric-recovery` | todo | – |
| Coach "why" sheet | `StrandiOS/Forge/ForgeCoachWhySheet.swift` `ForgeCoachWhySheet` | Today > Ask why on a score | todo | – |
| Scoring guide: how Charge, Effort, Rest are scored | `StrandiOS/Forge/ForgeSettingsHubs.swift` `ForgeHowScoresView`<br>`Strand/Screens/ScoringGuideView.swift` `ScoringGuideView` | `--demo-route settings-scores` | todo | – |
| Your scoring model | `Strand/Screens/IntelligenceView.swift` `IntelligenceView` | `--demo-route intelligence` | todo | – |
| Explainer figures | `Strand/Forge/ForgeExplainerDrawings.swift` `ExplainerPanel`<br>`Strand/Forge/ForgeExplainerDrawings.swift` `ExplainerSheet` | `--demo-screen explainers` | todo | – |

## Sleep (tab and subpages)

Tab 3.

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Sleep tab (Forge) | `StrandiOS/Forge/ForgeSleepView.swift` `ForgeSleepView` | `--demo-tab sleep`; `--demo-screen forgesleep` | todo | – |
| Sleep head (rest ring) | `StrandiOS/Forge/ForgeSleepHead.swift` `ForgeSleepHead`<br>`StrandiOS/Forge/ForgeSleepHead.swift` `ForgeHeadRestRing` | Top of the Sleep tab | todo | – |
| Night breakdown | `StrandiOS/Forge/ForgeNightBreakdown.swift` `ForgeNightBreakdown` | Sleep tab | todo | – |
| Stage lanes and week strip | `StrandiOS/Forge/ForgeStageLanes.swift` `ForgeStageLanes`<br>`StrandiOS/Forge/ForgeStageLanes.swift` `ForgeSleepWeekStrip` | Sleep tab | todo | – |
| Sleep debt | `StrandiOS/Forge/ForgeSleepDebtView.swift` `ForgeSleepDebtView` | Sleep tab > Sleep debt | todo | – |
| Sleep periods (naps and edits) | `StrandiOS/Forge/ForgeSleepPeriodsView.swift` `ForgeSleepPeriodsView`<br>`StrandiOS/Forge/ForgeSleepPeriodsView.swift` `ForgeSleepPeriodsLink` | Sleep tab > Sleep periods | todo | – |
| Bedtime regularity | `StrandiOS/Forge/ForgeBedtimeRegularityCard.swift` `ForgeBedtimeRegularityCard` | Sleep tab | todo | – |
| Similar nights | `StrandiOS/Forge/ForgeSimilarNightsCard.swift` `ForgeSimilarNightsCard` | Sleep tab | todo | – |
| Wear calendar | `StrandiOS/Forge/ForgeWearCalendar.swift` `ForgeWearStrip` | Sleep tab / Health | todo | – |
| Night signals tile | `StrandiOS/Forge/ForgeSleepView.swift` `ForgeNightSignalTile` | Sleep tab | todo | – |
| Sleep (shipped full page) | `Strand/Screens/SleepView.swift` `SleepView` | `--demo-screen sleep`; `--demo-route tab-sleep` | todo | – |
| Add a sleep / edit a night (sheets) | `Strand/Screens/SleepView.swift` `SleepTimeEditor`<br>`Strand/Screens/SleepNightEditing.swift` `SleepUndoStrip` | Log sheet > Sleep (`TabRoute.sleepAdd`) | todo | – |
| Stages card and stage detail | `Strand/Screens/StagesCard.swift` `StagesCard`<br>`Strand/Screens/StagesCard.swift` `StageDetailView`<br>`Strand/Screens/StagesVsTypicalCard.swift` `StagesVsTypicalCard` | Sleep page | todo | – |
| Night detail, asleep duration, hours vs needed, debt ledger | `Strand/Screens/NightDetailCard.swift` `NightDetailCard`<br>`Strand/Screens/AsleepDurationCard.swift` `AsleepDurationCard`<br>`Strand/Screens/HoursVsNeededCard.swift` `HoursVsNeededCard`<br>`Strand/Screens/SleepDebtLedgerCard.swift` `SleepDebtLedgerCard` | Sleep page | todo | – |
| Sleep heart-rate chart | `Strand/Screens/SleepHRChart.swift` `SleepHRChart` | Sleep page | todo | – |
| Sleep customization sheet | `Strand/Screens/SleepCustomizationSheet.swift` `SleepCustomizationSheet` | Sleep page > Customise | todo | – |
| Deleted sleep nights | `Strand/Screens/DeletedSleepNightsSection.swift` `DeletedSleepNightsSection` | Sleep page | todo | – |
| Alarms (smart alarm) | `Strand/Screens/SmartAlarmView.swift` `SmartAlarmView` | `--demo-route alarms` | todo | – |
| Caffeine log card | `Strand/Screens/CaffeineLogCard.swift` `CaffeineLogCard` | Sleep / Health page | todo | – |

## Training (workouts, Studio, library, live, intervals, import)

Tab 2.

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Training tab (Forge) | `StrandiOS/Forge/ForgeTrainingView.swift` `ForgeTrainingView` | `--demo-tab training` | todo | – |
| Training flagship (plan, today, ladder, offers) | `StrandiOS/Forge/ForgeTrainingFlagship.swift` `ForgeTrainingFlagship`<br>`StrandiOS/Forge/ForgeTrainingFlagship.swift` `ForgePlanTodayCard`<br>`StrandiOS/Forge/ForgeTrainingFlagship.swift` `ForgeLadderPlanPage`<br>`StrandiOS/Forge/ForgeTrainingFlagship.swift` `ForgeNewPlanSheet`<br>`StrandiOS/Forge/ForgeTrainingFlagship.swift` `ForgeStrengthPlanCard` | Training tab | todo | – |
| Training body section, fitness profile, self-tests | `StrandiOS/Forge/ForgeTrainingFlagship.swift` `ForgeTrainingBodySection`<br>`StrandiOS/Forge/ForgeTrainingFlagship.swift` `ForgeFitnessProfileCard`<br>`StrandiOS/Forge/ForgeTrainingFlagship.swift` `ForgeSelfTestsSection`<br>`StrandiOS/Forge/ForgeTrainingFlagship.swift` `ForgeWhatWorksCard`<br>`StrandiOS/Forge/ForgeTrainingFlagship.swift` `ForgeEnoughWeekCard` | Training tab | todo | – |
| Training hub (shipped) | `Strand/Screens/TrainingHubView.swift` `TrainingHubView` | `--demo-route plan`; `--demo-route more-training` | todo | – |
| Workouts list (Forge) | `StrandiOS/Forge/ForgeWorkoutsView.swift` `ForgeWorkoutsView` | `--demo-route forgeworkouts` | todo | – |
| Workouts list (shipped) | `Strand/Screens/WorkoutsView.swift` `WorkoutsView` | `--demo-route workouts`; `--demo-screen workouts` | todo | – |
| Workout detail | `StrandiOS/Forge/ForgeWorkoutsView.swift` `ForgeWorkoutDetailHost`<br>`Strand/Screens/WorkoutDetailView.swift` `WorkoutDetailView`<br>`Strand/Screens/WorkoutDetailView.swift` `WorkoutRouteMap` | Workouts > a session (`ForgeRoute.workout`) | todo | – |
| Add / edit a workout (past session) | `StrandiOS/Forge/ForgeWorkoutsView.swift` `ForgeWorkoutEditor`<br>`Strand/Screens/ManualWorkoutSheet.swift` `ManualWorkoutSheet` | `--demo-screen addworkout`; Log sheet > Workout | todo | – |
| Workout actions menu | `StrandiOS/Forge/ForgeWorkoutActionsButton.swift` `ForgeWorkoutActionsButton`<br>`StrandiOS/Forge/ForgeWorkoutActionsButton.swift` `ForgeWorkoutMenuItems` | Workouts list / detail | todo | – |
| Workout import (Hevy, CSV, files) | `StrandiOS/Forge/ForgeWorkoutImport.swift` `ForgeWorkoutImport`<br>`Strand/Screens/HevyWorkoutReviewView.swift` `HevyWorkoutReviewView`<br>`Strand/Screens/HevyRoutineReviewView.swift` `HevyRoutineReviewView` | Training > Import | todo | – |
| Strength (Forge) | `StrandiOS/Forge/ForgeStrengthView.swift` `ForgeStrengthView` | `--demo-route forgestrength` | todo | – |
| Muscles (Forge) | `StrandiOS/Forge/ForgeStrengthView.swift` `ForgeMusclesView` | `--demo-route muscles` | todo | – |
| Strength (shipped) | `Strand/Screens/StrengthView.swift` `StrengthView` | `--demo-screen strength`; `--demo-route strength` | todo | – |
| Strength details / generic details sheet | `Strand/Screens/GenericStrengthDetailsSheet.swift` `GenericStrengthDetailsSheet`<br>`Strand/Screens/GenericStrengthDetailsSheet.swift` `GenericStrengthDetailsDemoHost` | `--demo-screen strengthdetails` | todo | – |
| Strength session detail | `Strand/Screens/StrengthSessionDetailView.swift` `StrengthSessionDetailView` | `--demo-screen strengthsession` | todo | – |
| Muscle analytics | `Strand/Screens/MuscleAnalyticsView.swift` `MuscleAnalyticsView`<br>`Strand/Screens/TrainingMuscleMapView.swift` `TrainingMuscleMapCard` | Strength > muscle map | todo | – |
| Cardio | `Strand/Screens/CardioView.swift` `CardioView`<br>`Strand/Screens/CardioView.swift` `FitnessTestSheet` | `--demo-screen cardio`; `--demo-route cardio` | todo | – |
| Training load | `Strand/Screens/TrainingLoadView.swift` `TrainingLoadView` | `--demo-screen trainingload`; `--demo-route trainingload`; `--demo-status split-sharp\|split-mild\|both-high` | todo | – |
| Fitness & progress | `StrandiOS/Forge/ForgeFitnessProgress.swift` `ForgeFitnessProgressCards`<br>`StrandiOS/Forge/ForgeLoadCalendar.swift` `ForgeLoadCalendar` | `--demo-route fitnessprogress` | todo | – |
| Training history | `Strand/Screens/TrainingHistoryView.swift` `TrainingHistoryView` | `--demo-screen traininghistory` | todo | – |
| Training progress | `Strand/Screens/TrainingProgressView.swift` `TrainingProgressListView`<br>`Strand/Screens/TrainingProgressView.swift` `TrainingProgressDetailView` | Training hub > Progress | todo | – |
| Week plan | `StrandiOS/Forge/ForgeWeekPlanView.swift` `ForgeWeekPlanView` | `--demo-route weekplan` | todo | – |
| Training plan board (builder intake) | `Strand/Screens/TrainingPlanBoard.swift` `PlanBoardView`<br>`Strand/Screens/TrainingPlanBuilderView.swift` `TrainingPlanBuilderView`<br>`Strand/Screens/TrainingPlanChecks.swift` `PlanChecksView` | Training > New plan | todo | – |
| Training programs (editor, detail) | `Strand/Screens/TrainingProgramViews.swift` `TrainingProgramEditorView`<br>`Strand/Screens/TrainingProgramViews.swift` `TrainingProgramDetailView` | Training hub > a program | todo | – |
| Start a workout (picker) | `Strand/Screens/WorkoutSelectionScreen.swift` `StartWorkoutSheet`<br>`Strand/Screens/WorkoutSelectionScreen.swift` `WorkoutSelectionScreen` | `--demo-screen startworkout`; Today > Start workout | todo | – |
| Start configuration (zones, pacer, feedback) | `Strand/Screens/WorkoutStartConfigurationPanel.swift` `WorkoutStartConfigurationPanel`<br>`Strand/Screens/WorkoutPacerView.swift` `WorkoutPacerView`<br>`Strand/Screens/WorkoutFeedbackSettingsView.swift` `WorkoutFeedbackSettingsView` | Start a workout > options | todo | – |
| Quick start card and strength start sheet | `Strand/Screens/TrainingQuickStartCard.swift` `TrainingQuickStartCard` | Training hub; Start workout > Strength | todo | – |
| Live workout (full screen) | `Strand/Screens/LiveWorkoutView.swift` `LiveWorkoutView`<br>`Strand/Screens/LiveWorkoutContentView.swift` `LiveWorkoutContentView`<br>`Strand/Screens/LiveWorkoutMetricsPage.swift` `LiveWorkoutMetricsPage`<br>`Strand/Screens/LiveWorkoutZonesPage.swift` `LiveWorkoutZonesPage`<br>`Strand/Screens/LiveWorkoutSectionsPage.swift` `LiveWorkoutSectionsPage`<br>`Strand/Screens/LiveWorkoutElevationPage.swift` `LiveWorkoutElevationPage`<br>`Strand/Screens/LiveWorkoutControls.swift` `LiveWorkoutControls` | Start a workout (full-screen cover); `--demo-logger` | todo | – |
| Workout completion / summary | `Strand/Screens/WorkoutCompletionView.swift` `WorkoutCompletionView`<br>`Strand/Screens/WorkoutPersonalBestView.swift` `WorkoutPersonalBestView` | End a live workout | todo | – |
| Strength logger (lift log, session, sheets) | `Strand/Screens/LiftLogView.swift` `LiftLogView`<br>`Strand/Screens/LiftSessionView.swift` `LiftSessionView`<br>`Strand/Screens/LiftSessionDetailSheet.swift` `LiftSessionDetailSheet`<br>`Strand/Screens/LiftSessionEditSheet.swift` `LiftSessionEditSheet`<br>`Strand/Screens/LiftSessionExerciseSheet.swift` `LiftSessionExerciseSheet`<br>`Strand/Screens/LiftProgramEditorSheet.swift` `LiftProgramEditorSheet`<br>`Strand/Screens/LiftProgramImportSheet.swift` `LiftProgramImportSheet`<br>`Strand/Screens/LiftProgramItemSheet.swift` `LiftProgramItemSheet`<br>`Strand/Screens/TrainingHubView.swift` `NativeWorkoutLoggerView` | Start workout > Strength | todo | – |
| Logger components (heart card, effort picker) | `Strand/Screens/WorkoutLogger/WorkoutLoggerComponents.swift` `WorkoutLoggerHeader`<br>`Strand/Screens/WorkoutLogger/WorkoutLoggerComponents.swift` `EffortPickerSheet`<br>`Strand/Screens/WorkoutLogger/LiveHeartRateComponents.swift` `LiveHeartRateValue` | Inside the strength logger | todo | – |
| Exercise library | `Strand/Screens/TrainingExerciseLibraryView.swift` `TrainingExerciseLibraryView`<br>`Strand/Screens/ExerciseLibrary/ExerciseLibraryComponents.swift` `ExerciseLibraryRow` | `--demo-screen library` | todo | – |
| Exercise detail, media manager, download card | `Strand/Screens/TrainingExerciseLibraryView.swift` `TrainingExerciseDetailSheet`<br>`Strand/Screens/TrainingExerciseLibraryView.swift` `ExerciseMediaManagementView`<br>`Strand/Screens/ExerciseMediaView.swift` `ExerciseMediaView` | Library > an exercise; Settings > Training > Exercise media | todo | – |
| Interval templates (list, editor) | `Strand/Screens/IntervalTemplateViews.swift` `IntervalTemplatesView`<br>`Strand/Screens/IntervalTemplateViews.swift` `IntervalTemplateEditorView`<br>`Strand/Screens/IntervalTemplateViews.swift` `IntervalStartPicker` | More > Tools > Intervals; Start workout > Intervals | todo | – |
| Studio: start sheet, systems, import | `StrandiOS/Forge/Studio/StudioStartSheet.swift` `StudioStartSheet`<br>`StrandiOS/Forge/Studio/StudioStartSheet.swift` `StudioSystemsList`<br>`StrandiOS/Forge/Studio/StudioStartSheet.swift` `StudioImportView` | Training tab > New plan | todo | – |
| Studio: builder | `StrandiOS/Forge/Studio/StudioBuilderView.swift` `StudioBuilderView`<br>`StrandiOS/Forge/Studio/StudioStepSheet.swift` `StudioStepSheet` | Studio start sheet > a system | todo | – |
| Studio: plan, forecast, season | `StrandiOS/Forge/Studio/StudioPlanView.swift` `StudioPlanView`<br>`StrandiOS/Forge/Studio/StudioForecastChart.swift` `StudioForecastChart`<br>`StrandiOS/Forge/Studio/StudioSeasonBand.swift` `StudioSeasonBand`<br>`StrandiOS/Forge/Studio/StudioPlanView.swift` `StudioForecastPage` | Training tab > active plan | todo | – |
| Studio: active card, your week, week board | `StrandiOS/Forge/Studio/StudioActiveCard.swift` `StudioActiveCard`<br>`StrandiOS/Forge/Studio/StudioYourWeekCard.swift` `StudioYourWeekCard`<br>`StrandiOS/Forge/Studio/StudioWeekBoard.swift` `StudioWeekBoard`<br>`StrandiOS/Forge/Studio/StudioWeekCard.swift` `StudioWeekCard` | Training tab; `--demo-your-week` | todo | – |
| Studio: draft review, audit, athlete profile | `StrandiOS/Forge/Studio/StudioDraftReview.swift` `StudioDraftReview`<br>`StrandiOS/Forge/Studio/StudioAuditView.swift` `StudioAuditView`<br>`StrandiOS/Forge/Studio/StudioAthleteProfileView.swift` `StudioAthleteProfileView` | Studio plan > Review / Audit | todo | – |
| Studio: guided session and completion | `StrandiOS/Forge/Studio/StudioGuidedSessionView.swift` `StudioGuidedSessionView`<br>`StrandiOS/Forge/Studio/StudioCompletionView.swift` `StudioCompletionView` | Studio plan > Start session | todo | – |
| Studio: sheets (session, goals, reminders, fixed sessions, swap/why, dose) | `StrandiOS/Forge/Studio/StudioSessionSheet.swift` `StudioSessionSheet`<br>`StrandiOS/Forge/Studio/StudioGoalDetailSheet.swift` `StudioGoalDetailSheet`<br>`StrandiOS/Forge/Studio/StudioGoalStackView.swift` `StudioGoalStackView`<br>`StrandiOS/Forge/Studio/StudioRemindersSheet.swift` `StudioRemindersSheet`<br>`StrandiOS/Forge/Studio/StudioFixedSessionsSheet.swift` `StudioFixedSessionsSheet`<br>`StrandiOS/Forge/Studio/StudioStrengthViews.swift` `StudioSwapSheet`<br>`StrandiOS/Forge/Studio/StudioStrengthViews.swift` `StudioWhySheet`<br>`StrandiOS/Forge/Studio/StudioAddDoseSheet.swift` `StudioAddDoseSheet` | Studio plan | todo | – |
| Studio: editors and cards (strength, endurance, motive, offer, eating, strategy) | `StrandiOS/Forge/Studio/StudioStrengthEditor.swift` `StudioStrengthEditor`<br>`StrandiOS/Forge/Studio/StudioEnduranceEditor.swift` `StudioEnduranceEditor`<br>`StrandiOS/Forge/Studio/StudioMotiveCard.swift` `StudioMotiveCard`<br>`StrandiOS/Forge/Studio/StudioOfferCard.swift` `StudioOfferCard`<br>`StrandiOS/Forge/Studio/StudioEatingCard.swift` `StudioEatingCard`<br>`StrandiOS/Forge/Studio/StudioStrategyGrid.swift` `StudioStrategyGrid` | Studio builder / plan | todo | – |
| Studio: demo pages | `StrandiOS/Forge/Studio/StudioDemoPages.swift` `StudioDemoPageView` | Training tab > Studio demo | todo | – |
| Apple Watch settings (workouts on the watch) | `StrandiOS/Forge/ForgeWatchSettingsView.swift` `ForgeWatchSettingsView`<br>`StrandiOS/Forge/ForgeWatchMediaToggle.swift` `ForgeWatchMediaToggle` | You > Settings > Apple Watch (needs paired watch) | todo | – |
| Training settings sheet | `Strand/Screens/TrainingGuidanceViews.swift` `TrainingSettingsSheet` | Training tab gear | todo | – |

## Nutrition / Food (tab, plan, add, setup)

Tab 5 (Forge Nutrition).

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Nutrition tab (food log) | `StrandiOS/Forge/Food/ForgeFoodView.swift` `ForgeFoodView` | `--demo-tab nutrition`; `--demo-route forgefood`; `--demo-route food` | todo | – |
| Food log with add sheet open | `StrandiOS/Forge/Food/ForgeFoodView.swift` `ForgeFoodView` | `--demo-route forgefoodadd` | todo | – |
| Add food sheet | `StrandiOS/Forge/Food/FoodAddSheet.swift` `FoodAddSheet`<br>`StrandiOS/Forge/Food/FoodAddActions.swift` `FoodAddActions`<br>`StrandiOS/Forge/Food/FoodActionTile.swift` `FoodActionTile` | Nutrition > Add | todo | – |
| Food setup (first run) | `StrandiOS/Forge/Food/FoodSetupSheet.swift` `FoodSetupSheet` | Nutrition tab, first open | todo | – |
| Search / pick food | `StrandiOS/Forge/Food/FoodPickSheet.swift` `FoodPickSheet`<br>`StrandiOS/Forge/Food/FoodPortionSheet.swift` `FoodPortionSheet`<br>`StrandiOS/Forge/Food/FoodItemRow.swift` `FoodItemRow` | Add food > search | todo | – |
| Scan barcode, label reader, camera | `StrandiOS/Forge/Food/FoodScanView.swift` `FoodScanView`<br>`StrandiOS/Forge/Food/FoodBarcodeScanner.swift` `FoodBarcodeScanner`<br>`StrandiOS/Forge/Food/FoodLabelReader.swift` `FoodLabelReader`<br>`StrandiOS/Forge/Food/FoodCamera.swift` `FoodCamera` | Add food > Scan | todo | – |
| Describe a meal (text) | `StrandiOS/Forge/Food/FoodDescribeSheet.swift` `FoodDescribeSheet` | Add food > Describe | todo | – |
| Quick entry / copy / recipe | `StrandiOS/Forge/Food/FoodQuickSheet.swift` `FoodQuickSheet`<br>`StrandiOS/Forge/Food/FoodCopySheet.swift` `FoodCopySheet`<br>`StrandiOS/Forge/Food/FoodRecipeSheet.swift` `FoodRecipeSheet` | Add food | todo | – |
| Entry sheet and product editor | `StrandiOS/Forge/Food/FoodEntrySheet.swift` `FoodEntrySheet`<br>`StrandiOS/Forge/Food/FoodProductEditSheet.swift` `FoodProductEditSheet`<br>`StrandiOS/Forge/Food/FoodLabelForm.swift` `FoodLabelForm` | Tap an entry | todo | – |
| Meal editor, picker, cards | `StrandiOS/Forge/Food/FoodMealEditor.swift` `FoodMealEditor`<br>`StrandiOS/Forge/Food/FoodMealPicker.swift` `FoodMealPicker`<br>`StrandiOS/Forge/Food/FoodMealCard.swift` `FoodMealCard`<br>`StrandiOS/Forge/Food/FoodEmptyMealsCard.swift` `FoodEmptyMealsCard`<br>`StrandiOS/Forge/Food/FoodSavedMealRow.swift` `FoodSavedMealRow` | Nutrition tab | todo | – |
| Day figures, plate, quality ring, week strip | `StrandiOS/Forge/Food/FoodDayFigures.swift` `FoodDayFigures`<br>`StrandiOS/Forge/Food/FoodPlate.swift` `FoodPlate`<br>`StrandiOS/Forge/Food/FoodQualityRing.swift` `FoodQualityRing`<br>`StrandiOS/Forge/Food/FoodWeekStrip.swift` `FoodWeekStrip`<br>`StrandiOS/Forge/Food/FoodDayPicker.swift` `FoodDayPicker`<br>`StrandiOS/Forge/Food/FoodEnergyFigure.swift` `FoodEnergyFigure` | Nutrition tab header | todo | – |
| Food score page | `StrandiOS/Forge/Food/FoodScoreView.swift` `FoodScoreView`<br>`StrandiOS/Forge/Food/FoodNoteCard.swift` `FoodNoteCard`<br>`StrandiOS/Forge/Food/FoodNoteLine.swift` `FoodNoteLine` | Nutrition > day note (`subpage .score`) | todo | – |
| Nutrients page | `StrandiOS/Forge/Food/FoodNutrientsView.swift` `FoodNutrientsView`<br>`StrandiOS/Forge/Food/FoodNutrientCard.swift` `FoodNutrientCard` | Nutrition > nutrients (`subpage .nutrients`) | todo | – |
| Badges page and celebration | `StrandiOS/Forge/Food/FoodBadgesView.swift` `FoodBadgesView`<br>`StrandiOS/Forge/Food/FoodBadgeCelebration.swift` `FoodBadgeCelebration`<br>`StrandiOS/Forge/Food/FoodBadgesStrip.swift` `FoodBadgesStrip` | Nutrition > badges (`subpage .badges`) | todo | – |
| Diet plan (energy plan) | `StrandiOS/Forge/Food/Plan/DietPlanView.swift` `DietPlanView` | Nutrition > plan (`subpage .plan`) | todo | – |
| Diet planner (setup flow) | `StrandiOS/Forge/Food/Plan/DietPlannerView.swift` `DietPlannerView`<br>`StrandiOS/Forge/Food/Plan/DietProteinSheet.swift` `DietProteinSheet` | Diet plan > Set up | todo | – |
| Diet tracker cards, forecast, change | `StrandiOS/Forge/Food/Plan/DietTrackerCards.swift` `DietProgressCard`<br>`StrandiOS/Forge/Food/Plan/DietForecastChart.swift` `DietForecastChart`<br>`StrandiOS/Forge/Food/Plan/DietChangeCard.swift` `DietChangeCard` | Diet plan | todo | – |
| Food data settings (countries, packs, downloads) | `StrandiOS/Forge/Food/FoodDataSettingsView.swift` `FoodDataSettingsView`<br>`StrandiOS/Forge/Food/FoodCountriesSection.swift` `FoodCountriesSection`<br>`StrandiOS/Forge/Food/FoodPacksSection.swift` `FoodPacksSection` | Settings > Data (food data) | todo | – |
| Food reminders invite and recommendations | `StrandiOS/Forge/Food/FoodReminderInvite.swift` `FoodReminderInvite`<br>`StrandiOS/Forge/Food/FoodRecommendationsSheet.swift` `FoodRecommendationsSheet` | Nutrition tab | todo | – |
| Energy (Forge) | `StrandiOS/Forge/ForgeEnergyView.swift` `ForgeEnergyView` | `--demo-route energy` | todo | – |
| Energy detail / hero / onboarding (shipped) | `Strand/Screens/EnergyDetailView.swift` `EnergyDetailView`<br>`Strand/Screens/EnergyHeroCard.swift` `EnergyHeroCard`<br>`Strand/Screens/EnergyOnboarding.swift` `EnergyOnboardingFlow`<br>`Strand/Screens/EnergyCalculationView.swift` `EnergyCalculationView` | `--demo-route tab-energy`; `--demo-skip-energy-onboarding` | todo | – |
| Energy plan | `Strand/Screens/EnergyPlanView.swift` `EnergyPlanView`<br>`Strand/Screens/EnergyPlanSheets.swift` `IntakeEntrySheet`<br>`Strand/Screens/EnergyPlanSheets.swift` `FormulaSwitchSheet` | `--demo-route energyplan`; `--demo-screen energyplan` | todo | – |
| Hydration | `Strand/Screens/HydrationView.swift` `HydrationView` | `--demo-route hydration` | todo | – |

## Health (tab, focus areas, metrics, vitals, cycle, AgeLess, trends)

Tab 1.

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Health tab (Forge) | `StrandiOS/Forge/ForgeHealthView.swift` `ForgeHealthView` | `--demo-tab health` | todo | – |
| Focus: Fitness | `StrandiOS/Forge/ForgeFocusView.swift` `ForgeFocusView` | `--demo-route focus-fitness` | todo | – |
| Focus: Sleep | `StrandiOS/Forge/ForgeFocusView.swift` `ForgeFocusView` | `--demo-route focus-sleep` | todo | – |
| Focus: Heart and vitals | `StrandiOS/Forge/ForgeFocusView.swift` `ForgeFocusView` | `--demo-route focus-vitals` | todo | – |
| Focus: Body and nutrition | `StrandiOS/Forge/ForgeFocusView.swift` `ForgeFocusView` | `--demo-route focus-body` | todo | – |
| Focus: Mind and stress | `StrandiOS/Forge/ForgeFocusView.swift` `ForgeFocusView` | `--demo-route focus-mind` | todo | – |
| Focus: More | `StrandiOS/Forge/ForgeFocusView.swift` `ForgeFocusView` | `--demo-route focus-more` | todo | – |
| Health tiles, vital tile picker, live readings | `StrandiOS/Forge/ForgeHealthTiles.swift` `ForgeHealthMeasureTile`<br>`StrandiOS/Forge/ForgeHealthTiles.swift` `ForgeVitalTilePicker`<br>`StrandiOS/Forge/ForgeHealthView.swift` `ForgeLiveReadingsRow`<br>`StrandiOS/Forge/ForgeHealthView.swift` `ForgeAreaTile`<br>`StrandiOS/Forge/ForgeHealthView.swift` `ForgeLongTermTile` | Health tab | todo | – |
| Vitals readout and vital bands | `StrandiOS/Forge/ForgeVitalsReadout.swift` `ForgeVitalsReadout`<br>`StrandiOS/Forge/ForgeVitalBands.swift` `ForgeVitalBandsSection` | Health tab > Heart and vitals | todo | – |
| Health (full page, shipped) | `Strand/Screens/HealthView.swift` `HealthView` | `--demo-route health`; `--demo-screen health` | todo | – |
| Fitness age | `Strand/Screens/HealthView.swift` `FitnessAgeDemoScreen` | `--demo-screen fitnessage` | todo | – |
| Vitality | `Strand/Screens/HealthView.swift` `VitalityDemoScreen` | `--demo-screen vitality` | todo | – |
| Wearable connection state / first-run connection cards | `Strand/Screens/HealthView.swift` `WearableConnectionStateCard`<br>`Strand/Screens/HealthView.swift` `FirstRunConnectionCard` | Health page without data | todo | – |
| Metric detail (any catalog key) | `Strand/Screens/MetricExplorerView.swift` `MetricDetailView` | `--demo-route metric-hrv`; `--demo-screen metric-<key>` e.g. `metric-sleep_total_min` | todo | – |
| Steps detail | `Strand/Screens/MetricExplorerView.swift` `MetricDetailView` | `--demo-route metric-steps` | todo | – |
| Explore metrics (explorer) | `Strand/Screens/MetricExplorerView.swift` `MetricExplorerView` | `--demo-route explore`; `--demo-screen explore` | todo | – |
| Compare | `Strand/Screens/CompareView.swift` `CompareView` | `--demo-route compare`; `--demo-screen compare` | todo | – |
| Values by source (fused record) | `Strand/Screens/FusedRecordView.swift` `FusedRecordView`<br>`Strand/Screens/V5PillarHosts.swift` `FusedRecordHost` | `--demo-route fused` | todo | – |
| Stress | `Strand/Screens/StressView.swift` `StressView`<br>`Strand/Screens/StressCheckInCard.swift` `StressCheckInCard` | `--demo-route stress`; `--demo-screen stress` | todo | – |
| ECG (readings, detail, report, comparison) | `Strand/Screens/EcgReadingViews.swift` `EcgReadingsScreen`<br>`Strand/Screens/EcgReadingViews.swift` `EcgReadingDetailView`<br>`Strand/Screens/EcgReadingExtras.swift` `EcgReportPage`<br>`Strand/Screens/EcgAppleWatch.swift` `AppleWatchEcgDetailView` | `--demo-route ecg` | todo | – |
| Heart rhythm | `Strand/Screens/RhythmView.swift` `RhythmView`<br>`Strand/Screens/V5PillarHosts.swift` `RhythmHost` | `--demo-route rhythm` | todo | – |
| Rhythm age | `Strand/Screens/RhythmAgeViews.swift` `RhythmAgeDetailView` | `--demo-route rhythmage` | todo | – |
| Health records (lab book) | `Strand/Screens/LabBookView.swift` `LabBookView`<br>`Strand/Screens/LabReportReviewView.swift` `LabReportReviewView` | `--demo-route labbook`; `--demo-lab` | todo | – |
| AgeLess (Forge) | `StrandiOS/Forge/ForgeAgeLessView.swift` `ForgeAgeLessView`<br>`StrandiOS/Forge/ForgeAgeLessHero.swift` `ForgeAgeLessHero`<br>`StrandiOS/Forge/ForgeAgeLessMethodView.swift` `ForgeAgeLessMethodView`<br>`StrandiOS/Forge/ForgeAgeEmber.swift` `ForgeAgeEmber`<br>`StrandiOS/Forge/ForgeAgingSpeed.swift` `ForgeAgingSpeed` | `--demo-route forgeageless` | todo | – |
| AgeLess (shipped) | `Strand/Screens/RhythmAgeViews.swift` `AgeLessScreen`<br>`Strand/Screens/HealthspanDetailView.swift` `HealthspanDetailView`<br>`Strand/Screens/AgeLessAboutView.swift` `AgeLessAboutSheet` | `--demo-route ageless` | todo | – |
| Cycle (Forge) | `StrandiOS/Forge/ForgeCycleView.swift` `ForgeCycleView`<br>`StrandiOS/Forge/ForgeCycleView.swift` `ForgeCycleDial`<br>`StrandiOS/Forge/ForgeCycleView.swift` `ForgeCycleCalendar`<br>`StrandiOS/Forge/ForgeCycleView.swift` `ForgeCycleLogSheet`<br>`StrandiOS/Forge/ForgeCycleFertile.swift` `ForgeCycleSummaryCard` | `--demo-route forgecycle` with `--demo-cycle` (`--demo-cycle-day <n>`) | todo | – |
| Cycle tracker (shipped) and awareness cards | `Strand/Screens/SkinTempCardsView.swift` `CycleTrackerView`<br>`Strand/Screens/SkinTempCardsView.swift` `CycleAwarenessCard` | Health page (cycle awareness on) | todo | – |
| Trends (Forge) | `StrandiOS/Forge/ForgeTrendsView.swift` `ForgeTrendsView` | `--demo-route trends` | todo | – |
| Trends (shipped) | `Strand/Screens/TrendsView.swift` `TrendsView` | `--demo-screen trends` | todo | – |
| Trends report sheet | `Strand/Screens/TrendsReportView.swift` `TrendsReportSheet`<br>`Strand/Screens/TrendsChangeSummary.swift` `TrendsChangeSummary` | Trends > Report | todo | – |
| Weight | `Strand/Screens/WeightDetailView.swift` `WeightDetailView` | `--demo-route weight` | todo | – |
| Weigh-in sheet | `Strand/Screens/WeightDetailView.swift` `WeightLogSheet`<br>`Strand/Screens/WeightTrackerSheets.swift` `WeightEventSheet`<br>`Strand/Screens/WeightTrackerSheets.swift` `WeightSettingsSheet` | `--demo-screen weighin` | todo | – |
| Body (measurements) | `Strand/Screens/BodyView.swift` `BodyView`<br>`Strand/Screens/BodyCaptureSheet.swift` `BodyCaptureSheet`<br>`Strand/Screens/BodyPhotosView.swift` `BodyPhotosView` | `--demo-route body`; `--demo-screen body` | todo | – |
| Body site history | `Strand/Screens/BodySiteDetailView.swift` `BodySiteDetailView` | `--demo-screen bodysite` | todo | – |
| Breathe | `Strand/Screens/BreathingView.swift` `BreathingView` | `--demo-route breathe` | todo | – |
| Live heart rate | `Strand/Screens/LiveView.swift` `LiveView`<br>`Strand/Screens/HRVSnapshotView.swift` `HRVSnapshotView` | `--demo-route live`; `--demo-screen live`; `--demo-live` | todo | – |
| Coupled (HR vs signal) | `Strand/Screens/CoupledView.swift` `CoupledView` | `--demo-route tab-coupled` | todo | – |
| Insights (What works) | `Strand/Screens/InsightsView.swift` `InsightsView`<br>`Strand/Screens/InsightsHubView.swift` `InsightsHubView` | `--demo-route insights`; `--demo-screen insights` | todo | – |
| Health alert banner and skin temperature cards | `Strand/Screens/HealthAlertBanner.swift` `HealthAlertBanner`<br>`Strand/Screens/SkinTempCardsView.swift` `HeadsUpCard`<br>`Strand/Screens/SkinTempCardsView.swift` `BodyClockCard` | Today / Health | todo | – |
| More categories (Analysis, Health & Body, Tools) | `StrandiOS/App/RootTabView.swift` `MoreCategoryView` | `--demo-route category-analysis\|category-healthbody\|category-tools`; `--demo-screen moreanalysis\|morehealth\|moretools` | todo | – |

## Journal and check-ins

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Journal (Forge) | `StrandiOS/Forge/ForgeJournalView.swift` `ForgeJournalView` | `--demo-route journal`; Today > Add entry > Journal | revised | – |
| Journal day card, entries, catalog, own entry, tidy-up | `Strand/Screens/Journal/JournalDayCard.swift` `JournalDayCard`<br>`Strand/Screens/Journal/JournalSheets.swift` `JournalCatalogSheet`<br>`Strand/Screens/Journal/JournalSheets.swift` `JournalOwnEntrySheet`<br>`Strand/Screens/Journal/JournalSheets.swift` `JournalTidyUpSheet`<br>`Strand/Screens/Journal/JournalSheets.swift` `JournalEntryEditor`<br>`Strand/Screens/Journal/JournalSheets.swift` `JournalWordingsSheet`<br>`Strand/Screens/Journal/JournalSheets.swift` `JournalStackEditor` | Journal page | todo | – |
| Journal effects section | `Strand/Screens/Journal/JournalEffectsSection.swift` `JournalEffectsSection` | Journal page | todo | – |
| Journal style components | `Strand/Screens/Journal/JournalStyle.swift` `JournalCard`<br>`Strand/Screens/JournalForgeParts.swift` `JournalDayRing`<br>`Strand/Screens/JournalForgeParts.swift` `JournalWeekStrip` | Journal page | todo | – |
| Last night (morning journal sheet) | `Strand/Screens/Journal/JournalMorningSheet.swift` `JournalMorningSheet` | `--demo-route journal-morning` | todo | – |
| Yesterday check sheet | `Strand/Screens/YesterdayCheckSheetHost.swift` `YesterdayCheckSheet` | Notification tap / Today morning | todo | – |
| Journal reminder card and row | `Strand/Screens/JournalReminderCard.swift` `JournalReminderCard`<br>`Strand/Screens/JournalReminderRow.swift` `JournalReminderRow` | Journal page; Settings > Notifications | todo | – |
| Log sheet | `StrandiOS/Forge/ForgeLogSheet.swift` `ForgeLogSheet` | `--demo-route log`; Today > Add entry | revised | – |
| Activity status sheet (active, sick, injured, break) | `StrandiOS/Forge/ForgeActivityStatus.swift` `ActivityStatusQuickSheet`<br>`Strand/Screens/ActivityStatusSheet+Shared.swift` `SharedActivityStatusSheet` | Log sheet > Status | todo | – |
| Activity suggestions (detected activity prompts) | `Strand/Screens/ActivitySuggestionViews.swift` `ActivitySuggestionPrompt`<br>`Strand/Screens/ActivitySuggestionViews.swift` `ActivitySuggestionListSheet` | Notification tap | todo | – |
| Goals overview | `Strand/Screens/Goals/GoalsOverviewView.swift` `GoalsOverviewView`<br>`Strand/Screens/Goals/GoalsOverviewView.swift` `GoalsOverviewScreen` | `--demo-route goals`; `--demo-route tab-goals` | todo | – |
| Goal journey | `Strand/Screens/Goals/GoalsOverviewView.swift` `CoachGoalJourneyScreen`<br>`Strand/Screens/CoachGoalJourneyView.swift` `CoachGoalJourneyView`<br>`Strand/Screens/JourneyView.swift` `JourneyView` | `--demo-route journey`; `--demo-route more-goaljourney` | todo | – |
| Goal pages (period detail, long-term page, archive, review, settings) | `Strand/Screens/Goals/PeriodGoalDetailView.swift` `PeriodGoalDetailView`<br>`Strand/Screens/Goals/LongTermGoalPage.swift` `LongTermGoalPage`<br>`Strand/Screens/Goals/GoalsSupportViews.swift` `GoalsArchiveView`<br>`Strand/Screens/Goals/GoalsSupportViews.swift` `GoalsReviewScreen`<br>`Strand/Screens/Goals/GoalsSupportViews.swift` `GoalsSettingsView`<br>`Strand/Screens/Goals/GoalsSupportViews.swift` `PeriodGoalsListView` | Goals overview | todo | – |
| Goal setup (period, long-term, guided, start packs) | `Strand/Screens/Goals/PeriodGoalSetupView.swift` `PeriodGoalSetupView`<br>`Strand/Screens/Goals/PeriodGoalSetupView.swift` `GuidedPeriodGoalSetup`<br>`Strand/Screens/Goals/LongTermGoalSetupView.swift` `LongTermGoalSetupView`<br>`Strand/Screens/Goals/LongTermStartPacks.swift` `LongTermStartPackSheet` | `--demo-screen longtermsetup` | todo | – |
| Goal badges | `Strand/Screens/Goals/MyGoalsComponents.swift` `GoalBadgesView`<br>`Strand/Screens/Goals/MyGoalsComponents.swift` `BadgesCard` | You > Badges (`ForgeYouRoute.badges`) | todo | – |
| Goal editors and sheets | `Strand/Screens/CoachGoalView.swift` `CoachGoalEditorView`<br>`Strand/Screens/GoalActionsView.swift` `GoalActionEditorView`<br>`Strand/Screens/MilestoneEditorSheet.swift` `MilestoneEditorSheet`<br>`Strand/Screens/Goals/MyGoalsComponents.swift` `DailyGoalSheet`<br>`Strand/Screens/Goals/GoalsSupportViews.swift` `GoalsIntroSheet` | Goals | todo | – |
| Goal rows and board | `Strand/Screens/Goals/GoalsBoard.swift` `GoalsWeekHero`<br>`Strand/Screens/Goals/GoalRows.swift` `PeriodGoalCard`<br>`StrandiOS/Forge/ForgeGoalRows.swift` `ForgeGoalRingRow`<br>`StrandiOS/Forge/ForgeGoalRows.swift` `ForgeDailyGoalsHead` | Goals / Today | todo | – |

## AI Coach (chat, letters, memory, settings)

The coach has no tab: it is a sheet over Today (`--demo-tab coach`).

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Coach chat | `Strand/Screens/CoachView.swift` `CoachView`<br>`Strand/Screens/CoachChatParts.swift` `CoachChatHero`<br>`Strand/Screens/CoachChatParts.swift` `CoachComposerChip`<br>`Strand/Screens/CoachChatParts.swift` `CoachStartCards` | `--demo-tab coach`; `--demo-route more-coach` | todo | – |
| Coach launcher sheet | `Strand/Screens/CoachLauncherSheet.swift` `CoachLauncherSheet` | Today > coach button | todo | – |
| Coach entry controls (button, unseen dot, today row, floating button) | `StrandiOS/Forge/ForgeCoachButton.swift` `ForgeCoachButton`<br>`StrandiOS/Forge/ForgeCoachUnseenDot.swift` `ForgeCoachUnseenDot`<br>`Strand/Screens/CoachEntry.swift` `CoachTodayRow`<br>`Strand/Screens/CoachEntry.swift` `CoachFloatingButton`<br>`Strand/Screens/DashboardCoachCard.swift` `DashboardCoachCard` | Today | todo | – |
| Coach letter (full screen) | `Strand/Screens/CoachLetterView.swift` `CoachLetterView` | Updates inbox > a letter; launch pop-up | todo | – |
| Coach history | `Strand/Screens/CoachHistoryView.swift` `CoachHistoryView` | Coach > history | todo | – |
| Coach plan, swap, time, reschedule | `Strand/Screens/CoachPlanView.swift` `CoachPlanView`<br>`Strand/Screens/CoachPlanView.swift` `PlanSwapSheet`<br>`Strand/Screens/CoachPlanView.swift` `PlanTimeSheet`<br>`Strand/Screens/CoachPlanView.swift` `PlanRescheduleSheet` | Coach > plan | todo | – |
| Coach info and first use | `Strand/Screens/CoachInfoView.swift` `CoachInfoView`<br>`Strand/Screens/CoachInfoView.swift` `CoachFirstUseSheet` | Coach settings > info; first launch | todo | – |
| Coach identity editor and avatar | `Strand/Screens/CoachIdentityEditor.swift` `CoachIdentityEditor`<br>`Strand/Screens/CoachAvatarView.swift` `CoachAvatarView` | Coach settings | todo | – |
| Coach goal onboarding and setup review | `Strand/Screens/CoachGoalOnboardingFlow.swift` `CoachGoalOnboardingFlow`<br>`Strand/Screens/CoachGoalSetupReviewView.swift` `CoachGoalSetupReviewView` | Goals > coach setup | todo | – |
| Coach settings (provider, model, memory, chat cards) | `Strand/Screens/CoachSettingsView.swift` `CoachSettingsView`<br>`Strand/Screens/CoachSettingsChatCards.swift` `CoachChatSettingsCards`<br>`Strand/Screens/ModelSearchSheet.swift` `ModelSearchSheet` | `--demo-route page-coach`; `--demo-route more-coachsettings` | todo | – |
| Coach memory model download row | `StrandiOS/AI/CoachMemoryModelRow.swift` `CoachMemoryModelRow` | Coach settings > Memory | todo | – |
| Coach chart / card artifacts in chat | `Strand/Forge/ForgeCoachNotes.swift` `ForgeCoachNotes` | Coach chat replies | todo | – |
| Weekly report (Forge) | `StrandiOS/Forge/ForgeWeeklyReportView.swift` `ForgeWeeklyReportView` | `--demo-route weekly` | todo | – |
| Weekly digest (shipped) | `Strand/Screens/WeeklyDigestView.swift` `WeeklyDigestView`<br>`Strand/Screens/WeeklyDigestView.swift` `WeeklyDigestCard` | More > Analysis | todo | – |

## You / Profile

Opened from the profile photo in any Forge header (sheet over the tab bar).

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| You page | `StrandiOS/Forge/ForgeYouView.swift` `ForgeYouView`<br>`StrandiOS/Forge/ForgeYouView.swift` `ForgeYouFeatureTile` | Settings > You or `--demo-route you` | revised | – |
| Profile settings (body, heart rate, fitness) | `Strand/Screens/SettingsView.swift` `SettingsView`<br>`Strand/Screens/ProfileAvatarView.swift` `ProfileAvatarView` | `--demo-route page-profile`; `--demo-route more-profile` | todo | – |
| Body measurements subpage | `Strand/Screens/BodyView.swift` `BodyView` | `--demo-route sub-bodymeasurements` | todo | – |
| Project hub (plan, problems, wishes) | `Strand/Screens/ProjectPages.swift` `ProjectHubView`<br>`Strand/Screens/ProjectPages.swift` `ProjectProblemsView`<br>`Strand/Screens/ProjectPages.swift` `ProjectWishesView`<br>`Strand/Screens/RoadmapView.swift` `RoadmapView` | `--demo-screen project`; `--demo-route page-roadmap` | todo | – |
| Report a problem, my reports, thread | `Strand/Screens/ProjectReportViews.swift` `ReportProblemView`<br>`Strand/Screens/ProjectReportViews.swift` `MyReportsSection`<br>`Strand/Screens/ProjectReportViews.swift` `ProjectThreadView` | Project hub | todo | – |
| Your data | `Strand/Screens/YourDataView.swift` `YourDataView` | You / Settings > Data | todo | – |
| Acknowledgements | `Strand/Screens/AcknowledgementsView.swift` `AcknowledgementsView` | Settings > About | todo | – |

## Devices, strap, battery

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Devices | `Strand/Screens/DevicesView.swift` `DevicesView` | `--demo-route devices`; `--demo-screen devices` | revised | – |
| Device cards catalog | `Strand/Screens/DevicesView.swift` `DeviceCardCatalog` | `--demo-screen devicescatalog` | todo | – |
| Add a device (wizard) | `Strand/Screens/AddDeviceWizard.swift` `AddDeviceWizard` | `--demo-screen addwizard`; Devices > Add | revised | – |
| Oura onboarding | `Strand/Screens/AddDeviceWizard.swift` `AddDeviceWizard` | `--demo-screen ouraonboarding` | todo | – |
| Oura device card | `Strand/Screens/DevicesView.swift` `OuraDeviceDemoScreen` | `--demo-screen ouradevice` | todo | – |
| Bond refused | `Strand/Screens/DevicesView.swift` `BondRefusedDemoScreen` | `--demo-screen bondrefused` | todo | – |
| Strap battery | `Strand/Screens/BatteryDetailView.swift` `BatteryDetailView`<br>`Strand/Screens/StrapBatteryStatusReader.swift` `StrapBatteryPill` | `--demo-route tab-battery`; `--demo-charging` | revised | – |
| Strap settings (Forge page) | `StrandiOS/Forge/ForgeSettingsHubs.swift` `ForgeStrapSettingsView` | `--demo-route settings-strap`; `--demo-route page-strap`; `--demo-screen forgestrap` | revised | – |
| Devices and data sources (Forge page) | `StrandiOS/Forge/ForgeSettingsHubs.swift` `ForgeDevicesSourcesView` | `--demo-route settings-devices`; `--demo-screen forgesources` | revised | – |
| Heart rate sharing | `Strand/Screens/HeartRateSharingView.swift` `HeartRateSharingView` | `--demo-route sub-heartratesharing` | todo | – |
| Xiaomi band | `Strand/Screens/XiaomiBandView.swift` `XiaomiBandView` | `--demo-route miband` | todo | – |
| Strap tap hint / choice card | `Strand/Screens/StrapTapHint.swift` `StrapTapHint`<br>`Strand/Screens/StrapChoiceCard.swift` `StrapChoiceCard` | Devices | todo | – |
| Power saving (Battery & Recording) | `Strand/Screens/PowerSavingView.swift` `PowerSavingView`<br>`Strand/Screens/ContinuousHrvSettingsCard.swift` `ContinuousHrvSettingsCard` | `--demo-route powersaving`; `--demo-route page-batteryrecording` | todo | – |
| Strap actions (double-tap, buzzes) | `Strand/Screens/AutomationsView.swift` `AutomationsView` | `--demo-route page-strapactions` | todo | – |
| Raw data collector and donation | `Strand/Screens/RawDataCollectorView.swift` `RawDataCollectorView`<br>`Strand/Screens/RawDonationView.swift` `RawDonationView` | Settings > Lab / Help | todo | – |
| Data sources | `Strand/Screens/DataSourcesView.swift` `DataSourcesView` | `--demo-route datasources`; `--demo-route sub-datasources` | todo | – |
| Apple Health | `Strand/Screens/AppleHealthView.swift` `AppleHealthView`<br>`Strand/Screens/AppleHealthWriteSwitches.swift` `AppleHealthWriteSwitches` | `--demo-route applehealth`; `--demo-route sub-applehealth` | todo | – |
| Apple Watch data (about, setup) | `Strand/Screens/AppleWatchAboutView.swift` `AppleWatchAboutView`<br>`Strand/Screens/AppleWatchSetupView.swift` `AppleWatchSetupView` | `--demo-route sub-applewatch` | todo | – |

## Settings (hub, pages, subpages)

Hub = Forge Settings inside the You sheet. Pages are `SettingsPage` cases (Strand/Screens/SettingsSearchCatalog.swift) routed by `SettingsPageDestination`; `--demo-route page-<name lowercased>` opens one, `--demo-screen settings-<name lowercased>` renders one full-bleed.

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Settings hub (Forge) | `StrandiOS/Forge/ForgeSettingsView.swift` `ForgeSettingsView`<br>`StrandiOS/Forge/ForgeSettingsView.swift` `ForgeHubRowLabel` | Gear on any tab or `--demo-route settings-hub` | revised | – |
| Settings (classic hub, every setting) | `Strand/Screens/SettingsView.swift` `SettingsView`<br>`Strand/Screens/SettingsHubView.swift` `SettingsHubView` | `--demo-route more-settings`; `--demo-screen settings` | todo | – |
| Settings search | `Strand/Screens/SettingsSearchCatalog.swift` `SettingsSearchEntry` | `--demo-route more-settingssearch` | todo | – |
| All screens (More index with search) | `StrandiOS/App/RootTabView.swift` `MoreRow`<br>`StrandiOS/App/RootTabView.swift` `MoreCategoryView` | `--demo-route allfeatures` | todo | – |
| Page: Project (roadmap) | `Strand/Screens/ProjectPages.swift` `ProjectHubView` | `--demo-route page-roadmap` | todo | – |
| Page: Profile | `Strand/Screens/SettingsView.swift` `SettingsPageDestination` | `--demo-route page-profile` | todo | – |
| Page: Goals | `Strand/Screens/Goals/GoalsSupportViews.swift` `GoalsSettingsView` | `--demo-route page-goals` | todo | – |
| Page: Strap | `StrandiOS/Forge/ForgeSettingsHubs.swift` `ForgeStrapSettingsView` | `--demo-route page-strap` | todo | – |
| Page: Battery & Recording | `Strand/Screens/PowerSavingView.swift` `PowerSavingView` | `--demo-route page-batteryrecording` | todo | – |
| Page: Strap Actions | `Strand/Screens/AutomationsView.swift` `AutomationsView` | `--demo-route page-strapactions` | todo | – |
| Page: Training | `Strand/Screens/SettingsView.swift` `SettingsPageDestination` | `--demo-route page-training`; `--demo-screen trainingsettings` | todo | – |
| Page: Today & Trends | `Strand/Screens/SettingsView.swift` `SettingsPageDestination` | `--demo-route page-todaytrends` | todo | – |
| Page: Notifications | `Strand/Screens/AutomationsView.swift` `AutomationsView` | `--demo-route page-notifications` | todo | – |
| Page: AI Coach | `Strand/Screens/CoachSettingsView.swift` `CoachSettingsView` | `--demo-route page-coach` | todo | – |
| Page: Siri & Shortcuts | `StrandiOS/App/SiriShortcutsSettingsView.swift` `SiriShortcutsSettingsView` | `--demo-route page-siri`; `--demo-route siri` | todo | – |
| Page: Language & Units | `Strand/Screens/SettingsView.swift` `SettingsPageDestination` | `--demo-route page-languageunits` | todo | – |
| Page: Appearance (theme, background, charts, motion) | `Strand/Screens/SettingsView.swift` `SettingsPageDestination`<br>`Strand/Screens/SettingsPreviews.swift` `SettingsPreviewTiles` | `--demo-route page-appearance` | todo | – |
| Page: Calculations | `Strand/Screens/SettingsView.swift` `SettingsPageDestination` | `--demo-route page-calculations` | todo | – |
| Page: Data & Backup | `Strand/Screens/SettingsView.swift` `SettingsPageDestination` | `--demo-route page-databackup` | todo | – |
| Page: Help & Diagnostics | `Strand/Screens/SettingsView.swift` `SettingsPageDestination`<br>`StrandiOS/Forge/ForgeHelpView.swift` `ForgeHelpView` | `--demo-route page-help` | todo | – |
| Page: Lab (experimental) | `Strand/Screens/SettingsView.swift` `SettingsPageDestination` | `--demo-route page-lab` | todo | – |
| Page: About | `Strand/Screens/SettingsView.swift` `SettingsPageDestination`<br>`Strand/Screens/WhatsNewView.swift` `WhatsNewView` | `--demo-route page-about` | todo | – |
| Subpage: Automatic backups | `Strand/Screens/BackupSyncView.swift` `BackupSyncView` | `--demo-route sub-backupsync`; `--demo-route backup` | todo | – |
| Subpage: Storage | `Strand/Screens/StorageView.swift` `StorageView` | `--demo-route sub-storage` | todo | – |
| Subpage: Test Centre | `Strand/Screens/TestCentreView.swift` `TestCentreView` | `--demo-route sub-testcentre`; `--demo-route testcentre` | todo | – |
| Subpage: NOOP limitations | `Strand/Screens/NoopLimitationsView.swift` `NoopLimitationsView` | `--demo-route sub-limitations`; `--demo-route limits` | todo | – |
| Subpage: Equipment | `Strand/Screens/SettingsView.swift` `SettingsView` | `--demo-route sub-equipment` | todo | – |
| Subpage: Exercise media | `Strand/Screens/TrainingExerciseLibraryView.swift` `ExerciseMediaManagementView` | `--demo-route sub-exercisemedia` | todo | – |
| Subpage: Shortcuts export | `StrandiOS/App/ShortcutExportSettingsView.swift` `ShortcutExportSettingsView` | `--demo-route sub-shortcuts`; `--demo-route shortcutsexport` | todo | – |
| Subpage: Dashboard layout editor (classic) | `Strand/Screens/DashboardExtraSectionsToggleList.swift` `DashboardLayoutEditor` | Settings > Today & Trends (macOS-first; `SettingsSubpage.dashboard`) | todo | – |
| Sheet: Scoring guide, How NOOP works, Diagnostics, Heart rate zones | `Strand/Screens/HowNoopWorksView.swift` `HowNoopWorksView`<br>`Strand/Screens/ScoringGuideView.swift` `ScoringGuideView`<br>`Strand/Screens/HRZoneEditorView.swift` `HRZoneEditorSheet` | Settings > Help / Training (`SettingsSheet`) | todo | – |
| How it works (guide) | `StrandiOS/Forge/ForgeHelpView.swift` `ForgeHelpView` | `--demo-route howitworks` | todo | – |
| Settings building blocks (rows, sections, lists) | `Strand/Screens/SettingsList.swift` `SettingsList`<br>`Strand/Screens/SettingsSection.swift` `SettingsSection`<br>`Strand/Screens/SettingsNavRow.swift` `SettingsNavRow`<br>`Strand/Screens/SettingsFormRow.swift` `FormRow`<br>`Strand/Screens/SettingsPageBanner.swift` `SettingsPageBanner` | Every Settings page | todo | – |
| Live notification settings card, workout feedback | `Strand/Screens/LiveNotificationSettingsCard.swift` `LiveNotificationSettingsCard` | Settings > Notifications / Training | todo | – |

## Onboarding and permissions

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Onboarding wizard (welcome, what, expectations, bluetooth, wear, scan, bonded, profile, priorities, tiles, import, backup, memory, notifications, appearance, done) | `Strand/Onboarding/OnboardingWizard.swift` `OnboardingWizard` | `--demo-screen onboarding` | revised | – |
| Onboarding ambience and package (tiles by priority) | `Strand/Onboarding/OnboardingAmbience.swift` `OnboardingAmbience`<br>`Strand/Onboarding/OnboardingPackage.swift` `OnboardingPackage` | Inside the wizard | todo | – |
| Terms gate | `Strand/App/TermsGateView.swift` `TermsGateView` | First launch without `--demo-seed` | todo | – |
| What is new | `Strand/Screens/WhatsNewView.swift` `WhatsNewView` | Launch after an update; Settings > About | todo | – |
| First-run connection card | `Strand/Screens/HealthView.swift` `FirstRunConnectionCard` | Health tab before any device | todo | – |
| Memory model download (coach memory) | `StrandiOS/AI/CoachMemoryModelDownload.swift` `CoachMemoryModelDownload` | Onboarding > memory; Coach settings | todo | – |

## Notifications, reminders, alarms, Siri

Mostly settings screens; the notifications themselves are system UI.

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Notifications page | `Strand/Screens/AutomationsView.swift` `AutomationsView` | `--demo-route page-notifications`; `--demo-route automations` | todo | – |
| Smart alarm | `Strand/Screens/SmartAlarmView.swift` `SmartAlarmView` | `--demo-route alarms` | todo | – |
| Siri shortcuts | `StrandiOS/App/SiriShortcutsSettingsView.swift` `SiriShortcutsSettingsView` | `--demo-route siri` | todo | – |
| Shortcuts export | `StrandiOS/App/ShortcutExportSettingsView.swift` `ShortcutExportSettingsView` | `--demo-route shortcutsexport` | todo | – |
| Food reminders | `StrandiOS/Forge/Food/FoodReminderInvite.swift` `FoodReminderInvite` | Nutrition tab | todo | – |
| Studio reminders | `StrandiOS/Forge/Studio/StudioRemindersSheet.swift` `StudioRemindersSheet` | Studio plan | todo | – |
| Fertile reminder toggles | `StrandiOS/Forge/ForgeCycleFertile.swift` `ForgeFertileReminderToggles` | Cycle page | todo | – |
| Quick action menu (centre sheet) | `StrandiOS/App/RootTabView.swift` `RootTabView` | Menu sheet (`QuickAction.menu`) | todo | – |

## Search, Help, Weekly report

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Search (Forge) | `StrandiOS/Forge/ForgeSearchView.swift` `ForgeSearchView`<br>`StrandiOS/Forge/ForgeSearchView.swift` `ForgeSearchButton` | `--demo-route search` | revised | – |
| Help topics and tour | `StrandiOS/Forge/ForgeHelpView.swift` `ForgeHelpView`<br>`StrandiOS/Forge/ForgeHelpView.swift` `ForgeHelpRow` | `--demo-route howitworks`; Settings > Help | todo | – |
| Weekly report | `StrandiOS/Forge/ForgeWeeklyReportView.swift` `ForgeWeeklyReportView` | `--demo-route weekly` | todo | – |
| Explainer sheet (info button) | `Strand/Forge/ForgeExplainerDrawings.swift` `ExplainerInfoButton` | Any info (i) button | todo | – |

## Widgets and Live Activities (StrandiOSWidgets)

WidgetKit extension; no launch arguments. Add from the Home Screen gallery in the simulator. The app also draws a Forge look in widgets (ForgeTodayWidget).

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| NOOP widget | `StrandiOSWidgets/NOOPWidget.swift` `NOOPWidget` | Home Screen gallery | todo | – |
| Forge Today widget | `StrandiOSWidgets/ForgeTodayWidget.swift` `ForgeTodayWidget` | Home Screen gallery (small, medium, large, accessory) | todo | – |
| NOOP Rings widget | `StrandiOSWidgets/NOOPRingsWidget.swift` `NOOPRingsWidget` | Home Screen gallery | todo | – |
| NOOP Energy widget | `StrandiOSWidgets/NOOPEnergyWidget.swift` `NOOPEnergyWidget` | Home Screen gallery | todo | – |
| NOOP Nutrition widget | `StrandiOSWidgets/NOOPFoodWidget.swift` `NOOPFoodWidget` | Home Screen gallery | todo | – |
| Heart Rate widget | `StrandiOSWidgets/HeartRateWidget.swift` `HeartRateWidget` | Home Screen gallery | todo | – |
| Stress widget | `StrandiOSWidgets/StressWidget.swift` `StressWidget` | Home Screen gallery | todo | – |
| Coach Brief widget | `StrandiOSWidgets/CoachBriefWidget.swift` `CoachBriefWidget` | Home Screen gallery | todo | – |
| NOOP Goals widget | `StrandiOSWidgets/NOOPGoalWidget.swift` `NOOPGoalWidget` | Home Screen gallery | todo | – |
| Sleep widget | `StrandiOSWidgets/Fitness/SleepWidget.swift` `NOOPSleepWidget` | Home Screen gallery | todo | – |
| HRV and Resting HR widgets | `StrandiOSWidgets/Fitness/TrendMetricWidgetView.swift` `NOOPHrvWidget`<br>`StrandiOSWidgets/Fitness/TrendMetricWidgetView.swift` `NOOPRestingHrWidget` | Home Screen gallery | todo | – |
| Charge week and Effort week widgets | `StrandiOSWidgets/Fitness/WeekBarsWidgetView.swift` `NOOPChargeWeekWidget`<br>`StrandiOSWidgets/Fitness/WeekBarsWidgetView.swift` `NOOPEffortWeekWidget` | Home Screen gallery | todo | – |
| Steps widget | `StrandiOSWidgets/Fitness/StepsWidget.swift` `NOOPStepsWidget` | Home Screen gallery | todo | – |
| Weight widget | `StrandiOSWidgets/Fitness/WeightWidget.swift` `NOOPWeightWidget` | Home Screen gallery | todo | – |
| Training week (workouts) widget | `StrandiOSWidgets/Fitness/WorkoutsWidget.swift` `NOOPWorkoutsWidget` | Home Screen gallery | todo | – |
| Consistency widget | `StrandiOSWidgets/Fitness/ConsistencyWidget.swift` `NOOPConsistencyWidget` | Home Screen gallery | todo | – |
| Vitals widget | `StrandiOSWidgets/Fitness/VitalsWidget.swift` `NOOPVitalsWidget` | Home Screen gallery | todo | – |
| Weight tracker widgets (trend, month, figures, on a date) | `StrandiOSWidgets/WeightTrackerWidgets.swift` `NOOPWeightTrendWidget`<br>`StrandiOSWidgets/WeightTrackerWidgets.swift` `NOOPWeightMonthWidget`<br>`StrandiOSWidgets/WeightTrackerWidgets.swift` `NOOPWeightFiguresWidget`<br>`StrandiOSWidgets/WeightTrackerWidgets.swift` `NOOPWeightEventWidget` | Home Screen gallery | todo | – |
| Widget chart and chrome parts | `StrandiOSWidgets/Fitness/WidgetBarChart.swift` `WidgetBarChart`<br>`StrandiOSWidgets/Fitness/WidgetLineChart.swift` `WidgetLineChart`<br>`StrandiOSWidgets/Fitness/WidgetHeatGrid.swift` `WidgetHeatGrid`<br>`StrandiOSWidgets/Fitness/WidgetRangeBar.swift` `WidgetRangeBar`<br>`StrandiOSWidgets/Fitness/WidgetStageBar.swift` `WidgetStageBar`<br>`StrandiOSWidgets/Fitness/FitnessWidgetHeader.swift` `FitnessWidgetHeader`<br>`StrandiOSWidgets/Fitness/FitnessHero.swift` `FitnessHero`<br>`StrandiOSWidgets/Fitness/FitnessNoData.swift` `FitnessNoData`<br>`StrandiOSWidgets/Fitness/FitnessFootnote.swift` `FitnessFootnote`<br>`StrandiOSWidgets/WidgetGoalGlyph.swift` `WidgetGoalGlyph` | Used inside the widgets above | todo | – |
| Live Activity: workout (lock screen, Dynamic Island) | `StrandiOSWidgets/NOOPLiveActivity.swift` `NOOPLiveActivity`<br>`StrandiOSWidgets/WorkoutActivityControls.swift` `WorkoutActivityControls` | Start a live workout | todo | – |
| Live Activity: strength session | `StrandiOSWidgets/LiftLiveActivity.swift` `LiftLiveActivity`<br>`StrandiOSWidgets/WorkoutActivityControls.swift` `StrengthActivityControls` | Start a strength workout | todo | – |
| Live Activity: strap sync | `StrandiOSWidgets/SyncLiveActivity.swift` `SyncLiveActivity` | `--demo-sync` or a real strap sync | todo | – |

## Shared sheets, editors, pickers, dialogs

Cross-screen presentations not owned by one tab.

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Quick action menu sheet | `StrandiOS/App/RootTabView.swift` `QuickActionSheet` | Menu sheet over any tab | todo | – |
| Devices sheet and v5 pillar sheets | `StrandiOS/App/RootTabView.swift` `RootTabView` | Live > Manage devices; pillar deep links | todo | – |
| Selection sheet picker | `Strand/Screens/SelectionSheetPicker.swift` `SelectionSheetPicker` | Settings rows with many choices | todo | – |
| Marker editor | `Strand/Screens/MarkerEditorView.swift` `MarkerEditorView` | Raw data collector | todo | – |
| Photo capture | `Strand/Screens/PhotoCaptureView.swift` `PhotoCaptureView` | Body photos / coach photo | todo | – |
| Interval and phase editors | `Strand/Screens/WorkoutPhaseEditorRow.swift` `WorkoutPhaseEditorRow`<br>`Strand/Screens/WorkoutSpanPicker.swift` `WorkoutSpanPicker` | Interval templates | todo | – |
| Session RPE card | `Strand/Screens/SessionRPECard.swift` `SessionRPECard` | After a workout | todo | – |
| Coach passage picker / voice recording strip | `Strand/Screens/CoachChatParts.swift` `CoachPassagePicker`<br>`Strand/Screens/CoachChatParts.swift` `CoachRecordingStrip` | Coach chat | todo | – |
| Coach chart sheet | `Strand/Screens/CoachChatParts.swift` `CoachStartCards` | Coach chat | todo | – |
| Document picker and export (system) | `Strand/Forge/ForgeSharedKit.swift` `ForgeActionRow` | Backups, exports | todo | – |
| Live session (guardian) full-screen cover | `Strand/Liquid/LiveSessionView.swift` `LiveSessionView`<br>`Strand/Liquid/LiveSessionView.swift` `LiveSessionSummarySheet` | Quick action menu > Live session | todo | – |
| Delete / confirm dialogs (confirmationDialog, alert) | `Strand/Screens/SettingsView.swift` `SettingsView` | Used across 80+ call sites (see presentation audit below) | todo | – |

## System states (loading, empty, error, offline)

Components, not screens; redesign these once and they apply everywhere.

| Screen | Primary file(s) (struct) | How to open | Design status | Verified |
|---|---|---|---|---|
| Screen scaffold: ComingSoon, SyncingHistoryNote, DataPendingNote | `Strand/Screens/ScreenScaffold.swift` `ComingSoon`<br>`Strand/Screens/ScreenScaffold.swift` `SyncingHistoryNote`<br>`Strand/Screens/ScreenScaffold.swift` `DataPendingNote` | Any page with no data | todo | – |
| Forge tile empty state | `StrandiOS/Forge/ForgeTileKit.swift` `ForgeTileEmpty` | Tiles with no data | todo | – |
| Forge state chip | `StrandiOS/Forge/ForgeTileKit.swift` `ForgeStateChip` | Tiles | todo | – |
| Analysis update banner (re-analysing) | `Strand/Screens/AnalysisUpdateBanner.swift` `AnalysisUpdateBanner` | `--demo-analysis-banner` | todo | – |
| Food empty meals | `StrandiOS/Forge/Food/FoodEmptyMealsCard.swift` `FoodEmptyMealsCard` | Nutrition, empty day | todo | – |
| Widget no-data and app-group notice | `StrandiOSWidgets/Fitness/FitnessNoData.swift` `FitnessNoData`<br>`StrandiOSWidgets/WidgetGroupNotice.swift` `AppGroupNotice` | Widgets without data | todo | – |
| Health alert banner | `Strand/Screens/HealthAlertBanner.swift` `HealthAlertBanner` | Today when an alert is active | todo | – |
| Card kinds (quiet, tinted state rim) | `StrandiOS/App/StrandiOSApp.swift` `CardKindsDemoScreen` | `--demo-screen cardkinds` | todo | – |
| Wearable connection state card | `Strand/Screens/HealthView.swift` `WearableConnectionStateCard` | Health with no device | todo | – |
| Bond refused (pairing failure) | `Strand/Screens/DevicesView.swift` `BondRefusedDemoScreen` | `--demo-screen bondrefused` | todo | – |

## Presentation audit (call sites in iOS-compiled Swift under Strand/ and StrandiOS/)

Counted with grep, approximate (includes classic and shared files). `.sheet(` 304, `.alert(` 61, `.confirmationDialog(` 56, `.fullScreenCover(` 15, `.popover(` 6, `NavigationLink(` 191, `navigationDestination(` 20. Densest files: `Strand/Screens/TrainingHubView.swift` (32 presentations), `Strand/Screens/DevicesView.swift` (22), `Strand/Screens/TodayView.swift` (15), `StrandiOS/Forge/ForgeTrainingFlagship.swift` (13), `StrandiOS/Forge/Food/ForgeFoodView.swift` (12), `Strand/Screens/CoachSettingsView.swift` (12), `Strand/Liquid/LiquidTodayView.swift` (12), `Strand/Screens/SettingsView.swift` (11), `Strand/Screens/Journal/JournalSheets.swift` (11). Full-screen covers: live workout session (`Strand/App/ActiveSessionPresentation.swift`), live session guardian (`Strand/Liquid/LiveSessionView.swift`), coach letter (`StrandiOS/App/RootTabView.swift`), strength muscle map, camera (coach, body photos). Sheet hosts in `RootTabView`: quick action item sheet, devices, morning journal, You (`showAllFeatures`), pillar sheet; app-level: What's New (`StrandiOSApp.swift`).

## pages.json cross-reference (139 registered pages)

Every id below has a row above (matched by its `ios.launch` key or alias). All are `ios.status: opens` in `docs/fork/pages.json`.

| Page id | Title | iOS launch key |
|---|---|---|
| tab:today | Today | `tab:today` |
| tab:health | Health | `tab:health` |
| tab:training | Training | `tab:training` |
| tab:sleep | Sleep | `tab:sleep` |
| tab:nutrition | Nutrition | `tab:nutrition` |
| tab:coach | Coach sheet | `tab:coach` |
| you | You (behind the profile photo) | `route:you` |
| settings-hub | Settings | `route:settings-hub` |
| allfeatures | All screens (More index with search) | `route:allfeatures` |
| settings-strap | Strap (grouped page) | `route:settings-strap` |
| settings-devices | Devices and data sources | `route:settings-devices` |
| settings-scores | How your scores work | `route:settings-scores` |
| page-roadmap | Project | `route:page-roadmap` |
| page-profile | Profile | `route:page-profile` |
| page-goals | Goals settings | `route:page-goals` |
| page-strap | Strap settings | `route:page-strap` |
| page-batteryrecording | Battery & Recording | `route:page-batteryrecording` |
| page-strapactions | Strap Actions | `route:page-strapactions` |
| page-training | Training settings | `route:page-training` |
| page-todaytrends | Today & Trends | `route:page-todaytrends` |
| page-notifications | Notifications | `route:page-notifications` |
| page-coach | AI Coach settings | `route:page-coach` |
| page-siri | Siri & Shortcuts | `route:page-siri` |
| page-languageunits | Language & Units | `route:page-languageunits` |
| page-appearance | Appearance | `route:page-appearance` |
| page-calculations | Calculations | `route:page-calculations` |
| page-databackup | Data & Backup | `route:page-databackup` |
| page-help | Help & Diagnostics | `route:page-help` |
| page-lab | Lab | `route:page-lab` |
| page-about | About | `route:page-about` |
| sub-backupsync | Automatic backups | `route:sub-backupsync` |
| sub-storage | Storage | `route:sub-storage` |
| sub-applehealth | Apple Health | `route:sub-applehealth` |
| sub-datasources | Data sources | `route:sub-datasources` |
| sub-testcentre | Test Centre | `route:sub-testcentre` |
| sub-limitations | NOOP limitations | `route:sub-limitations` |
| sub-heartratesharing | Heart rate sharing | `route:sub-heartratesharing` |
| sub-equipment | Equipment | `route:sub-equipment` |
| sub-exercisemedia | Exercise media | `route:sub-exercisemedia` |
| sub-bodymeasurements | Body measurements | `route:sub-bodymeasurements` |
| sub-applewatch | Apple Watch data | `route:sub-applewatch` |
| sub-shortcuts | Shortcuts export | `route:sub-shortcuts` |
| devices | Devices | `route:devices` |
| howitworks | How it works (guide) | `route:howitworks` |
| classic-settings | Settings (classic, every setting) | `route:more-settings` |
| siri | Siri shortcuts | `route:siri` |
| powersaving | Power saving | `route:powersaving` |
| automations | Automations | `route:automations` |
| miband | Xiaomi band | `route:miband` |
| charge | Charge detail | `route:charge` |
| forge-effort | Effort detail | `route:forge-effort` |
| forge-rest | Rest detail | `route:forge-rest` |
| intelligence | Your scoring model | `route:intelligence` |
| fullday | Full-day heart rate | `route:fullday` |
| tab-battery | Strap battery | `route:tab-battery` |
| search | Search | `route:search` |
| log | Log sheet | `route:log` |
| weekly | Weekly report | `route:weekly` |
| momentum | Momentum | `route:momentum` |
| insights | What works | `route:insights` |
| journal | Journal | `route:journal` |
| journal-morning | Last night (morning journal) | `route:journal-morning` |
| goals | Goals | `route:goals` |
| journey | Goal journey | `route:journey` |
| explore | Explore metrics | `route:explore` |
| compare | Compare | `route:compare` |
| fused | Values by source | `route:fused` |
| metric-hrv | HRV detail | `route:metric-hrv` |
| metric-recovery | Charge metric detail | `route:metric-recovery` |
| metric-steps | Steps detail | `route:metric-steps` |
| health | Health (full page) | `route:tab-health` |
| focus-fitness | Health focus: Fitness | `route:focus-fitness` |
| focus-sleep | Health focus: Sleep | `route:focus-sleep` |
| focus-vitals | Health focus: Heart and vitals | `route:focus-vitals` |
| focus-body | Health focus: Body and nutrition | `route:focus-body` |
| focus-mind | Health focus: Mind and stress | `route:focus-mind` |
| focus-more | Health focus: More | `route:focus-more` |
| stress | Stress | `route:stress` |
| ecg | ECG | `route:ecg` |
| labbook | Health records | `route:labbook` |
| rhythm | Heart rhythm | `route:rhythm` |
| rhythmage | Rhythm age | `route:rhythmage` |
| ageless | AgeLess (shipped page) | `route:ageless` |
| forgeageless | AgeLess | `route:forgeageless` |
| forgecycle | Cycle | `route:forgecycle` |
| trends | Trends | `route:trends` |
| weight | Weight | `route:weight` |
| body | Body | `route:body` |
| food | Food log | `route:food` |
| forgefoodadd | Add food | `route:forgefoodadd` |
| energy | Energy | `route:energy` |
| energyplan | Energy plan | `route:energyplan` |
| hydration | Hydration | `route:hydration` |
| plan | Training hub (shipped page) | `route:plan` |
| workouts | Workouts (shipped page) | `route:workouts` |
| forgeworkouts | Workouts | `route:forgeworkouts` |
| strength | Strength (shipped page) | `route:strength` |
| forgestrength | Strength | `route:forgestrength` |
| muscles | Muscles | `route:muscles` |
| cardio | Cardio | `route:cardio` |
| trainingload | Training load | `route:trainingload` |
| fitnessprogress | Fitness & progress | `route:fitnessprogress` |
| weekplan | Week plan | `route:weekplan` |
| live | Live | `route:live` |
| breathe | Breathe | `route:breathe` |
| alarms | Alarms | `route:alarms` |
| category-analysis | More: Analysis | `route:category-analysis` |
| category-healthbody | More: Health & Body | `route:category-healthbody` |
| category-tools | More: Tools | `route:category-tools` |
| more-coach | Coach (full page) | `route:more-coach` |
| more-coachsettings | Coach settings (shipped page) | `route:more-coachsettings` |
| tab-coupled | Coupled | `route:tab-coupled` |
| tab-sleep | Sleep (shipped page) | `route:tab-sleep` |
| screen:today | Today, classic style | `screen:today` |
| screen:liquidtoday | Today, liquid style | `screen:liquidtoday` |
| screen:trendsdashboard | Today, trends dashboard style | `screen:trendsdashboard` |
| screen:overviewdashboard | Today, overview dashboard style | `screen:overviewdashboard` |
| screen:trends | Trends (shipped page) | `screen:trends` |
| screen:startworkout | Start a workout | `screen:startworkout` |
| screen:addworkout | Add a past workout | `screen:addworkout` |
| screen:onboarding | Onboarding | `screen:onboarding` |
| screen:longtermsetup | Long-term goal setup | `screen:longtermsetup` |
| screen:weighin | Weigh-in sheet | `screen:weighin` |
| screen:library | Exercise library | `screen:library` |
| screen:traininghistory | Training history | `screen:traininghistory` |
| screen:project | Project hub | `screen:project` |
| screen:addwizard | Add a device | `screen:addwizard` |
| screen:strengthdetails | Strength details | `screen:strengthdetails` |
| screen:strengthsession | Strength session | `screen:strengthsession` |
| screen:bodysite | Body site history | `screen:bodysite` |
| screen:chargebreakdown | Charge breakdown | `screen:chargebreakdown` |
| screen:explainers | Explainer figures | `screen:explainers` |
| screen:devicescatalog | Device cards | `screen:devicescatalog` |
| screen:fitnessage | Fitness age | `screen:fitnessage` |
| screen:vitality | Vitality | `screen:vitality` |
| screen:ouraonboarding | Oura onboarding | `screen:ouraonboarding` |
| screen:ouradevice | Oura device card | `screen:ouradevice` |
| screen:bondrefused | Bond refused | `screen:bondrefused` |
| screen:cardkinds | Card kinds | `screen:cardkinds` |

## Shared components used across many screens

Counts are call sites (the identifier followed by `(` or `{`, or `.name(` for modifiers) across `Strand/`, `StrandiOS/`, `StrandiOSShared/`, `StrandiOSWidgets/` and `Packages/StrandDesign/Sources`, counted with a script on 2026-12-14. `LiquidCard` does not exist in the code; `ForgeLargeHeader` has 7 call sites (one per Forge tab header plus pushed pages).

| # | Component | Kind | Uses | Defined in |
|---|---|---|---|---|
| 1 | `NoopCard` | view | 637 | `Packages/StrandDesign/Sources/StrandDesign/Components.swift` |
| 2 | `forgeCard` | modifier | 189 | `StrandiOS/Forge/ForgeTheme.swift` |
| 3 | `SectionHeader` | view | 149 | `Packages/StrandDesign/Sources/StrandDesign/Components.swift` |
| 4 | `NoopButton` | view | 121 | `Packages/StrandDesign/Sources/StrandDesign/NoopButton.swift` |
| 5 | `settingsCaption` | modifier | 110 | `Strand/Screens/SettingsSection.swift` |
| 6 | `ScreenScaffold` | view | 97 | `Strand/Screens/ScreenScaffold.swift` |
| 7 | `StatePill` | view | 86 | `Packages/StrandDesign/Sources/StrandDesign/StatePill.swift` |
| 8 | `StatTile` | view | 76 | `Packages/StrandDesign/Sources/StrandDesign/Components.swift` |
| 9 | `StrandCard` | view | 60 | `Packages/StrandDesign/Sources/StrandDesign/StrandCard.swift` |
| 10 | `NoopPanelSurface` | view | 54 | `Packages/StrandDesign/Sources/StrandDesign/NoopVisualStyle.swift` |
| 11 | `forgeListBackground` | modifier | 52 | `Strand/Screens/ScreenScaffold.swift` |
| 12 | `FormRow` | view | 51 | `Strand/Screens/SettingsFormRow.swift` |
| 13 | `ForgeRowDivider` | view | 40 | `StrandiOS/Forge/ForgeComponents.swift` |
| 14 | `SettingsSection` | view | 37 | `Strand/Screens/SettingsSection.swift` |
| 15 | `ForgeBackground` | view | 36 | `StrandiOS/Forge/ForgeTheme.swift` |
| 16 | `ForgeSectionTitle` | view | 35 | `StrandiOS/Forge/ForgeTheme.swift` |
| 17 | `SettingsRowStack` | view | 34 | `Strand/Screens/SettingsList.swift` |
| 18 | `ForgeListGroup` | view | 33 | `Strand/Forge/ForgeSharedKit.swift` |
| 19 | `SourceBadge` | view | 32 | `Packages/StrandDesign/Sources/StrandDesign/Components.swift` |
| 20 | `SegmentedPillControl` | view | 32 | `Packages/StrandDesign/Sources/StrandDesign/Components.swift` |
| 21 | `ForgeSectionHeading` | view | 30 | `Strand/Screens/ScreenScaffold.swift` |
| 22 | `ForgeGroup` | view | 30 | `StrandiOS/Forge/ForgeComponents.swift` |
| 23 | `pagePicture` | modifier | 29 | `Strand/Screens/ScreenScaffold.swift` |
| 24 | `legibleOnPhoto` | modifier | 28 | `Strand/Screens/ScreenScaffold.swift` |
| 25 | `TrendChart` | view | 28 | `Packages/StrandDesign/Sources/StrandDesign/TrendChart.swift` |

Other shared pieces worth tracking in the redesign: `ForgeChip` (27, `StrandiOS/Forge/ForgeTheme.swift`), `ForgeCardSurface` (25, same file), `ForgeRow` (23) and `ForgeSymbolTile` (15) in `StrandiOS/Forge/ForgeComponents.swift`, `forgeDetailBar` (21, `StrandiOS/Forge/ForgeScoreDetailViews.swift`), `noopCardKind` (14, `Packages/StrandDesign/Sources/StrandDesign/NoopCardChrome.swift`), `ForgeLargeHeader` (7, `StrandiOS/Forge/ForgeTheme.swift`), `ForgeTileEmpty` (12, `StrandiOS/Forge/ForgeTileKit.swift`), `ComingSoon` (27, `Strand/Screens/ScreenScaffold.swift`), `LiquidVessel` (26, `Strand/Liquid/LiquidPrimitives.swift`).

Token namespaces by reference count (the real redesign lever): `StrandPalette.` 8302, `StrandFont.` 4641, `NoopMetrics.` 2369, `ForgeColor.` 2159, `ForgeFont.` 564.
