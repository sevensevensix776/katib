import XCTest
@testable import KatibCore

final class DeafTapDetectorTests: XCTestCase {
    /// One key press every 2 s; returns the times a rebuild was asked for.
    private func rebuilds(_ d: inout DeafTapDetector, from start: Int, to end: Int, heard: Bool) -> [Int] {
        stride(from: start, through: end, by: 2).filter { t in
            if heard { d.heardKey(at: Double(t) - 0.2) }
            return d.shouldRebuild(now: Double(t), sincePress: 0.2)
        }
    }

    func testKeysThatNeverArriveRebuildTheTap() {
        var d = DeafTapDetector(now: 0)
        XCTAssertEqual(rebuilds(&d, from: 2, to: 10, heard: false), [6])
    }

    func testAWorkingTapIsLeftAlone() {
        var d = DeafTapDetector(now: 0)
        XCTAssertEqual(rebuilds(&d, from: 2, to: 600, heard: true), [])
    }

    func testNobodyTypingIsNotDeafness() {
        var d = DeafTapDetector(now: 0)
        for t in 1...600 { XCTAssertFalse(d.shouldRebuild(now: Double(t), sincePress: Double(t) + 5)) }
    }

    func testRebuildsAreRareAndStop() {
        var d = DeafTapDetector(now: 0)
        let times = rebuilds(&d, from: 2, to: 1000, heard: false)
        XCTAssertEqual(times.count, 3)
        for (a, b) in zip(times, times.dropFirst()) { XCTAssertGreaterThanOrEqual(b - a, 60) }
        d.heardKey(at: 1001)
        XCTAssertEqual(rebuilds(&d, from: 1004, to: 1012, heard: false).count, 1)
    }
}
