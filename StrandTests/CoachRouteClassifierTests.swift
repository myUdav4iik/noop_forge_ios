import Foundation
import XCTest
@testable import Strand

/// The coach's routing by meaning (`CoachRouteClassifier`), on held-out questions in all ten app languages that
/// the shipped model embedded and that never trained the router (`CoachRouteChecks`).
@MainActor
final class CoachRouteClassifierTests: XCTestCase {
    private func vector(_ base64: String) -> [Float] { CoachRouteClassifier.decodeFloats(base64) }

    private func route(of routing: CoachQuestionRouting?) -> String {
        guard let routing else { return "none" }
        if routing.wantsWorkoutHistory { return "workouts" }
        if routing.historyDays != nil { return "history" }
        if routing.wantsDataCatalog { return "catalog" }
        if routing.wantsPersonalLogs { return "logs" }
        return "none"
    }

    func testTheWeightsCoverEveryRouteAtTheModelsSize() {
        XCTAssertEqual(CoachRouteClassifier.trained.map(\.route), CoachRouteClassifier.Route.allCases)
        for row in CoachRouteClassifier.trained {
            XCTAssertEqual(vector(row.weights).count, CoachRouteClassifier.dimensions, row.route.rawValue)
            XCTAssertTrue(row.bias.isFinite)
        }
    }

    func testNoOrdinaryQuestionOpensATool() {
        let ordinary = CoachRouteChecks.all.filter { $0.route == "none" }
        XCTAssertEqual(ordinary.count, 40)
        for check in ordinary {
            XCTAssertNil(CoachRouteClassifier.routing(for: vector(check.vector)), "\(check.language): \(check.text)")
        }
    }

    func testARoutedQuestionNeverOpensTheWrongTool() {
        for check in CoachRouteChecks.all where check.route != "none" {
            let got = route(of: CoachRouteClassifier.routing(for: vector(check.vector)))
            XCTAssertTrue(got == check.route || got == "none", "\(check.language): \(check.text) went to \(got)")
        }
    }

    /// 36 of 40 when the weights were trained; a little room for float differences between Python and Swift.
    func testMostRoutedQuestionsAreFoundInEveryLanguage() {
        let routed = CoachRouteChecks.all.filter { $0.route != "none" }
        let found = routed.filter { route(of: CoachRouteClassifier.routing(for: vector($0.vector))) == $0.route }
        XCTAssertGreaterThanOrEqual(found.count, 34, "\(found.count) of \(routed.count)")
        let languages = Set(routed.map(\.language))
        XCTAssertEqual(languages.count, 10)
        for language in languages {
            XCTAssertFalse(found.filter { $0.language == language }.isEmpty, "nothing found in \(language)")
        }
    }

    func testEveryRouteIsFoundSomewhere() {
        for name in ["history", "workouts", "catalog", "logs"] {
            let hits = CoachRouteChecks.all.filter {
                $0.route == name && route(of: CoachRouteClassifier.routing(for: vector($0.vector))) == name
            }
            XCTAssertGreaterThanOrEqual(hits.count, 7, name)
        }
    }

    func testAVectorOfTheWrongSizeRoutesNothing() {
        XCTAssertNil(CoachRouteClassifier.classify([0.1, 0.2]))
        XCTAssertNil(CoachRouteClassifier.routing(for: []))
        XCTAssertNil(CoachRouteClassifier.routing(for: [Float](repeating: 0.01, count: 768)))
    }

    func testRoutesSetTheFlagsThePolicyReads() throws {
        func first(_ name: String) throws -> CoachQuestionRouting {
            let hit = CoachRouteChecks.all.first {
                $0.route == name && CoachRouteClassifier.routing(for: vector($0.vector)) != nil
            }
            return try XCTUnwrap(hit.flatMap { CoachRouteClassifier.routing(for: vector($0.vector)) }, name)
        }
        let history = try first("history")
        XCTAssertEqual(history.historyDays, CoachRouteClassifier.nominalHistoryDays)
        XCTAssertFalse(history.wantsWorkoutHistory || history.wantsDataCatalog || history.wantsPersonalLogs)
        let workouts = try first("workouts")
        XCTAssertNotNil(workouts.historyDays)
        XCTAssertTrue(workouts.wantsWorkoutHistory)
        let catalog = try first("catalog")
        XCTAssertNil(catalog.historyDays)
        XCTAssertTrue(catalog.wantsDataCatalog)
        let logs = try first("logs")
        XCTAssertNil(logs.historyDays)
        XCTAssertTrue(logs.wantsPersonalLogs && !logs.wantsDataCatalog)
    }

    func testFloatsDecodeLittleEndian() {
        let values: [Float] = [1, -0.5, 3.25e-3, .greatestFiniteMagnitude]
        var data = Data()
        for v in values { withUnsafeBytes(of: v.bitPattern.littleEndian) { data.append(contentsOf: $0) } }
        XCTAssertEqual(CoachRouteClassifier.decodeFloats(data.base64EncodedString()), values)
        XCTAssertEqual(CoachRouteClassifier.decodeFloats("not base64"), [])
    }

    // The engine-level routing tests (a question the lexicon cannot read routed by meaning, and so on) built the
    // engine through the Android bridge's `CoreCoachData`; they went with that bridge on 2026-12-15.
}

/// The context planner for providers without tools, with the routing by meaning on top.
final class CoachLocalContextPlannerMeaningTests: XCTestCase {
    private func routing(_ name: String) -> CoachQuestionRouting? {
        CoachRouteChecks.all.lazy.filter { $0.route == name }
            .compactMap { CoachRouteClassifier.routing(for: CoachRouteClassifier.decodeFloats($0.vector)) }.first
    }

    func testAQuestionTheWordListsSpeakIsPlannedAsBefore() {
        let question = "How did I sleep last night?"
        XCTAssertEqual(CoachLocalContextPlanner.sections(for: question, meaning: nil, lexiconCovers: true),
                       CoachLocalContextPlanner.sections(for: question))
    }

    func testAnotherLanguageGetsTheEverydayPicture() {
        let sections = CoachLocalContextPlanner.sections(for: "Come ho dormito stanotte?", meaning: nil,
                                                         lexiconCovers: false)
        XCTAssertTrue(sections.isSuperset(of: [.compactBiometrics, .readiness, .detailedBiometrics]))
        XCTAssertFalse(sections.contains(.patterns))
    }

    func testTheMeaningAddsTheSectionsItsRouteNeeds() throws {
        let workouts = try XCTUnwrap(routing("workouts"))
        XCTAssertTrue(CoachLocalContextPlanner.sections(for: "x", meaning: workouts, lexiconCovers: false)
            .isSuperset(of: [.workouts, .planning, .trainingPreferences]))
        let logs = try XCTUnwrap(routing("logs"))
        XCTAssertTrue(CoachLocalContextPlanner.sections(for: "x", meaning: logs, lexiconCovers: false)
            .contains(.patterns))
        let catalog = try XCTUnwrap(routing("catalog"))
        XCTAssertTrue(CoachLocalContextPlanner.sections(for: "x", meaning: catalog, lexiconCovers: false)
            .contains(.conversationMemory))
    }

    func testTheMeaningNeverTakesASectionAway() throws {
        let question = "Should I train hard today? I slept badly and had coffee."
        let before = CoachLocalContextPlanner.sections(for: question)
        for name in ["history", "workouts", "catalog", "logs"] {
            let after = CoachLocalContextPlanner.sections(for: question, meaning: try XCTUnwrap(routing(name)),
                                                          lexiconCovers: true)
            XCTAssertTrue(after.isSuperset(of: before), name)
        }
    }
}
