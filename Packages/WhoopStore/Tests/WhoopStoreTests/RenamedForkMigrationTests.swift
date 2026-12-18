import XCTest
import GRDB
@testable import WhoopStore

/// A store that ran `v122-daily-rest-night-facts` before it was renumbered `v125-daily-rest-night-facts`
/// (2026-12-18, when it met `v122-food-pot-portions`) must open: the food and settings migrations it lacks
/// run, the night-fact columns are not added a second time, and nothing marks it as an upstream store.
final class RenamedForkMigrationTests: XCTestCase {
    private func temporaryPath() -> String {
        let path = FileManager.default.temporaryDirectory
            .appendingPathComponent("renamed-\(UUID().uuidString).sqlite").path
        addTeardownBlock {
            for suffix in ["", "-wal", "-shm"] { try? FileManager.default.removeItem(atPath: path + suffix) }
        }
        return path
    }

    func testAStoreThatRanTheOldNameOpensAndGetsTheMigrationsItLacks() async throws {
        let path = temporaryPath()
        let queue = try DatabaseQueue(path: path)
        try WhoopStore.makeMigrator().migrate(queue, upTo: "v121-interval-templates-and-laps")
        // What the old migration did on the device, under its old name.
        try await queue.write { db in
            try db.alter(table: "dailyMetric") { t in
                t.add(column: "longWakes", .integer)
                t.add(column: "sleepOnsetMin", .double)
                t.add(column: "stagingSparse", .boolean)
            }
            try db.execute(sql: "INSERT INTO grdb_migrations(identifier) VALUES ('v122-daily-rest-night-facts')")
        }
        try await queue.close()

        let store = try await WhoopStore(path: path)
        let fromUpstream = try await store.openedFromUpstreamMigrations()
        XCTAssertFalse(fromUpstream, "a renamed fork migration must not mark the store as upstream's")

        let reader = try DatabaseQueue(path: path)
        let applied = try await reader.read { db in try Set(String.fetchAll(db, sql: "SELECT identifier FROM grdb_migrations")) }
        for id in ["v122-food-pot-portions", "v123-core-settings", "v124-food-recipe-hidden",
                   "v125-daily-rest-night-facts"] {
            XCTAssertTrue(applied.contains(id), "\(id) must be recorded")
        }
        let columns = try await reader.read { db in try db.columns(in: "dailyMetric").map(\.name) }
        for name in ["longWakes", "sleepOnsetMin", "stagingSparse"] {
            XCTAssertEqual(columns.filter { $0 == name }.count, 1, name)
        }
        let recipeColumns = try await reader.read { db in try db.columns(in: "foodRecipe").map(\.name) }
        XCTAssertTrue(recipeColumns.contains("servingsLeft"))
        XCTAssertTrue(recipeColumns.contains("hidden"))
        _ = store
    }

    func testTheRenumberedMigrationAddsTheColumnsOnAFreshStore() async throws {
        let path = temporaryPath()
        let store = try await WhoopStore(path: path)
        let reader = try DatabaseQueue(path: path)
        let columns = try await reader.read { db in try db.columns(in: "dailyMetric").map(\.name) }
        XCTAssertTrue(["longWakes", "sleepOnsetMin", "stagingSparse"].allSatisfy(columns.contains))
        _ = store
    }
}
