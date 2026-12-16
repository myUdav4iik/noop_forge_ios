#if os(iOS)
import SwiftUI
import StrandDesign

/// How the wearer slept, in three answers, kept as the journal entry `ForgeMorningSheet.ratingQuestion` under the
/// night's wake day (1 poorly, 2 okay, 3 rested), written on the tap and cleared by tapping the chosen answer again.
/// The journal's morning sheet and the Sleep page show this one card, so the two can never hold different answers.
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
    let footer: () -> Footer
    @State private var rating: Int?

    init(day: String, score: Double? = nil, @ViewBuilder footer: @escaping () -> Footer) {
        self.day = day
        self.score = score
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
            rating = (await repo.nativeJournalNumeric(day: day))[ForgeMorningSheet.ratingQuestion].map { Int($0) }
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

    private func setRating(_ value: Int?) {
        rating = value
        let day = day
        Task {
            if let value {
                await repo.saveJournalNumeric(day: day, question: ForgeMorningSheet.ratingQuestion, value: Double(value))
            } else {
                await repo.clearJournalAnswer(day: day, question: ForgeMorningSheet.ratingQuestion)
            }
        }
    }
}

extension ForgeSleepRatingCard where Footer == EmptyView {
    init(day: String, score: Double? = nil) {
        self.init(day: day, score: score) { EmptyView() }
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
