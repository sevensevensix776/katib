import XCTest
@testable import KatibCore

final class HealPolicyTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_000_000)

    private func decide(
        seconds: Double = 21.7, buffers: Int = 250, loud: Int = 40,
        results: Int = 0, failures: [Date] = []
    ) -> HealAction {
        HealPolicy.decide(
            audioSeconds: seconds, buffers: buffers, loudBuffers: loud,
            resultCount: results, recentFailures: failures, now: now)
    }

    /// The 2026-12-03 incident: 21.7 s of audio, mic fine, 0 results.
    func testLoudAudioWithNoResultsResets() {
        XCTAssertEqual(decide(), .reset)
    }

    func testSilenceWithNoResultsIsNotAFailure() {
        XCTAssertEqual(decide(loud: 0), .none)
        XCTAssertEqual(decide(loud: 2), .none)  // one cough
    }

    func testAnyResultMeansTheEngineWorks() {
        XCTAssertEqual(decide(results: 1), .none)
    }

    func testShortHoldIsIgnored() {
        XCTAssertEqual(decide(seconds: 1.2, loud: 10), .none)
    }

    func testNoBuffersIsAMicProblemNotASpeechProblem() {
        XCTAssertEqual(decide(buffers: 0, loud: 0), .none)
    }

    func testThirdFailureInWindowGivesUp() {
        let two = [now.addingTimeInterval(-300), now.addingTimeInterval(-60)]
        XCTAssertEqual(decide(failures: two), .giveUp)
        XCTAssertEqual(decide(failures: [two[1]]), .reset)
    }

    func testOldFailuresDoNotCount() {
        let old = [now.addingTimeInterval(-3600), now.addingTimeInterval(-1800)]
        XCTAssertEqual(decide(failures: old), .reset)
    }

    func testIdleRebuildThreshold() {
        XCTAssertFalse(HealPolicy.shouldRebuildIdle(lastActivity: now.addingTimeInterval(-5 * 3600), now: now))
        XCTAssertTrue(HealPolicy.shouldRebuildIdle(lastActivity: now.addingTimeInterval(-7 * 3600), now: now))
    }
}
