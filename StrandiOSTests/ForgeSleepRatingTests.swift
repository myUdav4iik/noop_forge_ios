import XCTest
@testable import NOOP_Staging

/// The line under "How did you sleep?" names only a plain disagreement between the wearer's answer and the score,
/// and never shows without both.
final class ForgeSleepRatingTests: XCTestCase {
    func testNoLineWithoutAnAnswerOrAScore() {
        XCTAssertNil(ForgeSleepRating.disagreement(rating: nil, score: 85))
        XCTAssertNil(ForgeSleepRating.disagreement(rating: 1, score: nil))
    }

    func testPoorlyBesideAHighScoreIsNamed() {
        let line = try? XCTUnwrap(ForgeSleepRating.disagreement(rating: 1, score: 81.4))
        XCTAssertTrue(line?.contains("81") == true, line ?? "nil")
        XCTAssertNil(ForgeSleepRating.disagreement(rating: 1, score: 69.9), "below 70 a poor night is not a contradiction")
    }

    func testRestedBesideALowScoreIsNamed() {
        XCTAssertNotNil(ForgeSleepRating.disagreement(rating: 3, score: 42))
        XCTAssertNil(ForgeSleepRating.disagreement(rating: 3, score: 50))
    }

    func testOkayNeverDisagrees() {
        XCTAssertNil(ForgeSleepRating.disagreement(rating: 2, score: 5))
        XCTAssertNil(ForgeSleepRating.disagreement(rating: 2, score: 99))
    }
}
