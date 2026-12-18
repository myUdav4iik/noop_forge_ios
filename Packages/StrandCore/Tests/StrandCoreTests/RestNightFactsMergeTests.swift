import XCTest
import StrandAnalytics
import WhoopStore
@testable import StrandCore

/// The Rest score's night facts (AI-40) describe the stage figures, so every day merge moves them with the
/// sleep group, as `sleepHrOnly` moves (#1801): a merged row is never scored with one night's stages and
/// another night's wake bouts.
final class RestNightFactsMergeTests: XCTestCase {
    private func row(sleep: Bool, longWakes: Int? = nil, onset: Double? = nil, sparse: Bool? = nil,
                     steps: Int? = nil) -> DailyMetric {
        DailyMetric(day: "2026-12-15", totalSleepMin: sleep ? 420 : nil, efficiency: sleep ? 0.9 : nil,
                    deepMin: sleep ? 80 : nil, remMin: sleep ? 100 : nil, lightMin: sleep ? 240 : nil,
                    disturbances: sleep ? 6 : nil, restingHr: nil, avgHrv: nil, recovery: nil, strain: nil,
                    exerciseCount: nil, steps: steps, longWakes: longWakes, sleepOnsetMin: onset,
                    stagingSparse: sparse)
    }

    func testCoalesceTakesTheFactsFromTheRowThatSuppliedTheSleep() {
        let fromFiller = StoreReader.coalesceDay(row(sleep: false, steps: 9000),
                                                 row(sleep: true, longWakes: 2, onset: 12, sparse: true))
        XCTAssertEqual(fromFiller.longWakes, 2)
        XCTAssertEqual(fromFiller.sleepOnsetMin, 12)
        XCTAssertEqual(fromFiller.stagingSparse, true)
        let ownNight = StoreReader.coalesceDay(row(sleep: true),
                                               row(sleep: true, longWakes: 2, onset: 12, sparse: true))
        XCTAssertNil(ownNight.longWakes, "the winner's own night keeps its own (absent) facts")
        XCTAssertNil(ownNight.stagingSparse)
    }

    func testAnImportedNightDoesNotBorrowTheStrapsFacts() {
        let imported = row(sleep: true).fillingNilFields(from: row(sleep: true, longWakes: 4, onset: 40, sparse: true))
        XCTAssertNil(imported.longWakes)
        XCTAssertNil(imported.sleepOnsetMin)
        XCTAssertNil(imported.stagingSparse)
        let noNight = row(sleep: false, steps: 5000)
            .fillingNilFields(from: row(sleep: true, longWakes: 4, onset: 40, sparse: true))
        XCTAssertEqual(noNight.longWakes, 4)
        XCTAssertEqual(noNight.sleepOnsetMin, 40)
        XCTAssertEqual(noNight.stagingSparse, true)
    }

    func testTakingSleepFieldsMovesTheFactsAndClearingDropsThem() {
        let taken = row(sleep: true).takingSleepFields(from: row(sleep: true, longWakes: 1, onset: 5, sparse: false))
        XCTAssertEqual(taken.longWakes, 1)
        XCTAssertEqual(taken.sleepOnsetMin, 5)
        XCTAssertEqual(taken.stagingSparse, false)
        let cleared = row(sleep: true, longWakes: 1, onset: 5, sparse: true).clearingSleepFields()
        XCTAssertNil(cleared.longWakes)
        XCTAssertNil(cleared.sleepOnsetMin)
        XCTAssertNil(cleared.stagingSparse)
    }

    func testAnEditedNightDropsItsWakeFactsAndKeepsTheMotionFlag() throws {
        let original = row(sleep: true, longWakes: 3, onset: 25, sparse: true)
        let edited = original.with(totalSleepMin: 400, efficiency: 0.92, deepMin: 70, remMin: 90, lightMin: 240)
        XCTAssertNil(edited.longWakes)
        XCTAssertNil(edited.sleepOnsetMin)
        XCTAssertEqual(edited.stagingSparse, true)
        let aggregate = try XCTUnwrap(SleepStageTotals.dailyAggregate([
            "{\"light\":240,\"deep\":70,\"rem\":90,\"awake\":30}",
        ]))
        let fromStages = original.takingEditedSleepFields(from: aggregate)
        XCTAssertNil(fromStages.longWakes)
        XCTAssertNil(fromStages.sleepOnsetMin)
        XCTAssertEqual(fromStages.stagingSparse, true)
    }

    func testARecoverySubstitutionCarriesTheFacts() {
        let substituted = row(sleep: true, longWakes: 2, onset: 30, sparse: true)
            .with(recovery: 0.5, skinTempDevC: nil, skinTempC: nil)
        XCTAssertEqual(substituted.longWakes, 2)
        XCTAssertEqual(substituted.sleepOnsetMin, 30)
        XCTAssertEqual(substituted.stagingSparse, true)
    }

    /// The activity-file steps merge filled `steps` with a copy written out field by field that forgot the
    /// night facts, so the screens scored that day's Rest without the penalties the pass charged.
    func testActivityFileStepsKeepEveryOtherField() {
        let night = DailyMetric(day: "2026-12-15", totalSleepMin: 420, efficiency: 0.9, deepMin: 80, remMin: 100,
                                lightMin: 240, disturbances: 6, restingHr: 50, avgHrv: 70, recovery: 66,
                                strain: 9.5, exerciseCount: 1, spo2Pct: 96, skinTempDevC: 0.2, respRateBpm: 14,
                                steps: nil, activeKcalEst: 450, spo2Red: 1, spo2Ir: 2, avgSdnn: 55,
                                energyCoverageSeconds: 80_000, skinTempC: 33.1, sleepHrOnly: false,
                                longWakes: 3, sleepOnsetMin: 40, stagingSparse: true)
        let file = DailyMetric(day: "2026-12-15", totalSleepMin: nil, efficiency: nil, deepMin: nil, remMin: nil,
                               lightMin: nil, disturbances: nil, restingHr: nil, avgHrv: nil, recovery: nil,
                               strain: nil, exerciseCount: nil, steps: 8200)
        let merged = StoreReader.mergeActivityFileSteps(into: [night], [file])
        XCTAssertEqual(merged, [night.with(steps: 8200)])
        XCTAssertEqual(merged.first?.longWakes, 3)
        XCTAssertEqual(merged.first?.sleepOnsetMin, 40)
        XCTAssertEqual(merged.first?.stagingSparse, true)
        XCTAssertEqual(merged.first?.avgSdnn, 55)
        // Every stored field but `steps`, by reflection, so a field added later cannot be dropped silently.
        let before = Mirror(reflecting: night).children, after = Mirror(reflecting: night.with(steps: 8200)).children
        XCTAssertEqual(before.count, after.count)
        for (old, new) in zip(before, after) where old.label != "steps" {
            XCTAssertEqual(String(describing: old.value), String(describing: new.value), old.label ?? "?")
        }
    }
}
