import Foundation

/// Notices when the keyboard tap is alive on paper but hears nothing.
///
/// 2026-12-22: Katib started 19 s after a reboot. The tap was created and reported enabled, yet not one
/// key reached it for over 10 minutes, so every shortcut was dead until Katib was restarted. macOS keeps its own
/// clock of the last hardware key press; when that clock moves and the tap saw nothing, the tap is deaf.
struct DeafTapDetector {
    /// A single miss can be a key macOS keeps for itself, so wait for a few.
    static let missesNeeded = 3
    /// Taps also go quiet while a password is typed, and rebuilding a tap over and over has frozen the
    /// keyboard before (build-app.sh), so rebuild rarely and give up until a key arrives.
    static let minimumGap: TimeInterval = 60
    static let maxRebuilds = 3

    private var lastHeard: TimeInterval
    private var lastMissedPress: TimeInterval = 0
    private var misses = 0
    private var rebuilds = 0
    private var lastRebuild: TimeInterval = -.infinity

    init(now: TimeInterval) { lastHeard = now }

    mutating func heardKey(at now: TimeInterval) {
        lastHeard = now
        misses = 0
        rebuilds = 0
    }

    /// Call on a timer. `sincePress` is how long ago macOS saw a hardware key press. True: rebuild the tap.
    mutating func shouldRebuild(now: TimeInterval, sincePress: TimeInterval) -> Bool {
        let press = now - sincePress
        guard press > lastHeard + 0.5, press > lastMissedPress + 0.5 else { return false }
        lastMissedPress = press
        misses += 1
        guard misses >= Self.missesNeeded, rebuilds < Self.maxRebuilds,
              now - lastRebuild >= Self.minimumGap else { return false }
        misses = 0
        rebuilds += 1
        lastRebuild = now
        return true
    }
}
