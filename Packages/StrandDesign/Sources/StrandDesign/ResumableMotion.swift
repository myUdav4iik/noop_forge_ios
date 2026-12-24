import SwiftUI

/// Frames at a steady pace or, while `held`, one frame and no clock behind it. For a drawing that stops for a
/// moment (a page being scrolled) and goes on from there: the view under the timeline stays the same one, so
/// nothing is torn down or flashes. A drawing that is still for good uses no timeline at all.
public struct HoldableFrameSchedule: TimelineSchedule {
    public let interval: TimeInterval
    public let held: Bool

    public init(interval: TimeInterval, held: Bool) {
        self.interval = interval
        self.held = held
    }

    public func entries(from startDate: Date, mode: TimelineScheduleMode) -> AnyIterator<Date> {
        if held { return AnyIterator(CollectionOfOne(startDate).makeIterator()) }
        return AnyIterator(PeriodicTimelineSchedule(from: startDate, by: interval).entries(from: startDate, mode: mode).makeIterator())
    }
}

/// How far an endless slide has come, as a share of one loop (0 up to 1), across any number of stops. A stop
/// keeps the place and the next start goes on from it.
public struct LoopDrift: Equatable {
    private var place: Double = 0
    private var runningSince: Date?

    public init() {}

    public func fraction(at date: Date, loop seconds: Double) -> Double {
        guard let runningSince, seconds > 0 else { return place }
        let moved = place + max(0, date.timeIntervalSince(runningSince)) / seconds
        return moved - moved.rounded(.down)
    }

    public mutating func start(at date: Date, loop seconds: Double) {
        place = fraction(at: date, loop: seconds)
        runningSince = date
    }

    public mutating func hold(at date: Date, loop seconds: Double) {
        place = fraction(at: date, loop: seconds)
        runningSince = nil
    }
}
