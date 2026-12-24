#if os(iOS)
import StrandCore
import StrandDesign
import SwiftUI

/// How the wearer slept, in three answers (1 poorly, 2 okay, 3 rested), written on the tap and cleared by tapping the
/// chosen answer again. The answer is the core's (`SleepRating`), the one Today's morning card and the journal page
/// ask for too, so no two places can hold different answers for one night.
///
/// The answer is the wearer's own and is stored apart from the score: it never changes it. When `score` is given and
/// the answer disagrees with it plainly, one line under the answers says so, so a night that felt poor but scored
/// high reads as a difference to look at rather than as the app overruling the wearer.
struct ForgeSleepRatingCard<Footer: View>: View {
    @EnvironmentObject private var repo: Repository
    /// The night's wake day (`Repository.localDayKey` of its end), the day the answer is stored under.
    let day: String
    /// The night's sleep score, 0...100, when it has one.
    let score: Double?
    /// Runs after every stored tap, so the page around the card counts the answer.
    let onRated: @MainActor () async -> Void
    let footer: () -> Footer
    @State private var rating: Int?
    /// The last tap was not stored: the choice went back to what is stored, and the card says so.
    @State private var saveFailed = false

    init(day: String, score: Double? = nil, onRated: @escaping @MainActor () async -> Void = {},
         @ViewBuilder footer: @escaping () -> Footer) {
        self.day = day
        self.score = score
        self.onRated = onRated
        self.footer = footer
    }

    var body: some View {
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
            if saveFailed {
                Text("Not saved. Your answer is as it was, tap again to try once more.")
                    .font(ForgeFont.metadata)
                    .foregroundStyle(ForgeColor.destructive)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let line = ForgeSleepRating.disagreement(rating: rating, score: score) {
                Text(line)
                    .font(ForgeFont.metadata)
                    .foregroundStyle(ForgeColor.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            footer()
        }
        .forgeCard(radius: ForgeRadius.card, padding: NoopMetrics.space4)
        .task(id: day) {
            saveFailed = false
            guard let store = await repo.storeHandle() else { return }
            let stored = await SleepRating.stored(store: store, wakeDay: day)
            if !Task.isCancelled { rating = stored }
        }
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

    /// The choice shows at once; when the write fails it goes back to what is stored and the card says so, so the
    /// wearer can tap again (decision 7, 2026-12-17).
    private func setRating(_ value: Int?) {
        let previous = rating
        rating = value
        saveFailed = false
        let day = day
        Task {
            let evening = SleepRating.evening(wakeDay: day)
            if let store = await repo.storeHandle(),
               (try? await SleepRating.save(store: store, wakeDay: day, answer: value)) != nil {
                repo.journalWritten(day: evening, answersDay: value != nil)
                MomentumStore.shared.answer(kind: .morningTalk, key: evening, value: value)
                await onRated()
            } else if rating == value {
                rating = previous
                saveFailed = true
            }
        }
    }
}

extension ForgeSleepRatingCard where Footer == EmptyView {
    init(day: String, score: Double? = nil, onRated: @escaping @MainActor () async -> Void = {}) {
        self.init(day: day, score: score, onRated: onRated) { EmptyView() }
    }
}

enum ForgeSleepRating {
    /// A score at or above this beside "Poorly", or below `lowScore` beside "Rested", is a plain disagreement.
    static let highScore = 70.0
    static let lowScore = 50.0

    /// The line that names a plain disagreement between the wearer's answer and the score, or nil. Pure.
    static func disagreement(rating: Int?, score: Double?) -> String? {
        guard let rating, let score else { return nil }
        let shown = Int(score.rounded())
        switch rating {
        case 1 where score >= highScore:
            return String(localized: "This night scored \(shown), but you slept poorly. Your answer is kept beside the score and does not change it.")
        case 3 where score < lowScore:
            return String(localized: "This night scored \(shown), but you woke rested. Your answer is kept beside the score and does not change it.")
        default:
            return nil
        }
    }
}
#endif
