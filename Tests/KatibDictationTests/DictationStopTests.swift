import XCTest
import AVFoundation
@testable import KatibDictation

/// Order of effects on key-up, with a fake analyzer. Proves the sequence, not
/// the recognizer: tail first, audio stop, input finish, finalize, await.
@MainActor
final class DictationStopTests: XCTestCase {
    final class Log: @unchecked Sendable {
        private let lock = NSLock()
        private var items: [String] = []
        func add(_ s: String) { lock.lock(); items.append(s); lock.unlock() }
        var all: [String] { lock.lock(); defer { lock.unlock() }; return items }
    }

    func testTailThenStopThenFinalizeInOrder() async {
        let log = Log()
        let outcome = await DictationStop.run(tailMs: 250, steps: .init(
            sleep: { ms in log.add("sleep \(ms)"); if ms > 500 { try? await Task.sleep(for: .seconds(2)) } },
            stopAudio: { log.add("stopAudio") },
            finishInput: { log.add("finishInput") },
            finalize: { log.add("finalize") },
            awaitResults: { log.add("awaitResults") }
        ))
        XCTAssertEqual(log.all.filter { $0 != "sleep 600" }, ["sleep 250", "stopAudio", "finishInput", "finalize", "awaitResults"])
        XCTAssertTrue(outcome.finalizedInTime)
    }

    func testZeroTailSkipsSleep() async {
        let log = Log()
        _ = await DictationStop.run(tailMs: 0, steps: .init(
            sleep: { ms in log.add("sleep \(ms)") },
            stopAudio: { log.add("stopAudio") },
            finishInput: { log.add("finishInput") },
            finalize: {},
            awaitResults: {}
        ))
        XCTAssertEqual(log.all.first, "stopAudio")
    }

    /// A finalize that never returns must not hold the paste open.
    func testHungFinalizeTimesOut() async {
        let start = Date()
        let outcome = await DictationStop.run(tailMs: 0, finalizeTimeoutMs: 100, steps: .init(
            sleep: { ms in try? await Task.sleep(for: .milliseconds(ms)) },
            stopAudio: {},
            finishInput: {},
            finalize: { try? await Task.sleep(for: .seconds(30)) },
            awaitResults: {}
        ))
        XCTAssertFalse(outcome.finalizedInTime)
        XCTAssertLessThan(Date().timeIntervalSince(start), 1.0)
    }

    func testFinalizeErrorFallsBack() async {
        struct Boom: Error {}
        let outcome = await DictationStop.run(tailMs: 0, steps: .init(
            sleep: { _ in try? await Task.sleep(for: .seconds(5)) },
            stopAudio: {}, finishInput: {},
            finalize: { throw Boom() },
            awaitResults: {}
        ))
        XCTAssertFalse(outcome.finalizedInTime)
        XCTAssertNotNil(outcome.finalizeError)
    }
}

/// Real SpeechAnalyzer on a generated clip whose last word ends at key-up.
/// Skips when the on-device speech model is not installed.
@MainActor
final class DictationReplayTests: XCTestCase {
    func makeClip(_ phrase: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("katib-\(UUID().uuidString).aiff")
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/say")
        p.arguments = ["-v", "Samantha", "-o", url.path, phrase]
        try p.run(); p.waitUntilExit()
        return url
    }

    /// Release lands while the last 200 ms are still in the mic path.
    /// Old stop: those frames never arrive, the word is cut. New stop: the
    /// 250 ms tail lets them in, finalize emits the full word.
    func testLastWordSurvivesTailAndFinalize() async throws {
        let clip = try makeClip("Please send it to me tomorrow")
        defer { try? FileManager.default.removeItem(at: clip) }
        let t = StreamingTranscriber()
        let lag = 250
        let legacy = try await t.replay(fileURL: clip, stop: .legacyPoll, micLagMs: lag)
        let fixed = try await t.replay(fileURL: clip, stop: .finalize, tailMs: 250, micLagMs: lag)
        print("REPLAY legacy: '\(legacy.text)' \(legacy.msAfterRelease)ms")
        print("REPLAY fixed:  '\(fixed.text)' \(fixed.msAfterRelease)ms finalized=\(fixed.finalizedInTime)")
        XCTAssertFalse(legacy.text.lowercased().hasSuffix("tomorrow"), "repro: legacy should cut the last word, got '\(legacy.text)'")
        XCTAssertTrue(fixed.text.lowercased().hasSuffix("tomorrow"), "fixed stop lost the last word: '\(fixed.text)'")
        XCTAssertTrue(fixed.finalizedInTime)
    }
}
