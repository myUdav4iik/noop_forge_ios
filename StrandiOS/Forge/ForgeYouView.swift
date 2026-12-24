#if os(iOS)
import SwiftUI
import UIKit
import StrandDesign

/// Pushes inside the "You" sheet that are neither a `MoreDestination` nor a Settings route.
enum ForgeYouRoute: Hashable {
    case settings
    case badges
    /// "What Forge learned": what the answers taught the app, and how to correct it.
    case learned
    /// "Your data": export, backup and delete in one place.
    case yourData
}

/// The gear opens Settings directly. The adjacent personal page keeps every tool in reach.
struct ForgePreferencesRoot<Settings: View>: View {
    @Binding var showsYou: Bool
    @ViewBuilder let settings: () -> Settings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if showsYou { ForgeYouView() } else { settings() }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                NavigationLink(value: ForgeRoute.search) {
                    Label("Search", systemImage: "magnifyingglass").labelStyle(.iconOnly)
                }
            }
            ToolbarItem(placement: .principal) {
                if dynamicTypeSize.isAccessibilitySize {
                    sectionPicker.pickerStyle(.menu)
                } else {
                    sectionPicker.pickerStyle(.segmented)
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button { dismiss() } label: { Label("Done", systemImage: "xmark").labelStyle(.iconOnly) }
            }
        }
    }

    private var sectionPicker: some View {
        Picker("Profile and settings", selection: $showsYou) {
            Text("Settings").tag(false)
            Text("You").tag(true)
        }
        .labelsHidden()
    }
}

/// Profile, goals and tools that have no tab of their own.
struct ForgeYouView: View {
    @EnvironmentObject private var profile: ProfileStore
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NoopMetrics.space6) {
                // The person first, as one calm summary: who, the strap, and the two facts the sleep advice
                // rests on, in one card.
                VStack(alignment: .leading, spacing: NoopMetrics.space4) {
                    head
                    ForgeYouGroundFacts()
                }
                .forgeCard(radius: ForgeRadius.card, padding: NoopMetrics.space4)
                let columns = Array(repeating: GridItem(.flexible(), spacing: NoopMetrics.space3),
                                    count: dynamicTypeSize >= .xxLarge ? 1 : 2)
                LazyVGrid(columns: columns, spacing: NoopMetrics.space3) {
                    ForgeYouFeatureTile(item: .journal, tall: true)
                    ForgeYouFeatureTile(item: .goals, tall: true)
                    ForEach(ForgeYouItem.grid) { ForgeYouFeatureTile(item: $0) }
                }
                ForgeGroup {
                    row(ForgeYouRoute.learned, symbol: "lightbulb", hue: MenuTopic.coach.role,
                        title: String(localized: "What Forge learned"),
                        subtitle: String(localized: "What your answers taught the app"))
                    ForgeRowDivider(inset: ForgeRowDivider.menuInset)
                    row(ForgeYouRoute.yourData, symbol: "externaldrive", hue: MenuTopic.water.role,
                        title: String(localized: "Your data"),
                        subtitle: String(localized: "Export, backup and delete"))
                }
            }
            .padding(.horizontal, NoopMetrics.screenHPadding)
            .padding(.top, NoopMetrics.space2)
            .padding(.bottom, NoopMetrics.space6)
        }
        // The plain canvas of every page in the redesign: the colour belongs to the tiles, not to a wash.
        .background(ForgeColor.canvas.ignoresSafeArea())
    }

    /// One row: the symbol on the menu tile in its topic's colour, no colour twice on the page (menu colours,
    /// 2026-12-18).
    private func row<Route: Hashable>(_ route: Route, symbol: String, hue: AppleInspiredColorRole, title: String,
                                      subtitle: String?) -> some View {
        NavigationLink(value: route) {
            ForgeRow(systemImage: symbol, tint: hue.color, title: title, subtitle: subtitle,
                     compact: true, menuRole: hue)
        }
        .buttonStyle(.plain)
    }

    /// The photo large, so the page reads as the person's own; a tap opens the profile. Beside it the strap's
    /// ring, always here (unlike the tab headers, which show it only when it needs attention), the same ring
    /// with the same charging pulse as on Today, and a tap opens the battery page.
    private var head: some View {
        let layout = dynamicTypeSize >= .xxLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: NoopMetrics.space2))
            : AnyLayout(HStackLayout(spacing: NoopMetrics.space2))
        return layout {
            NavigationLink(value: MoreDestination.settingsPage(.profile)) {
                HStack(spacing: NoopMetrics.space3) {
                    ProfileAvatarView(imageData: profile.avatarImageData, size: NoopMetrics.controlHeight,
                                      fallbackTint: ForgeColor.accent)
                    Text(profile.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                         ? String(localized: "Your profile") : profile.name)
                        .font(ForgeFont.section).foregroundStyle(ForgeColor.text)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(LiquidPressStyle())
            HStack(spacing: NoopMetrics.space2) {
                ForgeYouStrapRuntime()
                DashboardBatteryButton(size: NoopMetrics.controlHeight, plainGround: true,
                                       showsPercent: false, percentInside: true)
                    .font(ForgeFont.headerSymbol)
                    .forgeGlassCapsule()
            }
        }
    }
}

/// The strap's runtime left beside its ring ("~9 days left"), from the same estimate Today's battery row uses
/// (`StrapBatteryCopy.runtimeBadge`). Its own view, so the live state's once-a-second updates redraw this line and
/// not the whole page; empty while charging or before an estimate can be trusted (#713).
private struct ForgeYouStrapRuntime: View {
    @EnvironmentObject private var live: LiveState

    var body: some View {
        if let text = StrapBatteryCopy.runtimeBadge(hoursRemaining: live.batteryEstimate?.hoursRemaining,
                                                    charging: live.charging == true) {
            Text(text)
                .font(.system(.footnote, weight: .medium)).monospacedDigit()
                .foregroundStyle(ForgeColor.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Two quiet facts the app's sleep advice rests on, under the head: the sleep need and tonight's bedtime,
/// each with where it comes from. Both read the existing sources and compute nothing: the need is the one
/// the Sleep tab states (`WindDownNudge.sleepNeedMinutes`, kept in step with `SleepModel.currentNeedMin`),
/// and the bedtime is `ForgeToday.plannedBedtime`, the one function every screen that names a bedtime reads.
private struct ForgeYouGroundFacts: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let now = Date()
        let needLearned = WindDownNudge.hasLearnedSleepNeed
        let wakeSet = WindDownNudge.hasSetWakeTime
        let bed = ForgeToday.plannedBedtime(now: now)
        // Side by side, one above the other at the accessibility sizes so neither figure is cut.
        let layout = dynamicTypeSize >= .xxLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: NoopMetrics.space2))
            : AnyLayout(HStackLayout(alignment: .top, spacing: NoopMetrics.space2))
        layout {
            fact(symbol: "moon.zzz.fill", tint: ForgeColor.rest,
                 label: Text("Sleep need"),
                 value: Text(verbatim: ForgeSleepView.durationText(Double(WindDownNudge.sleepNeedMinutes))),
                 source: needLearned ? Text("learned") : Text("starting value"))
            NavigationLink(value: MoreDestination.alarms) {
                // The sleep need keeps Rest's colour; the bedtime takes the evening's orange, so the two differ.
                fact(symbol: "bed.double.fill", tint: AppleInspiredColorRole.orange.color,
                     label: Text("Bedtime"),
                     value: bed.map { Text($0, format: .dateTime.hour().minute().locale(AppLanguage.activeLocale)) }
                        ?? Text("Not set yet"),
                     source: wakeSet ? Text("from your wake time") : Text("starting value"))
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text("Opens alarms, where the wake time is set."))
        }
    }

    /// One fact as an instrument writes it: the name small, the figure in the monospaced face, where it comes from
    /// under it. On the inset tone, since it sits inside the summary card.
    private func fact(symbol: String, tint: Color, label: Text, value: Text, source: Text) -> some View {
        HStack(alignment: .top, spacing: NoopMetrics.space2) {
            Image(systemName: symbol)
                .font(.system(.subheadline, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 24, height: 24)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                label
                    .font(.system(.caption))
                    .foregroundStyle(ForgeColor.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                value
                    .font(ForgeFont.figure(17))
                    .foregroundStyle(ForgeColor.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .contentTransition(.numericText())
                source
                    .font(.system(.caption2))
                    .foregroundStyle(ForgeColor.tertiary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(NoopMetrics.space3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: ForgeRadius.inner, style: .continuous).fill(ForgeColor.raised))
        .contentShape(RoundedRectangle(cornerRadius: ForgeRadius.inner, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// One entry on the "You" page: its words, its colour, its picture and where it leads.
enum ForgeYouItem: String, Identifiable, CaseIterable {
    case journal, goals, whatWorks, momentum, badges, records, body, breathe, explore, compare

    var id: String { rawValue }

    /// The small tiles, in reading order: progress, records, tools.
    static let grid: [ForgeYouItem] = [.whatWorks, .momentum, .badges, .explore, .records, .body, .breathe, .compare]

    var title: String {
        switch self {
        case .journal: String(localized: "Journal")
        case .goals: String(localized: "My goals")
        case .whatWorks: String(localized: "What works")
        case .momentum: String(localized: "Momentum")
        case .badges: String(localized: "Achievements")
        case .records: String(localized: "Health records")
        case .body: String(localized: "Body")
        case .breathe: String(localized: "Breathe")
        case .explore: String(localized: "Explore")
        case .compare: String(localized: "Compare")
        }
    }

    var subtitle: String {
        switch self {
        case .journal: String(localized: "Habits and experiments")
        case .goals: String(localized: "Week, month and long term")
        // The small tiles use these as accessibility hints to describe what the page behind
        // it holds: the habits that go with Charge, the ranked list of what to do next, badges with personal
        // records, every measure's history, the lab values the wearer keeps, dated body measurements, the
        // paced-breathing trainer, and two to four measures on one chart.
        case .whatWorks: String(localized: "What goes with your scores")
        case .momentum: String(localized: "What is next")
        case .badges: String(localized: "Badges and records")
        case .records: String(localized: "Your lab values")
        case .body: String(localized: "Weight and measurements")
        case .breathe: String(localized: "Paced breathing")
        case .explore: String(localized: "Every measure")
        case .compare: String(localized: "Measures side by side")
        }
    }

    /// Each entry's own colour, the one its illustration is drawn in, so tile and picture belong together.
    var tint: Color {
        switch self {
        case .journal: ForgeColor.effort
        case .goals: ForgeColor.charge
        case .whatWorks: ForgeColor.fat
        case .momentum: ForgeColor.trainingAccent
        case .badges: StrandPalette.metricAmber
        case .records: ForgeColor.protein
        case .body: ForgeColor.cycleFollicular
        case .breathe: ForgeColor.nutrientSea
        case .explore: ForgeColor.carbs
        case .compare: ForgeColor.rest
        }
    }

    /// The illustration in the asset catalogue. Until it is there the tile shows `symbol` instead.
    var artName: String { "youArt_\(rawValue)" }

    var symbol: String {
        switch self {
        case .journal: "book.closed.fill"
        case .goals: "flag.fill"
        case .whatWorks: "lightbulb.fill"
        case .momentum: "bolt.horizontal.fill"
        case .badges: "medal.fill"
        case .records: "testtube.2"
        case .body: "figure.stand"
        case .breathe: "wind"
        case .explore: "safari.fill"
        case .compare: "scalemass.fill"
        }
    }
}

/// A tile: the item's picture, its name and, on the two large tiles, one line of what it holds. A flat veil of
/// the item's colour over the card (`forgeCard(wash:)`) gives each tile its own light without a coloured block or a
/// decorative gradient.
struct ForgeYouFeatureTile: View {
    let item: ForgeYouItem
    var tall = false

    private var radius: CGFloat { tall ? ForgeRadius.hero : ForgeRadius.card }
    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: radius, style: .continuous) }

    var body: some View {
        // Each tile links with its route's own type: a value wrapped in `AnyHashable` reaches the path as
        // `AnyHashable`, which no `navigationDestination(for:)` matches, so the tap would open nothing.
        Group {
            switch item {
            case .journal: link(ForgeRoute.journal)
            case .goals: link(TabRoute.goals)
            case .whatWorks: link(MoreDestination.insightsHub)
            case .momentum: link(MoreDestination.momentum)
            case .badges: link(ForgeYouRoute.badges)
            case .records: link(MoreDestination.labBook)
            case .body: link(MoreDestination.body)
            case .breathe: link(MoreDestination.breathe)
            case .explore: link(MoreDestination.explore)
            case .compare: link(MoreDestination.compare)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(item.title))
        .accessibilityHint(Text(item.subtitle))
        .accessibilityAddTraits(.isButton)
    }

    private func link<Route: Hashable>(_ route: Route) -> some View {
        NavigationLink(value: route) {
            Group { if tall { large } else { small } }
                // Follows Card transparency and Reduce Transparency, with the card's 1-point edge.
                .forgeCard(radius: radius, padding: 0, wash: item.tint)
                .contentShape(shape)
        }
        .buttonStyle(LiquidPressStyle())
    }

    private var large: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space2) {
            art(size: NoopMetrics.controlHeight)
            Text(item.title).font(ForgeFont.cardTitle).foregroundStyle(ForgeColor.text)
            Text(item.subtitle).font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(NoopMetrics.space4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var small: some View {
        HStack(spacing: NoopMetrics.space2) {
            art(size: NoopMetrics.space8)
            Text(item.title)
                .font(ForgeFont.body.weight(.medium))
                .foregroundStyle(ForgeColor.text)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, NoopMetrics.space3)
        .padding(.vertical, NoopMetrics.space2)
        .frame(maxWidth: .infinity, minHeight: NoopMetrics.controlHeight, maxHeight: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func art(size: CGFloat) -> some View {
        if UIImage(named: item.artName) != nil {
            Image(item.artName)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .accessibilityHidden(true)
        } else {
            // Stand-in until the illustration exists: the symbol in the item's colour.
            Image(systemName: item.symbol)
                .font(.system(size: size * 0.62, weight: .regular))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(item.tint)
                .frame(width: size, height: size)
                .accessibilityHidden(true)
        }
    }
}
#endif
