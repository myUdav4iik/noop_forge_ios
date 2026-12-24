#if os(iOS)
import SwiftUI
import StrandDesign
import StrandAnalytics
import StrandCore
import WhoopStore

// Analysis migration required: no. Presentation of stored nights only; the gap to the need is the core's
// `SleepNeedGap` over the need each night was already scored with.

/// The one place the Sleep page resolves a night against its need. The head's sentence and the
/// hours-against-need ring in `ForgeNightBreakdown` both read it, so they cannot name different gaps or
/// different needs for the same night.
@MainActor
enum ForgeNightNeed {
    /// The local day the night ended on: the key its stored row and its need are filed under.
    static func wakeDay(_ night: Night) -> String {
        Repository.localDayKey(Date(timeIntervalSince1970: TimeInterval(night.session.endTs)))
    }

    /// The need this night was scored with: an imported figure for that day wins, else the one stored beside
    /// its Rest score (AI-34).
    static func needMin(_ night: Night, repo: Repository) -> Double {
        let day = wakeDay(night)
        return repo.importedSleep[day]?.needMin ?? SleepModel.needMin(forDay: day, restTraits: repo.restTraits)
    }

    static func gap(_ night: Night, repo: Repository) -> SleepNeedGap? {
        SleepNeedGap.resolve(asleepMin: night.stages.asleep, needMin: needMin(night, repo: repo))
    }

    /// "1 h 12 min", "45 min", "2 h": a length said in words rather than on a clock face.
    static func durationWords(_ minutes: Int) -> String {
        let m = max(0, minutes)
        if m < 60 { return String(localized: "\(m) min") }
        if m % 60 == 0 { return String(localized: "\(m / 60) h") }
        return String(localized: "\(m / 60) h \(m % 60) min")
    }

    /// The night against its need in one line.
    static func sentence(_ gap: SleepNeedGap) -> String {
        switch gap {
        case .onNeed: return String(localized: "Right on your need")
        case .more(let m): return String(localized: "\(durationWords(m)) more than you need")
        case .short(let m): return String(localized: "\(durationWords(m)) short of your need")
        }
    }

    /// "+1:12", "−1:13", "0:00": the gap on the ring, in the clock form the page writes lengths in.
    static func signedClock(_ minutes: Int) -> String {
        let clock = ForgeTodayView.hoursMinutes(Double(abs(minutes)))
        if minutes == 0 { return clock }
        return (minutes > 0 ? "+" : "\u{2212}") + clock
    }
}

/// The head of the Sleep page and its illustrated moment: the night sky over the night in words. Time asleep large on
/// a measured bar that marks the need, the gap to the need under it, and Rest as a ring beside it in the wearer's ring
/// style. While last night is still syncing or being worked out the head says so on its first line under the sky and
/// keeps the night it already has below, so the page never empties while it waits.
struct ForgeSleepHead: View {
    let night: Night
    /// "Asleep last night" or "Asleep, Thu to Fri": the night the figures belong to.
    let overline: String
    let rest: Double?
    let gap: SleepNeedGap?
    let typicalAsleepMin: Double?
    /// How many nights that usual stands on (`NightSummaryFacts.typicalAsleepNights`).
    var typicalNights: Int = 0
    /// The newest night's wake time, for the status line (nil when no night is known).
    let latestWakeTs: Int?
    /// Held off until the page has read its nights, so the status never flashes on open.
    let showsStatus: Bool
    /// The need this night was scored with (`ForgeNightNeed.needMin`, the resolver behind `gap`), marked on the
    /// duration bar. Nil draws no bar.
    var needMin: Double? = nil
    /// How far the night's staging, and so its Rest, can be trusted (`SleepView.stagingNotes`, the resolver the
    /// classic stage cards read). Said under the ring, so a score from a night the analysis doubts is not read
    /// as fact.
    var stagingNotes = SleepView.StagingNotes()
    /// Where the score comes from, said under it when there is one.
    var scoreSource: ScoreSource = .computed
    /// Whether that score gave the night's deep and REM half credit (`DashboardRestScore.halvesRestorative`, read
    /// from the row the score came from), so the caption saying so follows the score, not the cached sessions.
    var scoreHalvesRestorative = false

    enum ScoreSource { case imported, computed }

    var body: some View {
        ForgeSceneHead(section: .sleep, height: 84) {
            VStack(alignment: .leading, spacing: NoopMetrics.space3) {
                if showsStatus {
                    SleepFreshnessNote(latestWakeTs: latestWakeTs) { words in statusLine(words) }
                }
                HStack(alignment: .center, spacing: NoopMetrics.space4) {
                    NavigationLink(value: TabRoute.metric("sleep_total_min")) { durationBlock }
                        .buttonStyle(LiquidPressStyle())
                    NavigationLink(value: restRoute) { ForgeHeadRestRing(rest: rest) }
                        .buttonStyle(LiquidPressStyle())
                }
                if !stagingNotes.isEmpty, night.stages.asleep > 0 {
                    ForgeStagingNotes(notes: stagingNotes, scored: rest != nil && scoreSource == .computed,
                                      halvesRestorative: scoreHalvesRestorative)
                }
                if rest != nil {
                    Text(scoreSource == .imported ? "Score imported from your WHOOP export."
                                                  : "Scored on this device from the night your strap recorded.")
                        .font(ForgeFont.caption)
                        .foregroundStyle(ForgeColor.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.top, NoopMetrics.space2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .forgeCard(radius: ForgeRadius.hero, padding: NoopMetrics.space4)
    }

    /// An earlier night opens its own day; the page of the newest one describes last night.
    private var restRoute: ForgeRoute {
        func day(_ ts: Int) -> String { Repository.localDayKey(Date(timeIntervalSince1970: TimeInterval(ts))) }
        let wake = day(night.session.endTs)
        guard let latestWakeTs, wake < day(latestWakeTs) else { return .rest(rest) }
        return .scoreDay(.rest, day: wake)
    }

    private func statusLine(_ words: SleepFreshnessWords) -> some View {
        let working = words.status == .syncing || words.status == .calculating
        return VStack(alignment: .leading, spacing: NoopMetrics.space3) {
            HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space2) {
                // Work under way is said with the glyph ramp rather than a pulsing symbol; the ramp stands still
                // under Reduce Motion, Low Power Mode and the app's quiet-motion preference.
                if working {
                    ForgeWorkingGlyphs(tint: ForgeColor.restInk)
                } else {
                    Image(systemName: words.symbol)
                        .font(.system(.subheadline, weight: .semibold))
                        .foregroundStyle(ForgeColor.restInk)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                    Text(words.title).font(.system(.subheadline, weight: .semibold)).foregroundStyle(ForgeColor.text)
                        .fixedSize(horizontal: false, vertical: true)
                    if let message = words.message {
                        Text(message).font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
            .accessibilityElement(children: .combine)
            Rectangle().fill(ForgeColor.separator).frame(height: NoopMetrics.hairlineWidth)
        }
    }

    @ViewBuilder private var durationBlock: some View {
        let asleep = night.stages.asleep
        VStack(alignment: .leading, spacing: NoopMetrics.space2) {
            Text(overline).font(ForgeFont.overDate).foregroundStyle(ForgeColor.secondary)
            if asleep > 0 {
                HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space1) {
                    ForgeFont.figureText(ForgeTodayView.hoursMinutes(asleep), size: 46).foregroundStyle(ForgeColor.text)
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .contentTransition(.numericText())
                    Text("h").font(.system(.title3, weight: .medium)).foregroundStyle(ForgeColor.secondary)
                }
                if let needMin, needMin > 0 {
                    ForgeNightNeedBar(asleepMin: asleep, needMin: needMin)
                }
                VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                    if let gap {
                        // The night's verdict against its need, right under the bar that draws it.
                        Text(ForgeNightNeed.sentence(gap))
                            .font(.system(.subheadline, weight: .semibold))
                            .foregroundStyle(ForgeColor.restInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let typicalAsleepMin {
                        Text(ForgeSleepView.usualText(typicalAsleepMin, nights: typicalNights))
                            .font(ForgeFont.caption).monospacedDigit().foregroundStyle(ForgeColor.secondary)
                    }
                }
            } else {
                Text("No sleep was measured for this night.")
                    .font(ForgeFont.body).foregroundStyle(ForgeColor.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// The night's staging caveats, in the words of the classic stage card: the night may be cut short, only part of it
/// has stages, its split looks like a staging miss, or its movement was patchy. With a score beside them, a last line
/// says that the score rests on those stages.
private struct ForgeStagingNotes: View {
    let notes: SleepView.StagingNotes
    let scored: Bool
    let halvesRestorative: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space2) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(.footnote, weight: .semibold))
                .foregroundStyle(ForgeColor.restInk)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                switch notes.sparse {
                case .prominent:
                    note("May be incomplete", "Your strap recorded little movement overnight (common on WHOOP 4.0), so this night may be under-detected and the sleep total can read short. Make sure the strap fully synced; the numbers are kept as-is.")
                case .subtle:
                    line("Movement data was patchy this night, so the stages are a rough estimate.")
                case .none:
                    EmptyView()
                }
                if let coverage = notes.partialCoverage {
                    let pct = Int((coverage * 100).rounded(.down))
                    note("Partly recorded", "Only \(pct)% of this night's window has stage data. The stage totals cover only that part of the night.")
                }
                if notes.lowConfidence {
                    note("Low confidence", "This night scored high efficiency but very little deep or REM, more likely a staging estimate miss than a real restorative shortfall. The totals are kept as-is; read the split with care.")
                }
                if scored {
                    // A sparse-motion night already reads "rough estimate" above, and the Rest score gives its deep
                    // and REM half credit (AI-40): said once, where the lower score's cause is, and only when the
                    // score beside it did halve them. Other caveats keep the plain warning.
                    if halvesRestorative {
                        line("On a night like this the score counts deep and REM sleep at half.")
                    } else {
                        line("This score is built on these stages, so read it as a rough estimate.")
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.top, NoopMetrics.space1)
        .accessibilityElement(children: .combine)
    }

    private func note(_ title: LocalizedStringKey, _ message: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
            Text(title).font(.system(.footnote, weight: .semibold)).foregroundStyle(ForgeColor.text)
            line(message)
        }
    }

    private func line(_ text: LocalizedStringKey) -> some View {
        Text(text).font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Time asleep against the need as an instrument draws it: the night filled along an hour scale, the need a mark
/// across it, a tick at every hour underneath. Hidden from VoiceOver: the sentence under it says the same gap, from
/// the same resolver.
struct ForgeNightNeedBar: View {
    let asleepMin: Double
    let needMin: Double

    private static let bar: CGFloat = 6

    var body: some View {
        // A whole hour past the longer of the two, so the need mark never sits on the bar's end.
        let hours = max(1, Int((max(asleepMin, needMin) / 60).rounded(.up)) + 1)
        let top = Double(hours) * 60
        let bar = Self.bar
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .topLeading) {
                Capsule().fill(ForgeColor.rest.opacity(ForgeOpacity.wash))
                    .frame(width: w, height: bar)
                    .offset(y: NoopMetrics.space1)
                Capsule().fill(ForgeColor.rest)
                    .frame(width: max(bar, w * CGFloat(min(asleepMin, top) / top)), height: bar)
                    .offset(y: NoopMetrics.space1)
                // The need: a mark standing proud of the bar on both sides.
                Capsule().fill(ForgeColor.text)
                    .frame(width: NoopMetrics.spaceHalf, height: bar + NoopMetrics.space2)
                    .offset(x: w * CGFloat(min(needMin, top) / top) - NoopMetrics.spaceHalf / 2)
                // The hour scale under the bar.
                Canvas { context, size in
                    var ticks = Path()
                    for h in 0...hours {
                        let x = min(size.width - 0.5, max(0.5, size.width * CGFloat(h) / CGFloat(hours)))
                        ticks.move(to: CGPoint(x: x, y: 0))
                        ticks.addLine(to: CGPoint(x: x, y: size.height))
                    }
                    context.stroke(ticks, with: .color(ForgeColor.secondary.opacity(0.4)),
                                   lineWidth: NoopMetrics.hairlineWidth)
                }
                .frame(width: w, height: NoopMetrics.space1)
                .offset(y: bar + NoopMetrics.space3)
            }
        }
        .frame(height: bar + NoopMetrics.space3 + NoopMetrics.space1)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// Rest as a ring for the head, drawn in the wearer's ring style as Today draws it (`ScoreRing`): the score in the
/// middle, the name under it, its word under the name.
struct ForgeHeadRestRing: View {
    let rest: Double?

    private static let diameter: CGFloat = 84

    var body: some View {
        VStack(spacing: NoopMetrics.space1) {
            OrganicScoreHeroClock(dataReady: rest != nil) { frame in
                ScoreRing(model: OrganicScoreVisualModel.resolve(metric: .rest, value: rest, scaleMaximum: 100),
                          tint: StrandPalette.organicRest, score: rest, decimals: 0, frame: frame,
                          diameter: Self.diameter)
            }
            .frame(width: Self.diameter, height: Self.diameter)
            Text(DomainTheme.rest.productName).font(ForgeFont.dialLabel).foregroundStyle(ForgeColor.text)
                .lineLimit(1).minimumScaleFactor(0.8)
            Text(rest.map { ForgeToday.restWord($0) } ?? String(localized: "Not scored yet"))
                .font(.system(.caption2)).foregroundStyle(ForgeColor.secondary)
                .lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(minWidth: Self.diameter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(DomainTheme.rest.productName))
        .accessibilityValue(Text(rest.map { "\(ForgeShareRing.percent($0)), \(ForgeToday.restWord($0))" }
                                 ?? String(localized: "Not scored yet")))
    }
}
#endif
