#if os(iOS)
import SwiftUI
import StrandDesign
import StrandAnalytics

/// Today's "Day reserve" card (Lab, default off): the morning's Charge as a level that runs down with stressed and
/// active hours and comes back a little in calm ones (`DayReserve`). A sketch, not a measurement: the card says
/// "Experimental" on its face and leads to the Stress page, where the hours it is made of can be read.
///
/// Its inputs are the ones Today already shows, read through the same resolvers: Charge (`ChargeDisplay`, today's
/// own score only, never one carried from an earlier night), Effort (`LiveEffort` floored by the stored row) and
/// the hour-by-hour stress (`StressDayCurve`).
struct ForgeDayReserveWidget: View {
    @EnvironmentObject private var repo: Repository
    @EnvironmentObject private var profile: ProfileStore
    @AppStorage(PuffinExperiment.dayReserveKey) private var enabled = false
    @State private var result: DayReserve.Result?
    @State private var loaded = false

    var body: some View {
        if enabled {
            NavigationLink(value: TabRoute.stress) {
                VStack(alignment: .leading, spacing: NoopMetrics.space3) {
                    ForgeTileHeader(symbol: "gauge.with.dots.needle.50percent", title: String(localized: "Day reserve"),
                                    tint: tint, trailing: String(localized: "Experimental"))
                    if let result {
                        HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space2) {
                            ForgeFont.figureText("\(Int(result.current.rounded()))", size: 40)
                                .foregroundStyle(ForgeColor.text)
                                .contentTransition(.numericText())
                            Text(String(localized: "From \(Int(result.start.rounded())) this morning"))
                                .font(ForgeFont.caption)
                                .foregroundStyle(ForgeColor.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if result.points.count > 1 {
                            ForgeDayReserveCurve(points: result.points, tint: tint)
                                .frame(height: 48)
                                .accessibilityHidden(true)
                        }
                    } else if loaded {
                        ForgeTileEmpty(symbol: "clock", text: String(localized: "No data yet"), tint: ForgeColor.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .forgeCard(radius: ForgeRadius.card, padding: NoopMetrics.space4)
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(LiquidPressStyle())
            .task(id: repo.refreshSeq) { await load() }
        }
    }

    /// The reserve's own colour: Charge's band colour at the level it has reached.
    private var tint: Color {
        result.map { StrandPalette.chargeRingColor($0.current) } ?? StrandPalette.organicMissing
    }

    private func load() async {
        let now = Date()
        let todayKey = Repository.logicalDayKey(now)
        let days = repo.days
        let displayDay = repo.today ?? days.last(where: { $0.day == todayKey })
        let charge = ChargeDisplay.resolve(days: days, displayDay: displayDay, selectedDayKey: todayKey, isToday: true)
        // Only today's own Charge starts a reserve: one carried from an earlier night says nothing about this morning.
        let start: Double? = if case .scored(let pct) = charge { pct } else { nil }
        let live = await LiveEffort.today(repo: repo, profile: profile, now: now)
        let effort = StrainScorer.effectiveEffort(live: live, stored: displayDay?.day == todayKey ? displayDay?.strain : nil)
        let stress = await StressDayCurve.today(repo: repo, now: now,
                                                personalBaseline: PuffinExperiment.stressPersonalBaselineEnabled)?
            .result.hours ?? []
        let hours = Self.hourly(stress, now: now)
        let next = DayReserve.compute(charge: start, wakeTs: nil, hours: hours, effort100: effort)
        guard !Task.isCancelled else { return }
        result = next
        loaded = true
    }

    /// Today's waking hours (`DaytimeStress.Result.hours`, the non-overlapping read meant for anything that counts
    /// hours) as the reserve's input: an hour still running is left out, and so are the empty hours before the first
    /// one with a reading, so the reserve starts when the day's data does rather than at the waking window's edge.
    static func hourly(_ hours: [DaytimeStress.HourPoint], now: Date) -> [DayReserve.Hour] {
        let nowTs = Int(now.timeIntervalSince1970)
        let finished = hours.filter { $0.startTs + DaytimeStress.bucketSeconds <= nowTs }.sorted { $0.startTs < $1.startTs }
        guard let first = finished.firstIndex(where: { $0.level != nil || $0.maskedForActivity }) else { return [] }
        return finished[first...].map {
            DayReserve.Hour(startTs: $0.startTs, stress: $0.level, active: $0.maskedForActivity, meanHR: $0.meanHR)
        }
    }
}

/// The reserve through the day as one line, on a hairline at 50.
private struct ForgeDayReserveCurve: View {
    let points: [DayReserve.Point]
    let tint: Color

    var body: some View {
        Canvas { context, size in
            guard let first = points.first?.ts, let last = points.last?.ts, last > first else { return }
            func place(_ p: DayReserve.Point) -> CGPoint {
                CGPoint(x: CGFloat(p.ts - first) / CGFloat(last - first) * size.width,
                        y: (1 - CGFloat(p.level) / 100) * size.height)
            }
            var middle = Path()
            middle.move(to: CGPoint(x: 0, y: size.height / 2))
            middle.addLine(to: CGPoint(x: size.width, y: size.height / 2))
            context.stroke(middle, with: .color(ForgeColor.separator), lineWidth: NoopMetrics.hairlineWidth)
            var line = Path()
            line.move(to: place(points[0]))
            for p in points.dropFirst() { line.addLine(to: place(p)) }
            context.stroke(line, with: .color(tint), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            if let end = points.last {
                let dot = place(end)
                context.fill(Path(ellipseIn: CGRect(x: dot.x - 3, y: dot.y - 3, width: 6, height: 6)), with: .color(tint))
            }
        }
    }
}
#endif
