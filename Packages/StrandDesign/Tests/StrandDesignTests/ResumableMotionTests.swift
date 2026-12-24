import SwiftUI
import XCTest
@testable import StrandDesign

/// A sky that stops while the page scrolls goes on from where it was (2026-12-24: the clouds went back to their
/// start after every scroll, so on a page in use they looked still).
final class ResumableMotionTests: XCTestCase {
    private let t0 = Date(timeIntervalSinceReferenceDate: 800_000_000)

    func testDriftKeepsItsPlaceAcrossAStop() {
        var drift = LoopDrift()
        XCTAssertEqual(drift.fraction(at: t0, loop: 100), 0)
        drift.start(at: t0, loop: 100)
        drift.hold(at: t0 + 25, loop: 100)
        XCTAssertEqual(drift.fraction(at: t0 + 90, loop: 100), 0.25, accuracy: 1e-6)
        drift.start(at: t0 + 90, loop: 100)
        XCTAssertEqual(drift.fraction(at: t0 + 100, loop: 100), 0.35, accuracy: 1e-6)
    }

    func testDriftWrapsAtTheEndOfALoop() {
        var drift = LoopDrift()
        drift.start(at: t0, loop: 120)
        XCTAssertEqual(drift.fraction(at: t0 + 300, loop: 120), 0.5, accuracy: 1e-6)
        XCTAssertEqual(drift.fraction(at: t0 + 120, loop: 120), 0, accuracy: 1e-6)
    }

    func testStartingTwiceOrHoldingTwiceMovesNothing() {
        var drift = LoopDrift()
        drift.start(at: t0, loop: 60)
        drift.start(at: t0 + 15, loop: 60)
        XCTAssertEqual(drift.fraction(at: t0 + 30, loop: 60), 0.5, accuracy: 1e-6)
        drift.hold(at: t0 + 30, loop: 60)
        drift.hold(at: t0 + 45, loop: 60)
        XCTAssertEqual(drift.fraction(at: t0 + 59, loop: 60), 0.5, accuracy: 1e-6)
    }

    func testAClockSetBackNeverMovesTheDriftBackwards() {
        var drift = LoopDrift()
        drift.start(at: t0, loop: 100)
        XCTAssertEqual(drift.fraction(at: t0 - 50, loop: 100), 0)
    }

    func testHeldScheduleHasOneFrameAndARunningOneKeepsItsPace() {
        XCTAssertEqual(Array(HoldableFrameSchedule(interval: 0.1, held: true).entries(from: t0, mode: .normal)), [t0])
        let running = Array(HoldableFrameSchedule(interval: 0.1, held: false).entries(from: t0, mode: .normal).prefix(4))
        XCTAssertEqual(running.count, 4)
        for (a, b) in zip(running, running.dropFirst()) { XCTAssertEqual(b.timeIntervalSince(a), 0.1, accuracy: 1e-4) }
    }
}
