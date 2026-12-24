#if os(iOS)
import SwiftUI
import StrandAnalytics
import StrandCore
import StrandDesign
import WhoopStore

/// "Last night" over the journal's morning sheet (`JournalMorningSheet`): the night's span and how the wearer slept
/// in three steps. The morning has one sheet; this is the part of the 13.1 "Last night" sheet the journal page does
/// not already ask (merge of main into 13.1, 2026-12-07; the questions moved to the journal's own day card).
///
/// The rating is the one Today's morning card and the journal page ask for as well (`SleepRating` in the core), written
/// on the tap, so an answer given in one place stands in all. Nothing shows when the night is missing or older than
/// `freshHours`.
enum ForgeMorningSheet {
    /// A night that ended longer ago than this is no longer "last night".
    static let freshHours = 14.0

    struct Night: Identifiable, Equatable {
        let start: Date
        let end: Date
        let asleepMinutes: Double
        var id: Int { Int(end.timeIntervalSince1970) }
        /// The local day the night ended on, the day the rating is asked for.
        var day: String { Repository.localDayKey(end) }
    }

    /// The night to show now, or nil. Pure over its inputs so the gate can be tested.
    static func fresh(latest: Night?, now: Date) -> Night? {
        guard let night = latest, night.asleepMinutes > 0 else { return nil }
        let age = now.timeIntervalSince(night.end)
        guard age >= 0, age <= freshHours * 3_600 else { return nil }
        guard Calendar.current.isDate(night.end, inSameDayAs: now) else { return nil }
        return night
    }
}

/// The night's span and the sleep rating (`ForgeSleepRatingCard`), at the top of the journal's morning sheet.
struct ForgeLastNightHeader: View {
    @EnvironmentObject private var repo: Repository
    /// Runs when the rating is on screen and after every stored tap, so the page under it leaves the question out and
    /// counts the answer.
    var onRating: @MainActor () async -> Void = {}
    @State private var night: ForgeMorningSheet.Night?

    private static func clock(_ d: Date) -> String {
        d.formatted(.dateTime.hour().minute().locale(AppLanguage.activeLocale))
    }

    var body: some View {
        Group {
            if let night {
                VStack(alignment: .leading, spacing: NoopMetrics.space3) {
                    span(night)
                    ForgeSleepRatingCard(day: night.day, onRated: onRating)
                }
            }
        }
        .taskEvenWhileEmpty {
            let latest = await ForgeRecentSleep.load(repo: repo, days: 2).nights.max { $0.end < $1.end }
            let found = ForgeMorningSheet.fresh(
                latest: latest.map { ForgeMorningSheet.Night(start: $0.start, end: $0.end, asleepMinutes: $0.asleepMinutes) },
                now: Date())
            night = found
            if found != nil { await onRating() }
        }
    }

    /// Fell asleep, slept for, woke: the night in one line over a bar from night to morning. The clock times are in
    /// the monospaced face at the ends, the time asleep large between; at large text sizes it takes a line of its own.
    private func span(_ night: ForgeMorningSheet.Night) -> some View {
        VStack(spacing: NoopMetrics.space3) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    bedLabel(night)
                    Spacer(minLength: NoopMetrics.space2)
                    asleep(night)
                    Spacer(minLength: NoopMetrics.space2)
                    wakeLabel(night)
                }
                // Large text: the time asleep on its own line, the two clock times under it.
                VStack(alignment: .leading, spacing: NoopMetrics.space2) {
                    asleep(night)
                    HStack {
                        bedLabel(night)
                        Spacer(minLength: NoopMetrics.space2)
                        wakeLabel(night)
                    }
                }
            }
            // The night from falling asleep to waking, one flat bar in the night's colour.
            Capsule()
                .fill(StrandPalette.sleepLight)
                .frame(height: 6)
                .accessibilityHidden(true)
        }
        .forgeCard(radius: ForgeRadius.card, padding: NoopMetrics.space4)
        .accessibilityElement(children: .combine)
    }

    private func bedLabel(_ night: ForgeMorningSheet.Night) -> some View {
        Label(Self.clock(night.start), systemImage: "moon.fill")
            .font(ForgeFont.metadata)
            .foregroundStyle(StrandPalette.sleepLight)
            .fixedSize()
    }

    private func wakeLabel(_ night: ForgeMorningSheet.Night) -> some View {
        Label(Self.clock(night.end), systemImage: "sun.max.fill")
            .labelStyle(TrailingIconLabel())
            .font(ForgeFont.metadata)
            .foregroundStyle(StrandPalette.metricAmber)
            .fixedSize()
    }

    private func asleep(_ night: ForgeMorningSheet.Night) -> some View {
        ForgeFont.figureText(ForgeNightNeed.durationWords(Int(night.asleepMinutes.rounded())), size: 24)
            .foregroundStyle(ForgeColor.text)
            .lineLimit(1)
            .fixedSize()
    }
}

/// A label with its icon after the text, for the wake time at the right end of the span.
private struct TrailingIconLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) { configuration.title; configuration.icon }
    }
}
#endif
