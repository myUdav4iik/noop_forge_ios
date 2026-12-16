#if DEBUG
import Foundation
import WhoopProtocol
import WhoopStore

/// `--demo-heart`, beside `--demo-data`: a heart-rate curve for the demo account, which otherwise holds daily figures
/// but no raw samples, so the Deep Timeline and Today's heart-rate tile have a curve to draw and to be scrolled over
/// (docs/fork/ios-redesign/IMPLEMENTATION_PLAN.md, phases 1–2). One reading every five seconds from two days ago to
/// now: lower through the night, higher in the day, with two walks and an evening session. Synthetic and
/// deterministic, no personal data. Written only while the demo strap has no samples in that window, and a release
/// build has no such argument.
enum DemoHeartSeed {
    static let stepSeconds = 5
    static let days = 2

    /// The samples the seed writes for the window ending at `now`.
    static func samples(now: Date, calendar: Calendar = .current) -> [HRSample] {
        let end = Int(now.timeIntervalSince1970)
        let start = end - days * 86_400
        return stride(from: start - start % stepSeconds, through: end, by: stepSeconds).map { ts in
            HRSample(ts: ts, bpm: bpm(at: Date(timeIntervalSince1970: TimeInterval(ts)), calendar: calendar))
        }
    }

    /// The curve at one moment: a resting level by the hour of the day, then the day's activities, then a small
    /// jitter that repeats exactly for the same second.
    static func bpm(at date: Date, calendar: Calendar = .current) -> Int {
        let parts = calendar.dateComponents([.hour, .minute, .second], from: date)
        let hour = Double(parts.hour ?? 0) + Double(parts.minute ?? 0) / 60 + Double(parts.second ?? 0) / 3600
        var level: Double
        switch hour {
        case ..<7.25, 23.5...:
            // Asleep: lowest in the early hours, rising toward the wake.
            let intoNight = hour >= 23.5 ? hour - 23.5 : hour + 0.5
            level = 56 - 4 * sin(min(intoNight / 7.75, 1) * .pi)
        default:
            level = 68 + 6 * sin((hour - 7.25) / 16.25 * .pi)
        }
        // A walk to work and back, and an evening session.
        for (from, to, extra) in [(8.0, 8.4, 30.0), (17.5, 17.9, 28.0), (18.5, 19.25, 75.0)] where hour >= from && hour < to {
            level += extra * sin((hour - from) / (to - from) * .pi)
        }
        let seconds = Int(date.timeIntervalSince1970)
        let jitter = Double((seconds &* 2_654_435_761) >> 7 & 7) - 3.5
        return Int((level + jitter).rounded())
    }

    /// Writes the curve under the demo strap, unless that window already holds samples.
    @discardableResult
    static func seedIfEmpty(store: WhoopStore, deviceId: String = DemoDataset.deviceId, now: Date = Date()) async -> Int {
        let end = Int(now.timeIntervalSince1970)
        let existing = (try? await store.hrSamples(deviceId: deviceId, from: end - days * 86_400, to: end, limit: 1)) ?? []
        guard existing.isEmpty else { return 0 }
        let rows = samples(now: now)
        do {
            try await store.insert(Streams(hr: rows), deviceId: deviceId)
            return rows.count
        } catch {
            NSLog("DemoHeartSeed: insert failed: \(error)")
            return 0
        }
    }
}
#endif
