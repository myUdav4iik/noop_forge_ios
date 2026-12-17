import Foundation

/// How many days of Apple Health a return to the app reads again.
///
/// Every return to the foreground used to read the full 30 days: about fifteen aggregate queries, the
/// upserts, the hourly steps and the journal samples over the whole window, then the dashboard refresh
/// behind them, while the wearer was trying to use the app. Little changes between two returns a few
/// minutes apart, and what does change is recent: the observer wakes catch the rest as it arrives. So a
/// return within `fullInterval` of a full pass reads from two days before the last sync instead, which
/// covers the samples a watch hands over late for the last day or two. A full pass still runs on the first
/// return of a launch, and whenever the last one is older than `fullInterval`, so anything a missed wake
/// left behind arrives within that time.
public enum HealthForegroundWindow {
    /// The window a full pass reads.
    public static let fullDays = 30
    /// How long a full pass vouches for the older part of the window.
    public static let fullInterval: TimeInterval = 6 * 3_600
    /// Days read before the last sync's day.
    static let overlapDays = 2

    /// The days to read now. `lastFullAt` is when a sync last covered `fullDays` successfully on this run,
    /// `lastSyncAt` when any sync last succeeded. A clock that moved backwards falls back to a full pass.
    public static func days(now: Date, lastFullAt: Date?, lastSyncAt: Date?,
                            calendar: Calendar = .current) -> Int {
        guard let lastFullAt, let lastSyncAt else { return fullDays }
        let sinceFull = now.timeIntervalSince(lastFullAt)
        guard sinceFull >= 0, sinceFull < fullInterval, lastSyncAt <= now else { return fullDays }
        guard let daysBack = calendar.dateComponents([.day], from: calendar.startOfDay(for: lastSyncAt),
                                                     to: calendar.startOfDay(for: now)).day,
              daysBack >= 0 else { return fullDays }
        return min(fullDays, daysBack + overlapDays)
    }
}
