import XCTest
@testable import StrandAnalytics
import WhoopProtocol
import WhoopStore

/// The sparse-motion flag describes how the NIGHT was staged, so only the night's own motion may set it.
///
/// It was read over the whole analysis window (the previous afternoon to noon). On an MG with unbroken motion
/// all night, an evening charge of 39 to 263 minutes marked five nights in a row sparse, and since AI-40 that
/// flag halves a night's deep and REM credit: a 5 h 43 min night scored 60 where it felt like 70.
final class SleepSparseNightScopeTests: XCTestCase {

    private let profile = UserProfile(weightKg: 75, heightCm: 178, age: 30, sex: "male")
    private let day = "2026-07-27"
    private var dayStart: Int { AnalyticsEngine.dayStartUtcSeconds(day) }

    /// Heart rate every second from 16 h before midnight to 8 h after, motion every 10 seconds except in
    /// `gaps` (seconds from midnight, half-open).
    private func streams(gaps: [Range<Int>]) -> ([HRSample], [GravitySample]) {
        let span = (-16 * 3600)..<(8 * 3600)
        let hr = span.map { HRSample(ts: dayStart + $0, bpm: $0 < 0 ? 72 : 56) }
        let grav = stride(from: span.lowerBound, to: span.upperBound, by: 10)
            .filter { t in !gaps.contains { $0.contains(t) } }
            .map { GravitySample(ts: dayStart + $0, x: 0, y: 0, z: 1.0) }
        return (hr, grav)
    }

    /// A 00:30-07:30 night with ordinary stages.
    private var night: SleepSession {
        let s = dayStart + 1800, e = dayStart + 7 * 3600 + 1800
        let stages = [StageSegment(start: s, end: s + 3 * 3600, stage: "light"),
                      StageSegment(start: s + 3 * 3600, end: s + 4 * 3600 + 1800, stage: "deep"),
                      StageSegment(start: s + 4 * 3600 + 1800, end: e, stage: "rem")]
        return SleepSession(start: s, end: e, efficiency: 0.95, stages: stages, restingHR: 56, avgHRV: 70)
    }

    private let eveningCharge = (-5 * 3600)..<(-3 * 3600)        // 19:00-21:00, two hours off the wrist
    private let gapInTheNight = (3 * 3600)..<(4 * 3600)          // 03:00-04:00, an hour with no motion

    func testAnEveningGapDoesNotMarkTheNightSparse() {
        let (hr, grav) = streams(gaps: [eveningCharge])
        XCTAssertTrue(SleepStager.isGravitySparse(grav, hr: hr), "the whole window has a two-hour gap")
        XCTAssertFalse(SleepStager.isGravitySparse(grav, hr: hr, from: night.start, to: night.end))
    }

    func testAGapInsideTheNightStillMarksItSparse() {
        let (hr, grav) = streams(gaps: [gapInTheNight])
        XCTAssertTrue(SleepStager.isGravitySparse(grav, hr: hr, from: night.start, to: night.end))
    }

    /// End to end: the flag the day row stores, which the Rest score and the Sleep page both read.
    func testTheDayRowFlagFollowsTheNightNotTheWindow() {
        func analysed(gaps: [Range<Int>]) -> DailyMetric {
            let (hr, grav) = streams(gaps: gaps)
            return AnalyticsEngine.analyzeDay(day: day, hr: hr, gravity: grav, profile: profile,
                                              providedSleep: [night]).daily
        }
        let charged = analysed(gaps: [eveningCharge])
        XCTAssertNotNil(charged.totalSleepMin, "the provided night must be scored")
        XCTAssertEqual(charged.stagingSparse, false, "an evening charge says nothing about the night's staging")
        XCTAssertEqual(analysed(gaps: [gapInTheNight]).stagingSparse, true)
    }
}
