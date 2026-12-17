import Foundation

/// The key-up -> text sequence, with each side effect injected so tests can
/// drive it with a fake analyzer.
///
/// Two causes of a cut-off last syllable, both fixed here:
///   1. Audio stopped the instant the key came up, dropping the word still in
///      the mic path. `tailMs` keeps capturing a little longer first.
///   2. The old code polled liveText for ~100 ms and never told the analyzer
///      the input had ended, so the last word stayed volatile or unprocessed.
///      Now the input stream is finished and the analyzer finalizes through
///      the end of input; we await its final result (bounded by a timeout).
public enum DictationStop {
    public struct Steps {
        public var sleep: @Sendable (Int) async -> Void
        public var stopAudio: @MainActor () -> Void
        public var finishInput: @MainActor () -> Void
        public var finalize: @Sendable () async throws -> Void
        public var awaitResults: @Sendable () async -> Void

        public init(
            sleep: @escaping @Sendable (Int) async -> Void,
            stopAudio: @escaping @MainActor () -> Void,
            finishInput: @escaping @MainActor () -> Void,
            finalize: @escaping @Sendable () async throws -> Void,
            awaitResults: @escaping @Sendable () async -> Void
        ) {
            self.sleep = sleep
            self.stopAudio = stopAudio
            self.finishInput = finishInput
            self.finalize = finalize
            self.awaitResults = awaitResults
        }
    }

    public struct Outcome: Equatable {
        public var finalizedInTime: Bool
        public var finalizeError: String?
    }

    /// Longest we wait for the analyzer to finalize before using liveText.
    public static let finalizeTimeoutMs = 600

    @MainActor
    public static func run(tailMs: Int, finalizeTimeoutMs: Int = finalizeTimeoutMs, steps: Steps) async -> Outcome {
        if tailMs > 0 { await steps.sleep(tailMs) }
        steps.stopAudio()
        steps.finishInput()

        let finalize = steps.finalize
        let awaitResults = steps.awaitResults
        let sleep = steps.sleep
        // Race (finalize, then drain results) against the timeout. Unstructured
        // tasks and a first-wins gate, so a finalize that never returns cannot
        // hold the stop open past the timeout.
        let gate = OnceGate<(Bool, String?)>()
        let result: (Bool, String?) = await withCheckedContinuation { cont in
            gate.install(cont)
            Task {
                do {
                    try await finalize()
                    await awaitResults()
                    gate.fire((true, nil))
                } catch {
                    gate.fire((false, error.localizedDescription))
                }
            }
            Task {
                await sleep(finalizeTimeoutMs)
                gate.fire((false, nil))
            }
        }
        return Outcome(finalizedInTime: result.0, finalizeError: result.1)
    }
}

/// Resumes a continuation exactly once, from whichever task gets there first.
private final class OnceGate<T: Sendable>: @unchecked Sendable {
    private let lock = NSLock()
    private var cont: CheckedContinuation<T, Never>?
    private var pending: T?
    private var done = false

    func install(_ c: CheckedContinuation<T, Never>) {
        lock.lock(); defer { lock.unlock() }
        if let pending { c.resume(returning: pending) } else { cont = c }
    }

    func fire(_ value: T) {
        lock.lock(); defer { lock.unlock() }
        guard !done else { return }
        done = true
        if let cont { cont.resume(returning: value); self.cont = nil } else { pending = value }
    }
}
