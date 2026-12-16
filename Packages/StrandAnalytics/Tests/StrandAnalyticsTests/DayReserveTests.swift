import XCTest
@testable import StrandAnalytics

final class DayReserveTests: XCTestCase {
    private let t0 = 1_765_700_000

    private func hours(_ levels: [Double?], active: Set<Int> = [], hr: [Int: Double] = [:]) -> [DayReserve.Hour] {
        levels.enumerated().map { index, level in
            DayReserve.Hour(startTs: t0 + index * 3_600, stress: level, active: active.contains(index), meanHR: hr[index])
        }
    }

    func testNoChargeGivesNoReserve() {
        XCTAssertNil(DayReserve.compute(charge: nil, wakeTs: nil, hours: hours([0.5]), effort100: 10))
    }

    func testNoHoursYetStaysAtTheStart() {
        let r = DayReserve.compute(charge: 84, wakeTs: nil, hours: [], effort100: nil)
        XCTAssertEqual(r?.current, 84)
        XCTAssertEqual(r?.points, [])
    }

    /// A calm day gives back what being awake costs and a little more, never above 100.
    func testCalmHoursRechargeAndClampAtTheTop() {
        let r = DayReserve.compute(charge: 98, wakeTs: nil, hours: hours(Array(repeating: 0.0, count: 4)), effort100: 0)!
        XCTAssertEqual(r.current, 100, accuracy: 1e-9)
        XCTAssertTrue(zip(r.points, r.points.dropFirst()).allSatisfy { $0.level <= $1.level })
    }

    /// The method must track a varying input: the more stressed the same day, the lower it ends.
    func testMoreStressEndsLower() {
        let calm = DayReserve.compute(charge: 80, wakeTs: nil, hours: hours(Array(repeating: 1.0, count: 10)), effort100: 0)!
        let medium = DayReserve.compute(charge: 80, wakeTs: nil, hours: hours(Array(repeating: 2.0, count: 10)), effort100: 0)!
        let high = DayReserve.compute(charge: 80, wakeTs: nil, hours: hours(Array(repeating: 3.0, count: 10)), effort100: 0)!
        XCTAssertGreaterThan(calm.current, medium.current)
        XCTAssertGreaterThan(medium.current, high.current)
        // Level 1 costs only the awake rate: 10 hours × 1.5.
        XCTAssertEqual(calm.current, 65, accuracy: 1e-9)
        // Level 2 adds 4 an hour: 10 × 5.5.
        XCTAssertEqual(medium.current, 25, accuracy: 1e-9)
        XCTAssertEqual(high.current, 0, accuracy: 1e-9)
    }

    /// Effort comes out of the active hours, by how far their heart rate rose, and in full.
    func testEffortLandsOnActiveHours() {
        let day = hours([nil, nil, nil], active: [1, 2], hr: [1: 160, 2: 110])
        let r = DayReserve.compute(charge: 90, wakeTs: nil, hours: day, effort100: 75)!
        // Three awake hours (4.5) plus 75 × 0.4 = 30 of Effort.
        XCTAssertEqual(r.current, 90 - 4.5 - 30, accuracy: 1e-9)
        let shares = DayReserve.effortShares(day)
        XCTAssertEqual(shares[0], 0)
        XCTAssertEqual(shares[1], 100.0 / 150.0, accuracy: 1e-9)
        XCTAssertEqual(shares.reduce(0, +), 1, accuracy: 1e-9)
    }

    func testEffortWithoutActiveHoursIsSpreadEvenly() {
        let shares = DayReserve.effortShares(hours([0.5, 0.5, 0.5, 0.5]))
        XCTAssertEqual(shares, [0.25, 0.25, 0.25, 0.25])
    }

    func testHoursBeforeWakingAreIgnoredAndOrderDoesNotMatter() {
        let day = hours([0.0, 2.0, 2.0])
        let wake = t0 + 3_600
        let forward = DayReserve.compute(charge: 70, wakeTs: wake, hours: day, effort100: 0)!
        let backward = DayReserve.compute(charge: 70, wakeTs: wake, hours: day.reversed(), effort100: 0)!
        XCTAssertEqual(forward, backward)
        XCTAssertEqual(forward.points.count, 3)
        XCTAssertEqual(forward.points.first?.ts, wake)
        XCTAssertEqual(forward.current, 70 - 2 * 5.5, accuracy: 1e-9)
    }

    func testNeverBelowZero() {
        let r = DayReserve.compute(charge: 10, wakeTs: nil, hours: hours([3, 3, 3], active: [0], hr: [0: 170]), effort100: 100)!
        XCTAssertTrue(r.points.allSatisfy { $0.level >= 0 && $0.level <= 100 })
        XCTAssertEqual(r.current, 0)
    }
}
