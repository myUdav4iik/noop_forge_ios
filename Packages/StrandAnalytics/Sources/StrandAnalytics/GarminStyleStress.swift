import Foundation

// GarminStyleStress.swift — a Garmin-style 0–100 all-day Stress reading, re-scaled from the stress
// proxy NOOP already computes (`DaytimeStress`). PURELY ADDITIVE and display-only: it reads the same
// 0–3 hourly levels the Stress monitor shows and re-expresses them on Garmin's familiar 0–100 scale
// with its four bands (Rest / Low / Medium / High). Nothing here is stored, nothing feeds Charge,
// Effort, Rest, sleep, the training advice or any illness signal, and no constant below is fitted to
// Garmin's own numbers — there is no Garmin reference in the tree to fit to. It is Garmin's *shape*,
// not Garmin's *value*: a day that reads "medium" here is NOOP's own stress proxy expressed the way
// Garmin would band it, nothing more.
//
// Scale choice: NOOP's proxy is 0–3 (0 calm · 1 calm/medium edge · 2 high edge · 3 top). Garmin's
// all-day Stress is 0–100 in four equal quarters. The map is the plain linear `level / 3 * 100`,
// clamped and rounded, so the whole 0–3 range uses the whole 0–100 range and the quarter bands fall
// at 25 / 50 / 75. The native calm/high edges (1 and 2 → 33 and 67) still live in `DaytimeStress`
// for every flag and suggestion; this file only re-dresses the number for a Garmin-style readout.
//
// The same inputs always give the same value (no clock read, no randomness), so it is a pure function
// of the `DaytimeStress.Result` the caller already built.

public enum GarminStyleStress {

    // MARK: - Bands

    /// Garmin's four all-day stress bands, by the 0–100 quarter the value falls in.
    public enum Band: String, Equatable, Sendable, CaseIterable {
        /// 0–25: rest / recovery.
        case rest
        /// 26–50: low stress.
        case low
        /// 51–75: medium stress.
        case medium
        /// 76–100: high stress.
        case high

        /// The band a 0–100 value falls in. Ties go to the lower band (25 is `rest`, 50 is `low`).
        public static func forValue(_ value: Int) -> Band {
            switch value {
            case ..<26: return .rest
            case ..<51: return .low
            case ..<76: return .medium
            default: return .high
            }
        }
    }

    // MARK: - Output

    /// A Garmin-style stress read for the day.
    public struct Result: Equatable, Sendable {
        /// All-day stress on 0–100, re-scaled from the day's mean scored level. nil when no hour was
        /// scorable (the honest "calibrating / no reading" edge, never a fabricated 0).
        public let dayValue: Int?
        /// The band `dayValue` falls in, or nil when `dayValue` is nil.
        public let dayBand: Band?
        /// Peak hour on 0–100, re-scaled from the highest scored `level`, or nil.
        public let peakValue: Int?
        /// Minutes spent in high stress, carried straight through from `DaytimeStress` (its
        /// Oura-comparable "time in high stress"). 0 when none.
        public let highStressMinutes: Int
        /// Per-point 0–100 timeline, one entry per scorable point of `DaytimeStress.timeline`,
        /// earliest → latest. Unscored points (no data / masked as activity) are dropped, so the
        /// caller draws a gapped line rather than inventing calm.
        public let timeline: [Point]

        public init(dayValue: Int?, dayBand: Band?, peakValue: Int?,
                    highStressMinutes: Int, timeline: [Point]) {
            self.dayValue = dayValue
            self.dayBand = dayBand
            self.peakValue = peakValue
            self.highStressMinutes = highStressMinutes
            self.timeline = timeline
        }

        /// Empty read — no scorable hours.
        public static let empty = Result(dayValue: nil, dayBand: nil, peakValue: nil,
                                         highStressMinutes: 0, timeline: [])
    }

    /// One point of the 0–100 timeline.
    public struct Point: Equatable, Sendable {
        /// Unix seconds at the start of the bucket this point covers.
        public let startTs: Int
        /// Hour-of-day on the local clock (0–23) of the bucket.
        public let hour: Int
        /// Stress on 0–100 for the bucket.
        public let value: Int
        /// The band `value` falls in.
        public let band: Band

        public init(startTs: Int, hour: Int, value: Int, band: Band) {
            self.startTs = startTs
            self.hour = hour
            self.value = value
            self.band = band
        }
    }

    // MARK: - Scale

    /// Re-scale a 0–3 stress level onto Garmin's 0–100, clamped and rounded to the nearest whole.
    public static func scale(level: Double) -> Int {
        let clamped = min(max(level, 0), 3)
        return Int((clamped / 3 * 100).rounded())
    }

    // MARK: - Compute

    /// Re-dress a `DaytimeStress.Result` as a Garmin-style 0–100 stress read. Pure and deterministic.
    public static func from(_ stress: DaytimeStress.Result) -> Result {
        let day = stress.dayMean.map(scale)
        let peak = stress.peak?.level.map(scale)
        let points: [Point] = stress.timeline.compactMap { point in
            guard let level = point.level else { return nil }
            let value = scale(level: level)
            return Point(startTs: point.startTs, hour: point.hour, value: value,
                         band: Band.forValue(value))
        }
        return Result(dayValue: day,
                      dayBand: day.map(Band.forValue),
                      peakValue: peak,
                      highStressMinutes: stress.highStressMinutes,
                      timeline: points)
    }
}
