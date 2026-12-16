import Foundation

// DayReserve.swift — an EXPERIMENTAL, unvalidated read of how much of the morning's recovery is left as the day goes
// on: it starts at the morning's Charge, runs down with stressed hours, active hours and the plain cost of being
// awake, and comes back a little in calm hours. Shown only behind the "Day reserve" switch in Lab.
//
// It is a re-reading of numbers the app already has, not a new measurement: Charge (overnight HRV, resting HR and
// sleep), the hour-by-hour stress proxy (`DaytimeStress`, from heart rate) and today's Effort. Nothing here is
// stored, nothing feeds Charge, Effort, Rest, the training advice or illness signals, and no rate below has been
// fitted to a reference: there is no independent measure of "energy left" to fit it to. The rates are chosen so
// that a calm desk day ends a little under its start, a hard training day ends low, and a stressful day without
// training ends between the two. Treat every number as a sketch until it is compared with how people feel.
//
// The same inputs always give the same curve (no clock read, no randomness), so Android can reach it through the
// core unchanged.

public enum DayReserve {

    // MARK: - Rates (points of reserve, on the 0–100 scale, per hour)

    /// The plain cost of an awake hour that has no reading, or a calm one before its recharge.
    public static let awakeDrainPerHour: Double = 1.5
    /// What a calm hour (stress under `calmCeiling`) gives back, on top of cancelling the awake cost.
    public static let calmRechargePerHour: Double = 2.0
    /// Stress levels (0–3, `DaytimeStress`) under this count as calm.
    public static let calmCeiling: Double = 1.0
    /// The extra drain per stress point above `calmCeiling`: a level of 2 costs 4 points an hour more than awake,
    /// a level of 3 (the scale's top) costs 8.
    public static let stressDrainPerLevel: Double = 4.0
    /// How much of today's Effort (0–100 scale) the day's active hours take out of the reserve. An Effort of 70
    /// takes 28 points.
    public static let effortShare: Double = 0.4

    // MARK: - Inputs and output

    /// One waking hour of today.
    public struct Hour: Equatable, Sendable {
        /// Unix seconds at the start of the hour.
        public let startTs: Int
        /// The hour's stress level (0–3), nil when the hour has no reading or was left out as activity.
        public let stress: Double?
        /// True when the hour was left unscored because the wearer was moving (`DaytimeStress.HourPoint
        /// .maskedForActivity`): it carries a share of today's Effort instead of a stress cost.
        public let active: Bool
        /// The hour's mean heart rate, used only to share Effort among active hours; nil when unknown.
        public let meanHR: Double?

        public init(startTs: Int, stress: Double?, active: Bool, meanHR: Double? = nil) {
            self.startTs = startTs
            self.stress = stress
            self.active = active
            self.meanHR = meanHR
        }
    }

    /// One point of the curve: the reserve at the END of an hour.
    public struct Point: Equatable, Sendable {
        public let ts: Int
        public let level: Double
    }

    public struct Result: Equatable, Sendable {
        /// The morning's starting value.
        public let start: Double
        /// The curve, oldest first: the start at the first hour's start, then one point per hour.
        public let points: [Point]
        /// The reserve now (the last point), or the start when there is no hour yet.
        public var current: Double { points.last?.level ?? start }
    }

    // MARK: - The read

    /// The day's reserve. `charge` is the morning's Charge (0–100); `hours` are today's waking hours, in any order
    /// (hours before `wakeTs` are ignored); `effort100` is today's Effort on the 0–100 scale so far.
    ///
    /// Returns nil without a Charge: the reserve is a reading of the morning's recovery and has no start of its own.
    public static func compute(charge: Double?, wakeTs: Int?, hours: [Hour], effort100: Double?) -> Result? {
        guard let charge, charge.isFinite else { return nil }
        let start = clamp(charge)
        let wake = wakeTs ?? Int.min
        let day = hours.filter { $0.startTs + 3_600 > wake }.sorted { $0.startTs < $1.startTs }
        guard let first = day.first else { return Result(start: start, points: []) }

        let effortDrain = max(0, effort100 ?? 0) * effortShare
        let shares = effortShares(day)

        var level = start
        var points = [Point(ts: max(first.startTs, wakeTs ?? first.startTs), level: start)]
        for (index, hour) in day.enumerated() {
            level -= awakeDrainPerHour
            if let stress = hour.stress {
                if stress < calmCeiling {
                    level += awakeDrainPerHour + calmRechargePerHour * (calmCeiling - stress) / calmCeiling
                } else {
                    level -= stressDrainPerLevel * (stress - calmCeiling)
                }
            }
            level -= effortDrain * shares[index]
            level = clamp(level)
            points.append(Point(ts: hour.startTs + 3_600, level: level))
        }
        return Result(start: start, points: points)
    }

    /// How today's Effort is spread over the hours: over the active hours by how far their heart rate rose
    /// (equally when it is unknown), or over every hour evenly when none was active, so a day's Effort always
    /// lands somewhere. The shares add up to 1, or are all 0 for an empty day.
    static func effortShares(_ hours: [Hour]) -> [Double] {
        guard !hours.isEmpty else { return [] }
        let active = hours.indices.filter { hours[$0].active }
        guard !active.isEmpty else { return Array(repeating: 1 / Double(hours.count), count: hours.count) }
        let weights = active.map { index -> Double in
            guard let hr = hours[index].meanHR, hr.isFinite else { return 1 }
            return max(1, hr - 60)
        }
        let total = weights.reduce(0, +)
        var shares = Array(repeating: 0.0, count: hours.count)
        for (slot, index) in active.enumerated() { shares[index] = weights[slot] / total }
        return shares
    }

    static func clamp(_ value: Double) -> Double { min(100, max(0, value)) }
}
