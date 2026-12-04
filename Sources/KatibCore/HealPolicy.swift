import Foundation

/// What to do after a dictation ends. Pure decision, no I/O, so each failure
/// mode has a test.
///
/// Incident 2026-12-03: after ~3 days of uptime every dictation delivered
/// audio buffers to SpeechAnalyzer and got 0 results back until Katib was
/// restarted. The signal for "the speech stack is stale" is: we heard real
/// sound (loud buffers) for long enough and the engine returned nothing.
/// Silence with 0 results is a normal empty hold, not a failure.
public enum HealAction: Equatable, Sendable {
    /// Nothing wrong.
    case none
    /// Rebuild the speech stack, tell the user to try again.
    case reset
    /// Too many recent failures: stop resetting, ask the user to restart.
    case giveUp
}

public enum HealPolicy {
    /// Shorter holds are taps and key bounces.
    public static let minAudioSeconds: Double = 1.5
    /// Per-buffer RMS (full scale 1.0) that counts as sound. Room noise on a
    /// MacBook mic sits near 0.002-0.005; speech at arm's length is 0.02+.
    public static let loudRMS: Float = 0.01
    /// A cough or key thump is one or two buffers (85 ms each); speech is more.
    public static let minLoudBuffers = 3
    /// This many failures inside `window` (counting the current one) means a
    /// reset does not fix it.
    public static let maxFailuresInWindow = 3
    public static let window: TimeInterval = 600
    /// Idle time after which the transcriber is rebuilt before the next dictation.
    public static let idleResetAfter: TimeInterval = 6 * 3600

    /// - Parameters:
    ///   - audioSeconds: length of the hold.
    ///   - buffers: audio buffers the tap delivered (0 = mic gave nothing; a
    ///     mic problem, not a speech-stack problem).
    ///   - loudBuffers: buffers whose RMS was at least `loudRMS`.
    ///   - resultCount: results the transcriber emitted, volatile ones included.
    ///   - recentFailures: times of earlier heal-worthy failures.
    public static func decide(
        audioSeconds: Double,
        buffers: Int,
        loudBuffers: Int,
        resultCount: Int,
        recentFailures: [Date],
        now: Date = Date()
    ) -> HealAction {
        guard resultCount == 0,
              buffers > 0,
              audioSeconds >= minAudioSeconds,
              loudBuffers >= minLoudBuffers
        else { return .none }

        let inWindow = recentFailures.filter { now.timeIntervalSince($0) <= window }.count
        return inWindow + 1 >= maxFailuresInWindow ? .giveUp : .reset
    }

    /// True when the transcriber has sat unused long enough to rebuild lazily.
    public static func shouldRebuildIdle(lastActivity: Date, now: Date = Date()) -> Bool {
        now.timeIntervalSince(lastActivity) > idleResetAfter
    }
}
