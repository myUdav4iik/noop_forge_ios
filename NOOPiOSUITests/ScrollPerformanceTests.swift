import XCTest

/// Scrolling on the iPhone pages the redesign plan names (docs/fork/ios-redesign/IMPLEMENTATION_PLAN.md, phases 1–2):
/// how smoothly a fling scrolls, and whether a vertical swipe that starts on a dial, a tile or a chart scrolls the
/// page instead of being taken by that view's own gesture.
///
/// Opt-in, like ScreenCaptureTests: it runs only when `NOOP_SCROLL_PERF=1` reaches the runner, so pass
/// `TEST_RUNNER_NOOP_SCROLL_PERF=1` to xcodebuild (the command is in docs/fork/STATE.md). Each test starts cold with
/// `--demo-data` (the synthetic demo account, no personal data) and `--demo-heart` (its heart-rate curve, which the
/// Deep Timeline and the day's heart-rate tile draw) in English, so it belongs on a simulator or a test device.
///
/// On a wearer's own phone pass `TEST_RUNNER_NOOP_SCROLL_STORE=real` as well: then no seed argument reaches the app
/// (no `--demo-data`, `--demo-heart` or `--demo-widgets`), only the page to open and the language, so the test
/// reads the wearer's store and writes nothing to it. The long-board fling needs the demo board and skips, and the
/// tile check uses the wearer's own board and skips when it has no "Your day" tile.
///
/// The fling tests report XCTest's scrolling metric per page. A simulator reports only the scroll's duration; frame
/// rate and hitch time ratio come from a device. A Debug build is slower than what ships, so compare runs with each
/// other rather than with the 60 or 120 fps target.
/// The gesture tests fail when a swipe leaves the page where it was, opens the Today editor or zooms the chart.
final class ScrollPerformanceTests: XCTestCase {

    override func setUpWithError() throws {
        guard ProcessInfo.processInfo.environment["NOOP_SCROLL_PERF"] == "1" else {
            throw XCTSkip("Scroll checks are opt-in: pass TEST_RUNNER_NOOP_SCROLL_PERF=1 to xcodebuild.")
        }
        continueAfterFailure = false
    }

    // MARK: - Fling smoothness

    @MainActor func testFlingToday() throws {
        let app = launch(["--demo-tab", "today"])
        try measureFlings(in: app, backToTop: .tab("Today"))
    }

    /// The long dashboard: the demo board with every kind of tile (`--demo-widgets`, 22 tiles).
    @MainActor func testFlingTodayLongBoard() throws {
        try XCTSkipIf(usesRealStore, "The long board is the demo board; on the wearer's store it would replace theirs.")
        let app = launch(["--demo-widgets", "--demo-tab", "today"])
        try measureFlings(in: app, backToTop: .tab("Today"))
    }

    @MainActor func testFlingSleep() throws {
        let app = launch(["--demo-tab", "sleep"])
        try measureFlings(in: app, backToTop: .tab("Sleep"))
    }

    @MainActor func testFlingHealth() throws {
        let app = launch(["--demo-tab", "health"])
        try measureFlings(in: app, backToTop: .tab("Health"))
    }

    @MainActor func testFlingDeepTimeline() throws {
        let app = launch(["--demo-route", "fullday"])
        try measureFlings(in: app, backToTop: .swipeDown)
    }

    // MARK: - A swipe that starts on a control scrolls

    /// A swipe from the dials scrolls Today and leaves the editor shut, whether the finger moves at once or rests
    /// a moment first (shorter than the 0.5 s hold that starts the editor). The first dial is named by the score
    /// names the wearer chose, so either name is accepted.
    @MainActor func testSwipeFromDialsScrollsToday() throws {
        let app = launch(["--demo-tab", "today"])
        let dial = app.buttons.matching(NSPredicate(format: "label IN %@", ["Recovery", "Charge"])).firstMatch
        XCTAssertTrue(dial.waitForExistence(timeout: 30), "The first dial did not appear.")
        settle()
        for rest in [0.05, 0.3] {
            assertSwipeScrolls(app, from: dial, restingFor: rest, marker: dial)
            assertEditorClosed(app)
            backToTop(app, .tab("Today"))
        }
    }

    /// A swipe from a tile, here the day's heart-rate chart ("Your day") that leads the demo board, scrolls Today
    /// and leaves the editor shut. On the wearer's store their own board is used.
    @MainActor func testSwipeFromTileScrollsToday() throws {
        let app = launch(usesRealStore ? ["--demo-tab", "today"] : ["--demo-widgets", "--demo-tab", "today"])
        let tile = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Your day,")).firstMatch
        if usesRealStore, !tile.waitForExistence(timeout: 30) {
            throw XCTSkip("The wearer's Today board has no \"Your day\" heart-rate tile.")
        }
        XCTAssertTrue(tile.waitForExistence(timeout: 30), "The day's heart-rate tile did not appear.")
        settle()
        bringIntoUpperHalf(tile, in: app)
        for rest in [0.05, 0.3] {
            assertSwipeScrolls(app, from: tile, restingFor: rest, marker: tile)
            assertEditorClosed(app)
            backToTop(app, .tab("Today"))
            bringIntoUpperHalf(tile, in: app)
        }
    }

    /// A vertical swipe from the Deep Timeline chart scrolls the page and does not pan or zoom the chart: its hint
    /// keeps the un-zoomed wording and no Whole day button appears. The chart sits near the end of a short page, so the page is
    /// scrolled to its end and the swipe goes down, back toward the top.
    @MainActor func testVerticalSwipeFromDeepTimelineChartScrolls() throws {
        let app = launch(["--demo-route", "fullday"])
        let chart = element(in: app, labelContaining: "Heart rate, 24 hours")
        settle()
        if !chart.exists, element(in: app, labelContaining: "No heart rate here").exists {
            throw XCTSkip("The Deep Timeline has no heart rate to draw for today in this store.")
        }
        XCTAssertTrue(chart.waitForExistence(timeout: 30), "The Deep Timeline chart did not appear.")
        scrollToEnd(app)
        assertSwipeScrolls(app, from: chart, restingFor: 0.05, marker: chart, upward: false)
        XCTAssertFalse(app.buttons["Whole day"].exists,
                       "A vertical swipe from the chart zoomed it: Whole day appeared.")
        XCTAssertFalse(element(in: app, labelContaining: "Zoomed in").exists,
                       "A vertical swipe from the chart zoomed it: the hint says it is zoomed in.")
    }

    /// Every gesture has a button (plan 8): Zoom in narrows the window, Zoom out widens it back to the whole day,
    /// Night opens last night's band, and Whole day leaves the zoom. Read only: none of it writes.
    @MainActor func testDeepTimelineZoomsWithoutGestures() throws {
        let app = launch(["--demo-route", "fullday"])
        settle()
        let zoomIn = app.buttons["Zoom in"], zoomOut = app.buttons["Zoom out"], whole = app.buttons["Whole day"]
        if usesRealStore {
            // The wearer's today holds heart rate, so the page stays on it: opened straight after launch it
            // once read before the strap resolved and jumped to the default source's last day.
            let next = app.buttons["Next day"]
            XCTAssertTrue(next.waitForExistence(timeout: 10), "The Deep Timeline has no day stepper.")
            sleep(3)
            XCTAssertFalse(next.isEnabled, "The Deep Timeline opened on an earlier day than today.")
        }
        scrollToEnd(app)
        XCTAssertTrue(zoomIn.waitForExistence(timeout: 10), "The Deep Timeline has no Zoom in button.")
        XCTAssertFalse(zoomOut.isEnabled, "Zoom out is offered on the whole day.")
        zoomIn.tap()
        XCTAssertTrue(whole.waitForExistence(timeout: 3), "Zoom in did not zoom the chart.")
        XCTAssertTrue(zoomOut.isEnabled, "Zoom out is not offered once zoomed in.")
        zoomOut.tap()
        XCTAssertFalse(whole.waitForExistence(timeout: 1), "Zoom out did not return to the whole day.")
        let night = app.buttons["Night"]
        if night.exists {
            night.tap()
            let zoomed = whole.waitForExistence(timeout: 3)
            let shot = XCTAttachment(screenshot: app.screenshot())
            shot.name = "Deep Timeline at night"
            shot.lifetime = .keepAlways
            add(shot)
            XCTAssertTrue(zoomed, "Night did not zoom to last night.")
            whole.tap()
            XCTAssertFalse(whole.waitForExistence(timeout: 1), "Whole day did not leave the zoom.")
        }
    }

    /// The chart's own gestures still work after the vertical swipe was handed to the page: a sideways drag pans
    /// (Whole day appears), Whole day un-zooms, a pinch zooms and a double tap resets, and a hold followed by a vertical drag
    /// reads the chart instead of scrolling the page. The readout itself is in the recording; the hold's check is that
    /// it keeps the touch.
    @MainActor func testDeepTimelineChartGesturesStillWork() throws {
        let app = launch(["--demo-route", "fullday"])
        let chart = element(in: app, labelContaining: "Heart rate, 24 hours")
        settle()
        if !chart.exists, element(in: app, labelContaining: "No heart rate here").exists {
            throw XCTSkip("The Deep Timeline has no heart rate to draw for today in this store.")
        }
        XCTAssertTrue(chart.waitForExistence(timeout: 30), "The Deep Timeline chart did not appear.")
        scrollToEnd(app)
        let reset = app.buttons["Whole day"]

        let start = chart.coordinate(withNormalizedOffset: CGVector(dx: 0.7, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: -160, dy: 0)))
        XCTAssertTrue(reset.waitForExistence(timeout: 3), "A sideways drag on the chart did not pan it.")
        reset.tap()
        XCTAssertFalse(reset.waitForExistence(timeout: 1), "Whole day did not un-zoom the chart.")

        chart.pinch(withScale: 2.5, velocity: 2)
        XCTAssertTrue(reset.waitForExistence(timeout: 3), "A pinch on the chart did not zoom it.")
        // A wearer's day can leave the zoomed window without heart rate; then "No heart rate here" replaces the
        // chart, and only Whole day leads back.
        if chart.exists { chart.doubleTap() } else { reset.tap() }
        XCTAssertFalse(reset.waitForExistence(timeout: 1), "The zoom did not reset.")
        XCTAssertTrue(chart.waitForExistence(timeout: 5), "The chart did not come back after the reset.")

        let before = chart.frame.midY
        let held = chart.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        held.press(forDuration: 0.6, thenDragTo: held.withOffset(CGVector(dx: 0, dy: -200)),
                   withVelocity: .slow, thenHoldForDuration: 1)
        XCTAssertEqual(chart.frame.midY, before, accuracy: 4,
                       "A hold then a vertical drag on the chart scrolled the page instead of reading the chart.")
        XCTAssertFalse(reset.exists, "Holding to read the chart zoomed or panned it.")
    }

    /// On the wearer's store, whose nights are staged on sparse motion so far, the Sleep head says how far the
    /// night's score can be trusted instead of showing it as fact. Real store only (`NOOP_SCROLL_STORE=real`): the
    /// demo nights carry no sparse flag. Keeps a screenshot of the head.
    @MainActor func testSleepHeadSaysWhenTheNightIsARoughEstimate() throws {
        try XCTSkipUnless(usesRealStore, "The demo nights are not staged on sparse motion.")
        let app = launch(["--demo-tab", "sleep"])
        settle()
        let caveat = element(in: app, labelContaining: "counts deep and REM sleep at half")
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "Sleep head"
        shot.lifetime = .keepAlways
        add(shot)
        XCTAssertTrue(caveat.waitForExistence(timeout: 10),
                      "The Sleep head shows a score for a sparse night without saying it is a rough estimate.")
    }

    /// The Sleep page asks how the night felt beside the score, names where the score comes from and offers to
    /// correct the night's times. Read only: it looks and never taps an answer, which would write to the journal.
    @MainActor func testSleepShowsHowTheNightFeltBesideTheScore() throws {
        try XCTSkipUnless(usesRealStore, "Checked on the wearer's own nights.")
        let app = launch(["--demo-tab", "sleep"])
        settle()
        let source = element(in: app, labelContaining: "Scored on this device")
        XCTAssertTrue(source.waitForExistence(timeout: 10), "The Sleep head does not say where its score comes from.")
        app.swipeUp()
        let question = app.staticTexts["How did you sleep?"]
        let correct = app.buttons["Correct sleep times"]
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "Sleep, how the night felt"
        shot.lifetime = .keepAlways
        add(shot)
        XCTAssertTrue(question.waitForExistence(timeout: 5), "The Sleep page does not ask how the night felt.")
        XCTAssertTrue(correct.exists, "The Sleep page offers no way to correct the night's times.")
    }

    /// Today's Sleep dial says "rough estimate" under a night staged on sparse motion, as the Sleep page does.
    @MainActor func testTodaySleepDialSaysWhenTheNightIsARoughEstimate() throws {
        try XCTSkipUnless(usesRealStore, "The demo nights are not staged on sparse motion.")
        let app = launch(["--demo-tab", "today"])
        settle()
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "Today dials"
        shot.lifetime = .keepAlways
        add(shot)
        let dial = app.buttons.matching(NSPredicate(format: "value CONTAINS[c] %@", "rough estimate")).firstMatch
        XCTAssertTrue(dial.waitForExistence(timeout: 10), "Today's Sleep dial does not say the night is a rough estimate.")
    }

    /// Today's drawn skies (plan 9) over the whole page, the two that slide and the three ASCII animations, in dark
    /// and light; each photographed twice a few seconds apart, so the motion shows. Launch arguments only: the
    /// wearer's own sky settings are never written.
    @MainActor func testTodayMovingSkiesInBothThemes() throws {
        for mode in ["dark", "light"] {
            for style in ["clouds", "halftone", "cloudscape", "ocean", "dotWave"] {
                let app = launch(["--demo-tab", "today", "-noop.showDayCycleBackground", "YES",
                                  "-forge.backdropStyle", style, "-theme.appearance", mode])
                settle()
                for frame in 0..<2 {
                    if frame == 1 { sleep(3) }
                    let shot = XCTAttachment(screenshot: app.screenshot())
                    shot.name = "Sky \(style) \(mode) \(frame)"
                    shot.lifetime = .keepAlways
                    add(shot)
                }
                app.terminate()
            }
        }
    }

    /// Today's picture above the dials (plan 9) in the ASCII look, each choice in light and dark, and the picker in
    /// Settings. Every choice is passed as a launch argument, which lasts for that launch alone, so the wearer's
    /// own settings are never written.
    @MainActor func testTodayPicturesInBothThemes() throws {
        for mode in ["dark", "light"] {
            for kind in ["horizon", "clouds", "halftone", "minimal"] {
                let app = launch(["--demo-tab", "today", "-noop.scoreRingStyle", "ascii",
                                  "-forge.todayIllustration", kind, "-theme.appearance", mode])
                settle()
                let shot = XCTAttachment(screenshot: app.screenshot())
                shot.name = "Today \(kind) \(mode)"
                shot.lifetime = .keepAlways
                add(shot)
                XCTAssertTrue(app.staticTexts["Strain"].exists || app.buttons.matching(
                    NSPredicate(format: "label CONTAINS[c] %@", "Strain")).firstMatch.exists,
                              "The dials did not draw under the \(kind) picture.")
                app.terminate()
            }
        }
        let app = launch(["--demo-route", "settings-hub", "-noop.scoreRingStyle", "ascii", "-theme.appearance", "dark"])
        settle()
        let appearance = app.buttons.matching(NSPredicate(format: "label BEGINSWITH[c] %@", "Appearance")).firstMatch
        XCTAssertTrue(appearance.waitForExistence(timeout: 10), "Settings has no Appearance row.")
        appearance.tap()
        let picker = element(in: app, labelContaining: "Today picture")
        for _ in 0..<6 where !picker.isHittable { app.swipeUp() }
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "Settings Today picture"
        shot.lifetime = .keepAlways
        add(shot)
        XCTAssertTrue(picker.exists, "Appearance has no Today picture choice in the ASCII look.")
    }

    /// Under the dials, one tap opens the Deep Timeline (plan 8): the compact curve, unless its tile is on the board.
    @MainActor func testTodayOpensTheDeepTimelineFromUnderTheDials() throws {
        try XCTSkipUnless(usesRealStore, "Checked on the wearer's own day.")
        let app = launch(["--demo-tab", "today"])
        settle()
        let entry = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", "Deep Timeline")).firstMatch
        XCTAssertTrue(entry.waitForExistence(timeout: 10), "Today has no Deep Timeline entry.")
        entry.tap()
        // The page's own title, not the entry's: the entry is gone once the page is pushed.
        let opened = entry.waitForNonExistence(timeout: 5)
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "Deep Timeline from Today"
        shot.lifetime = .keepAlways
        add(shot)
        XCTAssertTrue(opened, "The entry does not open a page.")
        XCTAssertTrue(app.staticTexts["Deep Timeline"].waitForExistence(timeout: 5),
                      "The page the entry opens is not the Deep Timeline.")
    }

    /// While the baseline is learning, Today says "Calibrating, N of 4" once, under the Recovery dial, and the
    /// first-week explanation is on the page the dial opens.
    @MainActor func testCalibrationIsSaidOnceAtItsDialWithTheExplanationATapAway() throws {
        try XCTSkipUnless(usesRealStore, "Checked on the wearer's own first week.")
        let app = launch(["--demo-tab", "today"])
        settle()
        let dial = app.buttons.matching(NSPredicate(format: "value CONTAINS[c] %@", "Calibrating")).firstMatch
        try XCTSkipUnless(dial.waitForExistence(timeout: 10), "The baseline is no longer learning.")
        XCTAssertFalse(element(in: app, labelContaining: "of your first week").exists,
                       "Today repeats the calibration in the first-week line.")
        // The dial's "N of 4" and the page's countdown are one fact: 4 - N nights to go.
        let value = (dial.value as? String) ?? ""
        let banked = value.range(of: #"(\d+) of 4"#, options: .regularExpression)
            .flatMap { Int(value[$0].split(separator: " ").first ?? "") }
        dial.tap()
        if let banked {
            let left = max(1, 4 - banked)
            let countdown = left == 1 ? "1 night to go" : "\(left) nights to go"
            XCTAssertTrue(element(in: app, labelContaining: countdown).waitForExistence(timeout: 5),
                          "Today says \(banked) of 4, the Recovery page does not say \(countdown).")
        }
        let why = element(in: app, labelContaining: "of your first week")
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "Recovery while calibrating"
        shot.lifetime = .keepAlways
        add(shot)
        XCTAssertTrue(why.waitForExistence(timeout: 5), "The page the dial opens does not explain the calibration.")
    }

    // MARK: - Helpers

    private enum BackToTop {
        /// Tapping the selected tab again: its root page scrolls to the top without overscrolling, so a page with
        /// pull to refresh never starts one between measurements.
        case tab(String)
        /// Swiping down: for a pushed page, where tapping the tab would leave it. Only for pages without pull to
        /// refresh.
        case swipeDown
    }

    /// `NOOP_SCROLL_STORE=real`: the wearer's own store, read only.
    private var usesRealStore: Bool { ProcessInfo.processInfo.environment["NOOP_SCROLL_STORE"] == "real" }

    /// Seed arguments that write to the store; never passed on the wearer's store.
    private static let seedArguments: Set<String> = ["--demo-data", "--demo-heart", "--demo-widgets", "--demo-seed"]

    @MainActor private func launch(_ arguments: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        // `NOOP_SCROLL_PICTURE` measures Today under one of its pictures (plan 9), for this launch only.
        let picture = ProcessInfo.processInfo.environment["NOOP_SCROLL_PICTURE"]
            .map { ["-noop.scoreRingStyle", "ascii", "-forge.todayIllustration", $0] } ?? []
        // `NOOP_SCROLL_BACKDROP` turns the sky on with one of the moving skies drawn in code, for this launch only.
        let backdrop = ProcessInfo.processInfo.environment["NOOP_SCROLL_BACKDROP"]
            .map { ["-noop.showDayCycleBackground", "YES", "-forge.backdropStyle", $0] } ?? []
        let language = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"] + picture + backdrop
        if usesRealStore {
            app.launchArguments = language + arguments.filter { !Self.seedArguments.contains($0) }
        } else {
            app.launchArguments = ["--demo-data", "--demo-heart"] + language + arguments
        }
        app.launch()
        return app
    }

    /// The first launch seeds the demo account and every launch reads the store: wait until the page has settled,
    /// so a measurement is not of the first load. 4 s, or `NOOP_SCROLL_SETTLE` seconds: a longer wait tells a page
    /// still loading under the first fling from a first draw that costs on its own.
    private func settle() {
        let seconds = ProcessInfo.processInfo.environment["NOOP_SCROLL_SETTLE"].flatMap(Double.init) ?? 4
        Thread.sleep(forTimeInterval: seconds)
    }

    @MainActor private func measureFlings(in app: XCUIApplication, backToTop target: BackToTop) throws {
        let page = app.scrollViews.firstMatch
        XCTAssertTrue(page.waitForExistence(timeout: 30), "The page has no scroll view.")
        settle()
        // One unmeasured round first, so the measurement does not include building the rows below the fold.
        page.swipeUp(velocity: .fast)
        backToTop(app, target)

        let options = XCTMeasureOptions()
        options.invocationOptions = [.manuallyStop]
        options.iterationCount = 5
        measure(metrics: [XCTOSSignpostMetric.scrollingAndDecelerationMetric], options: options) {
            page.swipeUp(velocity: .fast)
            stopMeasuring()
            backToTop(app, target)
        }
    }

    @MainActor private func backToTop(_ app: XCUIApplication, _ target: BackToTop) {
        switch target {
        case .tab(let name):
            app.tabBars.buttons[name].tap()
        case .swipeDown:
            for _ in 0..<3 { app.scrollViews.firstMatch.swipeDown(velocity: .fast) }
        }
        Thread.sleep(forTimeInterval: 1.5)
    }

    /// Drags up (or down) from the middle of `start`, after resting `rest` seconds, and asserts that `marker` moved
    /// with the page.
    @MainActor private func assertSwipeScrolls(_ app: XCUIApplication, from start: XCUIElement, restingFor rest: Double,
                                               marker: XCUIElement, upward: Bool = true,
                                               file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(start.isHittable, "The swipe's starting view is not on screen.", file: file, line: line)
        let before = marker.frame.minY
        let from = start.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let to = from.withOffset(CGVector(dx: 0, dy: upward ? -260 : 260))
        from.press(forDuration: rest, thenDragTo: to, withVelocity: .default, thenHoldForDuration: 0)
        Thread.sleep(forTimeInterval: 1)
        let moved = upward ? before - marker.frame.minY : marker.frame.minY - before
        XCTAssertGreaterThan(moved, 120,
                             "A swipe that rested \(rest) s on the view moved the page \(Int(moved)) pt.",
                             file: file, line: line)
    }

    @MainActor private func assertEditorClosed(_ app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertFalse(app.buttons["Add a widget"].exists, "The swipe opened the Today editor.", file: file, line: line)
    }

    /// Moves `target` into the upper half of the screen with swipes that start above it, so the swipe under test
    /// has room to travel. The swipes start in the upper middle: lower down they can land on the floating tab bar.
    @MainActor private func bringIntoUpperHalf(_ target: XCUIElement, in app: XCUIApplication) {
        let window = app.windows.firstMatch
        for _ in 0..<6 where target.frame.midY > window.frame.height * 0.5 {
            let start = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
            start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: -160)),
                        withVelocity: .slow, thenHoldForDuration: 0.3)
        }
        XCTAssertLessThanOrEqual(target.frame.midY, window.frame.height * 0.5,
                                 "The swipe's starting view could not be brought into the upper half.")
    }

    /// Scrolls the page to its end with swipes that start in the upper middle, above the views under test.
    @MainActor private func scrollToEnd(_ app: XCUIApplication) {
        let start = app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
        for _ in 0..<3 {
            start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: -200)),
                        withVelocity: .fast, thenHoldForDuration: 0)
        }
        Thread.sleep(forTimeInterval: 1.5)
    }

    @MainActor private func element(in app: XCUIApplication, labelContaining text: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }
}
