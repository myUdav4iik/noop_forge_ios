import XCTest
@testable import StrandAnalytics

final class GarminStyleStressTests: XCTestCase {
    private let t0 = 1_765_700_000

    private func hour(_ h: Int, level: Double?) -> DaytimeStress.HourPoint {
        DaytimeStress.HourPoint(hour: h, startTs: t0 + h * 3_600, level: level,
                                meanHR: nil, rmssd: nil, maskedForActivity: level == nil)
    }

    // MARK: - scale

    func testScaleSpansTheWholeRange() {
        XCTAssertEqual(GarminStyleStress.scale(level: 0), 0)
        XCTAssertEqual(GarminStyleStress.scale(level: 3), 100)
        XCTAssertEqual(GarminStyleStress.scale(level: 1.5), 50)
    }

    func testScaleClampsOutOfRange() {
        XCTAssertEqual(GarminStyleStress.scale(level: -1), 0)
        XCTAssertEqual(GarminStyleStress.scale(level: 4), 100)
    }

    func testScaleTracksAVaryingInput() {
        // A warmer day must read strictly higher, not the same — the property DaytimeStress itself
        // was reworked to guarantee, carried through the re-scale.
        XCTAssertLessThan(GarminStyleStress.scale(level: 0.9),
                          GarminStyleStress.scale(level: 1.8))
    }

    // MARK: - bands

    func testBandQuartersWithTiesGoingLow() {
        XCTAssertEqual(GarminStyleStress.Band.forValue(0), .rest)
        XCTAssertEqual(GarminStyleStress.Band.forValue(25), .rest)
        XCTAssertEqual(GarminStyleStress.Band.forValue(26), .low)
        XCTAssertEqual(GarminStyleStress.Band.forValue(50), .low)
        XCTAssertEqual(GarminStyleStress.Band.forValue(51), .medium)
        XCTAssertEqual(GarminStyleStress.Band.forValue(75), .medium)
        XCTAssertEqual(GarminStyleStress.Band.forValue(76), .high)
        XCTAssertEqual(GarminStyleStress.Band.forValue(100), .high)
    }

    // MARK: - from(Result)

    func testEmptyStressGivesNoValue() {
        let r = GarminStyleStress.from(.empty)
        XCTAssertNil(r.dayValue)
        XCTAssertNil(r.dayBand)
        XCTAssertNil(r.peakValue)
        XCTAssertEqual(r.timeline, [])
    }

    func testDayValueAndBandFromMean() {
        let peak = hour(14, level: 2.4)
        let src = DaytimeStress.Result(hours: [hour(9, level: 0.6), peak],
                                       sustainedHigh: false, sustainedRun: 0,
                                       dayMean: 1.5, peak: peak,
                                       highStressMinutes: 60)
        let r = GarminStyleStress.from(src)
        XCTAssertEqual(r.dayValue, 50)
        XCTAssertEqual(r.dayBand, .low)        // 50 ties low
        XCTAssertEqual(r.peakValue, 80)        // 2.4 / 3 * 100
        XCTAssertEqual(r.highStressMinutes, 60)
    }

    func testTimelineDropsUnscoredPointsAndBandsTheRest() {
        let src = DaytimeStress.Result(hours: [], sustainedHigh: false, sustainedRun: 0,
                                       dayMean: nil, peak: nil,
                                       timeline: [hour(8, level: nil),   // dropped
                                                  hour(9, level: 0.3),   // 10 -> rest
                                                  hour(13, level: 2.7)]) // 90 -> high
        let r = GarminStyleStress.from(src)
        XCTAssertEqual(r.timeline.count, 2)
        XCTAssertEqual(r.timeline[0].value, 10)
        XCTAssertEqual(r.timeline[0].band, .rest)
        XCTAssertEqual(r.timeline[1].value, 90)
        XCTAssertEqual(r.timeline[1].band, .high)
    }
}
