import XCTest
import WhoopStore
@testable import Strand

/// The one resolver behind every page's staging caveats (`SleepView.stagingNotes`): the classic Sleep tab, the
/// classic Today stage card and the iPhone Sleep head read it, so a night cannot carry a caveat on one and not on
/// another. The parts it combines have their own tests (`SleepSparseStagingNoteTests`,
/// `SleepStagingConfidenceTests`); these pin the combination on whole nights.
final class SleepStagingNotesTests: XCTestCase {

    private let onset = 1_797_289_000

    private func night(asleepMin: Double, deep: Double, rem: Double, sparse: Bool?) -> Night {
        let wake = onset + Int((asleepMin + 10) * 60)
        let block = CachedSleepSession(startTs: onset, endTs: wake, efficiency: nil, restingHr: nil, avgHrv: nil,
                                       stagesJSON: nil, userEdited: false, startTsAdjusted: nil,
                                       stagingSparse: sparse)
        var n = Night(session: block,
                      stages: Stages(awake: 10, light: asleepMin - deep - rem, deep: deep, rem: rem))
        n.sourceBlocks = [block]
        return n
    }

    func testAWellStagedNightWithFullMotionHasNoNotes() {
        let notes = SleepView.stagingNotes(night(asleepMin: 420, deep: 80, rem: 100, sparse: false),
                                           typicalAsleepMin: 430)
        XCTAssertTrue(notes.isEmpty)
    }

    func testASparseNightOfUsualLengthGetsTheQuietFootnote() {
        let notes = SleepView.stagingNotes(night(asleepMin: 353, deep: 86, rem: 109, sparse: true),
                                           typicalAsleepMin: 400)
        XCTAssertEqual(notes.sparse, .subtle)
        XCTAssertFalse(notes.lowConfidence)
        XCTAssertNil(notes.partialCoverage)
        XCTAssertFalse(notes.isEmpty)
    }

    func testASparseNightThatReadsShortSaysItMayBeIncomplete() {
        let notes = SleepView.stagingNotes(night(asleepMin: 200, deep: 40, rem: 50, sparse: true),
                                           typicalAsleepMin: 420)
        XCTAssertEqual(notes.sparse, .prominent)
    }

    func testAnImportedNightIsNeverFlagged() {
        // An imported night carries no sparse flag (nil): unknown, not sparse.
        let notes = SleepView.stagingNotes(night(asleepMin: 200, deep: 40, rem: 50, sparse: nil),
                                           typicalAsleepMin: 420)
        XCTAssertTrue(notes.isEmpty)
    }
}
