import SwiftUI
import StrandDesign
import StrandCore
import WhoopStore

/// The journal as its own page on the iPhone (journal plan 2026-12-07, section G): the day in the same glass
/// cards over the same backdrop as Today, then the way to What works and the reminder. Since the navigation round of
/// 2026-12-17 it is the one journal page: the old journal page's experiments, effects, activity costs and caffeine
/// follow underneath (`InsightsView` hosted on this page's journal), and What works (`InsightsHubView`) is one tap.
///
/// Analysis migration required: no.
struct ForgeJournalView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var model = JournalBookModel()
    @State private var offset = 0
    @State private var dayKey = JournalBookModel.today
    @AppStorage(CardAppearancePrefs.opacityKey) private var opacityPercent = ForgeCardModifier.defaultGlassPercent
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @EnvironmentObject private var router: NavRouter
    @EnvironmentObject private var repo: Repository
    /// What works per behaviour (`JournalWhatWorksText`, Forge rounds wave 2), read again when the journal changes.
    /// Seeded from the last read of this run (`ForgeLastValues`), so the page opened again draws the lines at once.
    @State private var whatWorks: [JournalWhatWorksText.Line] = ForgeLastValues.value(ForgeLastValues.dayKey("journal.whatWorks")) ?? []
    /// The lines have been read once. With the journal's own history (`model.week`) that is when the card may say that
    /// nothing has filled in yet.
    @State private var whatWorksRead = false
    /// A journal nobody writes in (nothing answered this week or today, no effect worked out) heads itself with a
    /// photograph. The same rule as Android's `ForgeJournalPage`, read from what the page already loaded.
    private var unwritten: Bool {
        model.week?.daysAnswered == 0 && model.page?.answered == 0 && model.effects.isEmpty
    }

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
                // A closure link: the page also opens in the Log sheet's own stack, which knows no route values.
                NavigationLink { InsightsHubView() } label: {
                    JournalCard {
                        whatWentTogether
                        whatWorksLines
                    }
                }
                .buttonStyle(LiquidPressStyle())
                JournalCard { JournalReminderRow() }
                InsightsView(hostJournal: model, hostRevision: model.revision)
                    .padding(.top, 8)
            }
            .padding(.horizontal, NoopMetrics.screenHPadding)
            .padding(.top, NoopMetrics.space2)
            .padding(.bottom, NoopMetrics.space10)
        }
        .environment(\.journalStyle, Self.style(opacity: reduceTransparency ? 1 : Double(opacityPercent) / 100))
        .navigationTitle("Journal")
        .navigationBarTitleDisplayMode(.inline)
        .forgeUndoBar(model.undo)
        .background { backdrop }
        .onAppear {
            refreshDay()
            // The Today journal widget's day (#656), consumed once on arrival.
            if let day = router.pendingJournalDayOffset {
                offset = day
                router.pendingJournalDayOffset = nil
            }
        }
        .onChange(of: scenePhase) { _, phase in if phase == .active { refreshDay() } }
        .task(id: model.revision) {
            await loadWhatWorks()
        }
    }

    private func loadWhatWorks() async {
        guard let store = await repo.storeHandle() else { return }
        let lines = await JournalWhatWorksText.lines(store: store, languageTag: JournalLanguage.tag)
        guard !Task.isCancelled else { return }
        if lines != whatWorks { whatWorks = lines }
        whatWorksRead = true
        ForgeLastValues.keep(lines, ForgeLastValues.dayKey("journal.whatWorks"))
    }

    /// Per behaviour the wearer logs: what went together, on how many days, and whether it holds up; or what is still
    /// missing for a statement. The same lines as the learned page's "What works".
    @ViewBuilder private var whatWorksLines: some View {
        if !whatWorks.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(whatWorks, id: \.id) { line in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(verbatim: line.name)
                            .font(StrandFont.subhead.weight(.semibold))
                            .foregroundStyle(StrandPalette.textPrimary)
                        Text(verbatim: line.text)
                            .font(StrandFont.subhead)
                            .foregroundStyle(line.verdict == JournalWhatWorks.Verdict.tooFew.rawValue
                                             ? StrandPalette.textTertiary : StrandPalette.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        if let note = line.note {
                            Text(verbatim: note)
                                .font(StrandFont.footnote)
                                .foregroundStyle(StrandPalette.textTertiary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
                Text("What went together on your days, not what caused it.")
                    .font(StrandFont.footnote)
                    .foregroundStyle(StrandPalette.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 4)
        }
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
                if let effectsLine {
                    Text(verbatim: effectsLine)
                        .font(StrandFont.footnote)
                        .foregroundStyle(StrandPalette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    LoadingBar(width: 180, height: 12)
                        .accessibilityElement()
                        .accessibilityLabel(Text("loading"))
                }
            }
            Spacer(minLength: NoopMetrics.space2)
            Image(systemName: "chevron.right")
                .font(.system(.footnote, weight: .semibold))
                .foregroundStyle(StrandPalette.textTertiary)
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
    }

    /// nil while the journal's history is still being read.
    private var effectsLine: String? {
        // The lines below say each entry's state and count; the header then only says where the tap leads.
        if !whatWorks.isEmpty { return String(localized: "What went together with your scores") }
        let shown = Set(model.effects.filter(\.shown).map(\.behaviourId)).count
        if shown > 0 { return String(localized: "\(shown) entries went together with your days.") }
        if let next = model.progress.first {
            let name = model.entries[next.behaviourId]?.name
                ?? JournalAnswers.label(forStored: next.behaviourId, languageTag: JournalLanguage.tag)
            return [name, String(localized: "\(next.daysNeeded) more days, then a first look.")].joined(separator: ": ")
        }
        guard whatWorksRead, model.week != nil else { return nil }
        return String(localized: "After a few days of answers, this fills in.")
    }
}
