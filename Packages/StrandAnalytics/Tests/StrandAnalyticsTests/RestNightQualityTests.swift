import XCTest
import WhoopStore
@testable import StrandAnalytics

/// The Rest score's night-quality terms (AI-40, 2026-12-16): a steep shortfall below 85% of the need, long
/// wake bouts, a long onset, and half restorative credit on sparse-motion staging.
final class RestNightQualityTests: XCTestCase {
    typealias Rest = AnalyticsEngine.Rest

    // MARK: duration

    func testDurationIsThePlainRatioFromTheKneeUp() {
        XCTAssertEqual(Rest.durationTerm(tstSeconds: 8 * 3600, needHours: 8), 1.0, accuracy: 1e-12)
        XCTAssertEqual(Rest.durationTerm(tstSeconds: 9 * 3600, needHours: 8), 1.0, accuracy: 1e-12)
        XCTAssertEqual(Rest.durationTerm(tstSeconds: 0.9 * 8 * 3600, needHours: 8), 0.9, accuracy: 1e-12)
        XCTAssertEqual(Rest.durationTerm(tstSeconds: 0.85 * 8 * 3600, needHours: 8), 0.85, accuracy: 1e-12)
    }

    func testDurationFallsOneAndAHalfTimesAsFastBelowTheKnee() {
        // 75% of need: 0.85 - 1.5 x 0.10 = 0.70, where the plain ratio gave 0.75 (and a slope of 3 gave 0.55).
        XCTAssertEqual(Rest.durationTerm(tstSeconds: 0.75 * 8 * 3600, needHours: 8), 0.70, accuracy: 1e-12)
        // Continuous at the knee: just under it is just under 0.85.
        XCTAssertEqual(Rest.durationTerm(tstSeconds: 0.8499 * 8 * 3600, needHours: 8), 0.84985, accuracy: 1e-9)
        // Half the need still earns something: 0.85 - 1.5 x 0.35.
        XCTAssertEqual(Rest.durationTerm(tstSeconds: 4 * 3600, needHours: 8), 0.325, accuracy: 1e-12)
        // Zero from about 28% down, never negative.
        XCTAssertEqual(Rest.durationTerm(tstSeconds: 2 * 3600, needHours: 8), 0.0, accuracy: 1e-12)
        XCTAssertEqual(Rest.durationTerm(tstSeconds: 0, needHours: 8), 0.0, accuracy: 1e-12)
    }

    // MARK: penalties

    private func score(onsetMin: Double? = nil, longWakes: Int? = nil, lowConfidence: Bool = false) -> Rest.Breakdown {
        Rest.breakdown(tstSeconds: 8 * 3600, inBedSeconds: 8 * 3600 / 0.95, efficiency: 0.95,
                       restorativeSeconds: 4 * 3600, needHours: 8, consistency: 1,
                       deepSeconds: 1.5 * 3600, onsetLatencySeconds: onsetMin.map { $0 * 60 },
                       longWakes: longWakes, stagingLowConfidence: lowConfidence)
    }

    func testAFullNightWithNoFactsScoresAsBefore() {
        // 50 + 19 + 20 + 10: nil facts charge nothing.
        XCTAssertEqual(score().composite, 99.0, accuracy: 1e-9)
        XCTAssertEqual(score().onsetPenalty, 0)
        XCTAssertEqual(score().longWakePenalty, 0)
    }

    func testTheFirstLongWakeIsFreeAndEachFurtherOneCostsTwoPointsUpToTen() {
        XCTAssertEqual(score(longWakes: 0).longWakePenalty, 0)
        XCTAssertEqual(score(longWakes: 1).longWakePenalty, 0)
        XCTAssertEqual(score(longWakes: 2).longWakePenalty, 2)
        XCTAssertEqual(score(longWakes: 4).composite, 93.0, accuracy: 1e-9)
        XCTAssertEqual(score(longWakes: 30).longWakePenalty, 10)
    }

    func testAnOnsetBeyondTwentyMinutesCostsHalfAPointAMinuteUpToTen() {
        XCTAssertEqual(score(onsetMin: 20).onsetPenalty, 0)
        XCTAssertEqual(score(onsetMin: 30).onsetPenalty, 5, accuracy: 1e-12)
        XCTAssertEqual(score(onsetMin: 30).composite, 94.0, accuracy: 1e-9)
        XCTAssertEqual(score(onsetMin: 120).onsetPenalty, 10)
    }

    func testSparseStagingEarnsHalfTheRestorativeTerm() {
        let b = score(lowConfidence: true)
        XCTAssertEqual(b.confidenceFactor, 0.5)
        XCTAssertEqual(b.restorative, 0.5, accuracy: 1e-12)
        XCTAssertEqual(b.composite, 89.0, accuracy: 1e-9)
    }

    func testTheScoreNeverGoesBelowZero() {
        let b = Rest.breakdown(tstSeconds: 3600, inBedSeconds: 8 * 3600, efficiency: 0.125,
                               restorativeSeconds: 0, needHours: 8, consistency: 0, deepSeconds: 0,
                               onsetLatencySeconds: 3 * 3600, longWakes: 20, stagingLowConfidence: true)
        XCTAssertEqual(b.composite, 0)
    }

    /// The night that started this (shape only, not a wearer's record): 5 h 53 min of an 8 h need, 96.5%
    /// efficient, 55% deep and REM on sparse staging, no regularity yet. It scored 81 under the old terms.
    func testAShortSparseNightNoLongerScoresInTheEighties() {
        let tst = 353.0 * 60
        // The old terms: the plain duration ratio and full deep and REM credit.
        let old = 50 * 353.0 / 480 + 20 * 0.965 + 20 + 5
        let new = Rest.breakdown(tstSeconds: tst, inBedSeconds: tst / 0.965, efficiency: 0.965,
                                 restorativeSeconds: 195 * 60, needHours: 8, consistency: nil, deepSeconds: 86 * 60,
                                 onsetLatencySeconds: 140, longWakes: 0, stagingLowConfidence: true)
        XCTAssertEqual(old, 81.07, accuracy: 0.01)
        // 60 at a slope of 3; the example night (below) moved it to 1.5.
        XCTAssertEqual(new.composite, 68.2, accuracy: 0.1)
    }

    /// The night that softened the slope (shape only): 5 h 43 min of an 8 h need, 96.6% efficient, 86 min deep
    /// and 142 min REM on sparse staging, regularity 85. It scored 60 at a slope of 3 and felt like 70.
    func testAShortEfficientNightScoresAboutSeventy() {
        let tst = 342.5 * 60
        let b = Rest.breakdown(tstSeconds: tst, inBedSeconds: tst / 0.9657, efficiency: 0.9657,
                               restorativeSeconds: 227.5 * 60, needHours: 8, consistency: 0.853,
                               deepSeconds: 85.5 * 60, onsetLatencySeconds: 133, longWakes: 0,
                               stagingLowConfidence: true)
        XCTAssertEqual(b.duration, 0.85 - 1.5 * (0.85 - 342.5 / 480), accuracy: 1e-12)
        XCTAssertEqual(b.composite, 70.1, accuracy: 0.1)
    }

    func testTheDailyRowIsScoredWithItsStoredFacts() {
        func row(longWakes: Int?, onset: Double?, sparse: Bool?) -> DailyMetric {
            DailyMetric(day: "2026-12-15", totalSleepMin: 480, efficiency: 0.95, deepMin: 90, remMin: 150,
                        lightMin: 240, disturbances: 8, restingHr: nil, avgHrv: nil, recovery: nil, strain: nil,
                        exerciseCount: nil, longWakes: longWakes, sleepOnsetMin: onset, stagingSparse: sparse)
        }
        let inputs = Rest.Inputs(needHours: 8, consistency: 1)
        let plain = Rest.composite(daily: row(longWakes: nil, onset: nil, sparse: nil), inputs: inputs)!
        let charged = Rest.composite(daily: row(longWakes: 3, onset: 30, sparse: true), inputs: inputs)!
        let direct = Rest.composite(tstSeconds: 480 * 60, inBedSeconds: 480 * 60 / 0.95, efficiency: 0.95,
                                    restorativeSeconds: 240 * 60, needHours: 8, consistency: 1,
                                    deepSeconds: 90 * 60, onsetLatencySeconds: 30 * 60, longWakes: 3,
                                    stagingLowConfidence: true)
        XCTAssertEqual(charged, direct, accuracy: 1e-9, "the row path must charge what the pass charged")
        XCTAssertEqual(plain - charged, 4 + 5 + 10, accuracy: 1e-9)
    }

    func testTheTraceReadsTheSameBreakdown() {
        let line = Rest.subScoreLine(tstSeconds: 8 * 3600, inBedSeconds: 8 * 3600 / 0.95, efficiency: 0.95,
                                     restorativeSeconds: 4 * 3600, needHours: 8, consistency: 1,
                                     deepSeconds: 1.5 * 3600, onsetLatencySeconds: 30 * 60, longWakes: 4,
                                     stagingLowConfidence: true, groupFragments: 1, groupInBedSeconds: 8 * 3600)
        XCTAssertTrue(line.hasPrefix("rest composite=78.0 "), line)
        XCTAssertTrue(line.contains("stagingFactor=0.5"), line)
        XCTAssertTrue(line.contains("onsetPenalty=5.0 wakePenalty=6.0"), line)
    }

    // MARK: long wake bouts

    func testLongWakesCountBoutsOfFiveMinutesInsideTheSleepPeriod() {
        let stages = [
            StageSegment(start: 0, end: 1200, stage: "wake"),        // onset latency: outside the period
            StageSegment(start: 1200, end: 4800, stage: "light"),
            StageSegment(start: 4800, end: 4900, stage: "wake"),     // a 100 s stir: not long
            StageSegment(start: 4900, end: 8000, stage: "deep"),
            StageSegment(start: 8000, end: 8200, stage: "wake"),     // 200 s + 150 s touching: one 350 s bout
            StageSegment(start: 8200, end: 8350, stage: "awake"),
            StageSegment(start: 8350, end: 12000, stage: "rem"),
            StageSegment(start: 12000, end: 12600, stage: "wake"),   // 600 s: long
            StageSegment(start: 12600, end: 15000, stage: "light"),
            StageSegment(start: 15000, end: 16800, stage: "wake"),   // final wake: outside the period
        ]
        let m = SleepStager.hypnogramMetrics(SleepSession(start: 0, end: 16800, efficiency: 0.8,
                                                          stages: stages, restingHR: nil, avgHRV: nil))
        XCTAssertEqual(m.disturbances, 4)
        XCTAssertEqual(m.longWakes, 2)
        XCTAssertEqual(m.solS, 1200, accuracy: 1e-9)
    }
}
