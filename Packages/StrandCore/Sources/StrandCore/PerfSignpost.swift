import Foundation
#if canImport(os)
import os
#endif

/// Named intervals for the background work that competes with the screens: the dashboard refresh, today's
/// activity refresh, the live Effort score, the widget and watch publishes, the Apple Health sync.
///
/// They show in Instruments (the "Points of Interest" and os_signpost instruments, subsystem `NOOP`, category
/// `Performance`) beside the Time Profiler, so a device trace says which of them ran during a hitch and for how
/// long. Nothing is logged or stored: with no recording attached an interval costs a check and nothing more.
public enum PerfSignpost {
    #if canImport(os)
    private static let signposter = OSSignposter(subsystem: "NOOP", category: "Performance")
    #endif

    /// An open interval; `end()` closes it. For a function that times its whole body with one `defer`.
    public struct Interval {
        #if canImport(os)
        fileprivate let name: StaticString
        fileprivate let state: OSSignpostIntervalState
        #endif

        public func end() {
            #if canImport(os)
            PerfSignpost.signposter.endInterval(name, state)
            #endif
        }
    }

    /// Opens an interval called `name`.
    public static func begin(_ name: StaticString) -> Interval {
        #if canImport(os)
        return Interval(name: name, state: signposter.beginInterval(name))
        #else
        return Interval()
        #endif
    }

    /// Runs `body` inside an interval called `name`.
    public static func interval<T>(_ name: StaticString, _ body: () async throws -> T) async rethrows -> T {
        #if canImport(os)
        let state = signposter.beginInterval(name)
        defer { signposter.endInterval(name, state) }
        #endif
        return try await body()
    }
}
