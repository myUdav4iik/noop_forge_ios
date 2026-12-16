import XCTest
@testable import WhoopStore

/// v122 (AI-40): the night facts the Rest score charges are stored on the day and read back unchanged, and a
/// row written without them reads them as nil, which the score charges nothing.
final class DailyRestNightFactsTests: XCTestCase {
    private func night(longWakes: Int?, onset: Double?, sparse: Bool?) -> DailyMetric {
        DailyMetric(day: "2026-12-15", totalSleepMin: 353, efficiency: 0.965, deepMin: 86, remMin: 109,
                    lightMin: 158, disturbances: 8, restingHr: 50, avgHrv: 60, recovery: nil, strain: nil,
                    exerciseCount: nil, longWakes: longWakes, sleepOnsetMin: onset, stagingSparse: sparse)
    }

    func testTheNightFactsRoundTrip() async throws {
        let store = try await WhoopStore.inMemory()
        try await store.upsertDailyMetrics([night(longWakes: 3, onset: 27.5, sparse: true)], deviceId: "dev-noop")
        let rows = try await store.dailyMetrics(deviceId: "dev-noop", from: "2026-12-15", to: "2026-12-15")
        let row = try XCTUnwrap(rows.first)
        XCTAssertEqual(row.longWakes, 3)
        XCTAssertEqual(try XCTUnwrap(row.sleepOnsetMin), 27.5, accuracy: 1e-9)
        XCTAssertEqual(row.stagingSparse, true)
        let page = try await store.dailyMetrics(deviceId: "dev-noop", before: "2026-12-16", limit: 1)
        let paged = try XCTUnwrap(page.first)
        XCTAssertEqual(paged, row, "both read paths must carry the facts")
    }

    func testARescoredRowReplacesItsFactsAndNilStaysNil() async throws {
        let store = try await WhoopStore.inMemory()
        try await store.upsertDailyMetrics([night(longWakes: 3, onset: 27.5, sparse: true)], deviceId: "dev-noop")
        try await store.upsertDailyMetrics([night(longWakes: nil, onset: nil, sparse: false)], deviceId: "dev-noop")
        let rows = try await store.dailyMetrics(deviceId: "dev-noop", from: "2026-12-15", to: "2026-12-15")
        let row = try XCTUnwrap(rows.first)
        XCTAssertNil(row.longWakes)
        XCTAssertNil(row.sleepOnsetMin)
        XCTAssertEqual(row.stagingSparse, false)
    }
}
