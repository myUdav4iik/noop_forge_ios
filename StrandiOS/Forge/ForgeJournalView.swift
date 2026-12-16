import SwiftUI
import StrandDesign
import StrandCore
import WhoopStore

/// The journal as its own page on the iPhone (journal plan 2026-12-07, section G): the day in the same glass
/// cards over the same backdrop as Today, then what went together with the days and the reminder. The page used
/// to open on the What works screen with the journal on top; What works is now one tap away.
///
/// Analysis migration required: no.
struct ForgeJournalView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var model = JournalBookModel()
    @State private var offset = 0
    @State private var dayKey = JournalBookModel.today
    @AppStorage(CardAppearancePrefs.opacityKey) private var opacityPercent = ForgeCardModifier.defaultGlassPercent
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    /// Today's card and fill, so the journal's cards are Today's cards: the same fill, transparency and radii
    /// (`ForgeRadius`, 12 for a card and 8 for a tile inside one).
    static func style(opacity: Double) -> JournalStyle {
        JournalStyle(card: ForgeColor.card.opacity(opacity), fill: ForgeColor.fill, edge: ForgeColor.hairline,
                     cardRadius: ForgeRadius.card, tileRadius: ForgeRadius.inner)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NoopMetrics.space3) {
                JournalDayCard(model: model, dayOffset: $offset, dayAnchor: dayKey)
                NavigationLink { InsightsView() } label: {
                    JournalCard { whatWentTogether }
                }
                .buttonStyle(LiquidPressStyle())
                JournalCard { JournalReminderRow() }
            }
            .padding(.horizontal, NoopMetrics.screenHPadding)
            .padding(.top, NoopMetrics.space2)
            .padding(.bottom, NoopMetrics.space10)
        }
        .environment(\.journalStyle, Self.style(opacity: reduceTransparency ? 1 : Double(opacityPercent) / 100))
        .navigationTitle("Journal")
        .navigationBarTitleDisplayMode(.inline)
        .background { backdrop }
        .onAppear { refreshDay() }
        .onChange(of: scenePhase) { _, phase in if phase == .active { refreshDay() } }
    }

    private func refreshDay() {
        let key = JournalBookModel.today
        if key != dayKey { dayKey = key }
    }

    /// The plain canvas every page in the redesign stands on; the journal's colour is in its cards, not in a wash
    /// behind them (STYLE.md: no decorative gradients).
    private var backdrop: some View {
        ForgeColor.canvas
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// The way to What works: its symbol and one line on what the stored effects already say.
    private var whatWentTogether: some View {
        HStack(spacing: NoopMetrics.space3) {
            Image(systemName: "sparkles")
                .font(.system(.title3, weight: .semibold))
                .foregroundStyle(StrandPalette.metricPurple)
                .frame(width: 28, height: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                Text("What went together")
                    .font(StrandFont.body.weight(.semibold))
                    .foregroundStyle(StrandPalette.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(verbatim: effectsLine)
                    .font(StrandFont.footnote)
                    .foregroundStyle(StrandPalette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: NoopMetrics.space2)
            Image(systemName: "chevron.right")
                .font(.system(.footnote, weight: .semibold))
                .foregroundStyle(StrandPalette.textTertiary)
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
    }

    private var effectsLine: String {
        let shown = Set(model.effects.filter(\.shown).map(\.behaviourId)).count
        if shown > 0 { return String(localized: "\(shown) entries went together with your days.") }
        if let next = model.progress.first {
            let name = model.entries[next.behaviourId]?.name
                ?? JournalAnswers.label(forStored: next.behaviourId, languageTag: JournalLanguage.tag)
            return [name, String(localized: "\(next.daysNeeded) more days, then a first look.")].joined(separator: ": ")
        }
        return String(localized: "After a few days of answers, this fills in.")
    }
}
