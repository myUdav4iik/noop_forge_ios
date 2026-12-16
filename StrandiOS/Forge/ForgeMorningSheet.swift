#if os(iOS)
import SwiftUI
import StrandDesign
import WhoopStore

/// "Last night" over the journal's morning sheet (`JournalMorningSheet`): the night's span and how the wearer slept
/// in three steps. The morning has one sheet; this is the part of the 13.1 "Last night" sheet the journal page does
/// not already ask (merge of main into 13.1, 2026-12-07; the questions moved to the journal's own day card).
///
/// The rating is stored as before: the numeric journal entry `ratingQuestion` under the wake day (1 rough, 2 okay,
/// 3 rested), written on the tap. Nothing shows when the night is missing or older than `freshHours`.
enum ForgeMorningSheet {
    /// The journal question the sleep rating is stored under.
    static let ratingQuestion = "How did you sleep?"
    /// A night that ended longer ago than this is no longer "last night".
    static let freshHours = 14.0

    struct Night: Identifiable, Equatable {
        let start: Date
        let end: Date
        let asleepMinutes: Double
        var id: Int { Int(end.timeIntervalSince1970) }
        /// The local day the night ended on, the day the rating is stored under.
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

/// The night's span and the sleep rating, at the top of the journal's morning sheet.
struct ForgeLastNightHeader: View {
    @EnvironmentObject private var repo: Repository
    @State private var night: ForgeMorningSheet.Night?
    @State private var rating: Int?

    private static func clock(_ d: Date) -> String {
        d.formatted(.dateTime.hour().minute().locale(AppLanguage.activeLocale))
    }

    var body: some View {
        Group {
            if let night {
                VStack(alignment: .leading, spacing: NoopMetrics.space3) {
                    span(night)
                    ratingCard
                }
            }
        }
        .task {
            let latest = await ForgeRecentSleep.load(repo: repo, days: 2).nights.max { $0.end < $1.end }
            let found = ForgeMorningSheet.fresh(
                latest: latest.map { ForgeMorningSheet.Night(start: $0.start, end: $0.end, asleepMinutes: $0.asleepMinutes) },
                now: Date())
            if let found {
                rating = (await repo.nativeJournalNumeric(day: found.day))[ForgeMorningSheet.ratingQuestion].map { Int($0) }
            }
            night = found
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

    private var ratingCard: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space3) {
            Text("How did you sleep?")
                .font(ForgeFont.cardTitle)
                .foregroundStyle(ForgeColor.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: NoopMetrics.space2) {
                ratingButton(1, "Poorly", symbol: "face.dashed", tint: StrandPalette.metricAmber)
                ratingButton(2, "Okay", symbol: "circle.dotted", tint: StrandPalette.sleepLight)
                ratingButton(3, "Rested", symbol: "face.smiling", tint: StrandPalette.statusPositive)
            }
        }
        .forgeCard(radius: ForgeRadius.card, padding: NoopMetrics.space4)
    }

    /// One answer as a tile: the inset tone at rest, its own colour washed behind it and edged once chosen, so the
    /// choice reads by fill and outline, not by colour alone.
    private func ratingButton(_ value: Int, _ label: LocalizedStringKey, symbol: String, tint: Color) -> some View {
        let on = rating == value
        let shape = RoundedRectangle(cornerRadius: ForgeRadius.inner, style: .continuous)
        return Button { setRating(on ? nil : value) } label: {
            VStack(spacing: NoopMetrics.space2) {
                Image(systemName: symbol).font(.system(.title, weight: .regular)).foregroundStyle(tint)
                    .accessibilityHidden(true)
                Text(label).font(.subheadline.weight(on ? .semibold : .medium)).foregroundStyle(ForgeColor.text)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, NoopMetrics.space3)
            .padding(.horizontal, NoopMetrics.space1)
            .frame(maxWidth: .infinity, minHeight: 88)
            .background(shape.fill(on ? tint.opacity(ForgeOpacity.band) : ForgeColor.raised))
            .overlay(shape.strokeBorder(tint.opacity(on ? 0.8 : 0), lineWidth: 1.5))
            .contentShape(shape)
        }
        .buttonStyle(LiquidPressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func setRating(_ value: Int?) {
        rating = value
        guard let day = night?.day else { return }
        Task {
            if let value {
                await repo.saveJournalNumeric(day: day, question: ForgeMorningSheet.ratingQuestion, value: Double(value))
            } else {
                await repo.clearJournalAnswer(day: day, question: ForgeMorningSheet.ratingQuestion)
            }
        }
    }
}

/// A label with its icon after the text, for the wake time at the right end of the span.
private struct TrailingIconLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) { configuration.title; configuration.icon }
    }
}
#endif
