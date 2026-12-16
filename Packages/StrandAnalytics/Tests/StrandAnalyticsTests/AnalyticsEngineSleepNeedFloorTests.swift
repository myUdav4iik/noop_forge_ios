import XCTest
@testable import StrandAnalytics
import WhoopProtocol
import WhoopStore

/// Public `analyzeDay` contract for degenerate sleep-need inputs, on a provided six-minute light-sleep
/// session: exactly the 0.1 h need floor, so the duration term reads 1 at and below the floor and just under 1
/// above it. (It was 30 seconds until AI-40's steep shortfall made any night that short score no duration at
/// all, which hid the boundary.)
final class AnalyticsEngineSleepNeedFloorTests: XCTestCase {
    private let profile = UserProfile(weightKg: 75, heightCm: 178, age: 30, sex: "male")
    private let day = "2025-06-10"
    private let sessionStart = 1_749_517_200

    private func rest(sleepNeedHours: Double) throws -> Double {
        let provided = SleepSession(
            start: sessionStart,
            end: sessionStart + 360,
            efficiency: 1,
            stages: [StageSegment(start: sessionStart, end: sessionStart + 360, stage: "light")],
            restingHR: nil,
            avgHRV: nil)

        return try XCTUnwrap(AnalyticsEngine.analyzeDay(
            day: day,
            profile: profile,
            sleepNeedHours: sleepNeedHours,
            providedSleep: [provided]
        ).restScore)
    }

    func testSleepNeedUsesPointOneHourFloorAtAndAcrossBoundary() throws {
        let cases: [(need: Double, expectedRest: Double)] = [
            (-1.0, 75.0),
            (0.0, 75.0),
            (0.099, 75.0),
            (0.1, 75.0),
            (0.101, 74.5),   // 50 x 360 / 363.6 + 20 + 0 + 5
        ]

        let actual = try cases.map { try rest(sleepNeedHours: $0.need) }
        XCTAssertEqual(actual, cases.map(\.expectedRest))
    }
}
