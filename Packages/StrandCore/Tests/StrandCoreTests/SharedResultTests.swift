import XCTest
@testable import StrandCore

@MainActor
final class SharedResultTests: XCTestCase {
    /// Counts the runs and holds each one until the test lets it finish.
    @MainActor
    private final class Counter {
        var runs = 0
        var gate: CheckedContinuation<Void, Never>?
        var held = false

        func run(_ value: Int) async -> Int {
            runs += 1
            if held { await withCheckedContinuation { gate = $0 } }
            return value
        }

        func release() {
            gate?.resume()
            gate = nil
        }
    }

    func testAnEqualKeyReusesTheStoredResult() async {
        let shared = SharedResult<String, Int>()
        let counter = Counter()
        let first = await shared.value(for: "a") { await counter.run(1) }
        let second = await shared.value(for: "a") { await counter.run(2) }
        XCTAssertEqual(first, 1)
        XCTAssertEqual(second, 1, "the stored result is returned")
        XCTAssertEqual(counter.runs, 1)
    }

    func testReadersThatArriveDuringARunWaitForIt() async {
        let shared = SharedResult<String, Int>()
        let counter = Counter()
        counter.held = true
        async let first = shared.value(for: "a") { await counter.run(1) }
        async let second = shared.value(for: "a") { await counter.run(2) }
        // Let both readers reach the shared run before it finishes.
        while counter.gate == nil { await Task.yield() }
        for _ in 0..<10 { await Task.yield() }
        counter.release()
        let values = await [first, second]
        XCTAssertEqual(values, [1, 1])
        XCTAssertEqual(counter.runs, 1, "the second reader did not start a run of its own")
    }

    func testADifferentKeyComputesAgainAndReplacesTheResult() async {
        let shared = SharedResult<String, Int>()
        let counter = Counter()
        _ = await shared.value(for: "a") { await counter.run(1) }
        let changed = await shared.value(for: "b") { await counter.run(2) }
        let again = await shared.value(for: "b") { await counter.run(3) }
        let back = await shared.value(for: "a") { await counter.run(4) }
        XCTAssertEqual([changed, again, back], [2, 2, 4])
        XCTAssertEqual(counter.runs, 3, "only one result is kept")
    }

    func testANilKeySharesNothing() async {
        let shared = SharedResult<String, Int>()
        let counter = Counter()
        _ = await shared.value(for: nil) { await counter.run(1) }
        _ = await shared.value(for: nil) { await counter.run(2) }
        XCTAssertEqual(counter.runs, 2)
    }

    func testResetForgetsTheResult() async {
        let shared = SharedResult<String, Int>()
        let counter = Counter()
        _ = await shared.value(for: "a") { await counter.run(1) }
        shared.reset()
        let after = await shared.value(for: "a") { await counter.run(2) }
        XCTAssertEqual(after, 2)
    }
}
