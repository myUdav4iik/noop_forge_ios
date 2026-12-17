import XCTest
@testable import StrandCore

final class HealthForegroundWindowTests: XCTestCase {
    private let calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }()

    private func date(_ day: Int, _ hour: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    func testTheFirstReturnOfALaunchReadsTheFullWindow() {
        XCTAssertEqual(HealthForegroundWindow.days(now: date(17, 12), lastFullAt: nil, lastSyncAt: nil,
                                                   calendar: calendar), 30)
        XCTAssertEqual(HealthForegroundWindow.days(now: date(17, 12), lastFullAt: nil, lastSyncAt: date(17, 11),
                                                   calendar: calendar), 30, "no full pass on this run yet")
    }

    func testAReturnSoonAfterAFullPassReadsTheLastTwoDaysAndToday() {
        XCTAssertEqual(HealthForegroundWindow.days(now: date(17, 12), lastFullAt: date(17, 10),
                                                   lastSyncAt: date(17, 11), calendar: calendar), 2)
    }

    func testTheWindowReachesBackPastTheLastSyncsDay() {
        // A full pass late in the evening, the next return after midnight: the last sync's day and the one
        // before it are read again.
        XCTAssertEqual(HealthForegroundWindow.days(now: date(18, 1), lastFullAt: date(17, 22),
                                                   lastSyncAt: date(17, 22), calendar: calendar), 3)
    }

    func testAnOldFullPassReadsTheFullWindowAgain() {
        XCTAssertEqual(HealthForegroundWindow.days(now: date(17, 18), lastFullAt: date(17, 11),
                                                   lastSyncAt: date(17, 17), calendar: calendar), 30)
    }

    func testAClockThatMovedBackReadsTheFullWindow() {
        XCTAssertEqual(HealthForegroundWindow.days(now: date(17, 9), lastFullAt: date(17, 10),
                                                   lastSyncAt: date(17, 10), calendar: calendar), 30)
        XCTAssertEqual(HealthForegroundWindow.days(now: date(17, 12), lastFullAt: date(17, 10),
                                                   lastSyncAt: date(17, 13), calendar: calendar), 30)
    }
}
