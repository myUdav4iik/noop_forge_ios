#if os(iOS)
import SwiftUI
import StrandDesign

/// The redesign's one search (prototype board "Search"): metrics, screens and settings in one list, with
/// the last searches kept on this iPhone. Metrics come from `MetricCatalog`, settings from
/// `SettingsSearchCatalog`, screens from `AppPages`, the table Android's search reads too.
struct ForgeSearchView: View {
    @EnvironmentObject private var repo: Repository
    @State private var query = ""
    @AppStorage("forge.search.recent") private var recentRaw = ""
    @FocusState private var focused: Bool
    @State private var showsAllMetrics = false
    @AppStorage(RhythmAgeFeature.defaultsKey) private var rhythmAgeEnabled = false
    /// Daily rhythm is found only while its Lab switch is on and the strap can feed it (`RhythmAgeFeature.isShown`).
    @State private var dailyRhythmShown = false
    @EnvironmentObject private var profile: ProfileStore
    @AppStorage(AppModel.cycleAwarenessKey) private var cycleEnabled = false
    @AppStorage(AppModel.cycleAwarenessHiddenKey) private var cycleHidden = false
    /// What Health's list shows (`ForgeHealthAllIn`) is what the search finds.
    private var switches: AppPages.Switches {
        AppPages.Switches(cycle: !cycleHidden && (cycleEnabled || profile.cycleAwarenessApplies), ageless: HealthspanFeature.isEnabled,
                          dailyRhythm: dailyRhythmShown, beatToBeat: !repo.activeDeviceIsAppleWatch, coach: CoachFeaturePrefs.isEnabled)
    }

    /// Where a screen result goes. Each case pushes the value its stack already knows.
    enum Target: Hashable {
        case forge(ForgeRoute)
        case tab(TabRoute)
        case more(MoreDestination)

        /// The same page as an "All in" row's target.
        var entry: ForgeAllInEntry.Target {
            switch self {
            case .forge(let r): return .forge(r)
            case .tab(let r): return .tab(r)
            case .more(let r): return .more(r)
            }
        }
    }

    struct Screen: Identifiable {
        let id: AppPages.ID
        let title: String
        let place: String
        let symbol: String
        let target: Target
        let keywords: [String]
    }

    /// Every page of the app by the words a person would type, from the table both phones share (`AppPages`).
    static func screens(_ switches: AppPages.Switches = AppPages.Switches()) -> [Screen] {
        AppPages.searchable(switches).compactMap { id in
            guard let target = id.target else { return nil }
            return Screen(id: id, title: AppPages.title(id), place: AppPages.place(id), symbol: id.symbol, target: target,
                          keywords: AppPages.keywords(id))
        }
    }

    private var recents: [String] { recentRaw.split(separator: "|").map(String.init).filter { !$0.isEmpty } }

    var body: some View {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        VStack(spacing: 0) {
            field
                .padding(.horizontal, NoopMetrics.screenHPadding)
                .padding(.vertical, NoopMetrics.space2)
            ScrollView {
                VStack(alignment: .leading, spacing: NoopMetrics.space3) {
                    if q.isEmpty { recentSection } else { results(q) }
                }
                .padding(.horizontal, NoopMetrics.screenHPadding)
                .padding(.vertical, NoopMetrics.space4)
            }
            .id(q)
            .scrollDismissesKeyboard(.interactively)
        }
        .background(ForgeColor.canvas.ignoresSafeArea())
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if q.isEmpty { focused = true } }
        .onChange(of: q) { _, _ in showsAllMetrics = false }
        .task(id: rhythmAgeEnabled) { dailyRhythmShown = await RhythmAgeFeature.isShown(repo: repo, enabled: rhythmAgeEnabled) }
    }

    private var field: some View {
        HStack(spacing: NoopMetrics.space2) {
            Image(systemName: "magnifyingglass").foregroundStyle(ForgeColor.secondary).accessibilityHidden(true)
            TextField("Metrics, screens, settings", text: $query)
                .focused($focused)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                .onSubmit { remember(query); focused = false }
            if !query.isEmpty {
                Button { query = ""; focused = true } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(ForgeColor.secondary)
                        .frame(width: NoopMetrics.controlHeight, height: NoopMetrics.controlHeight)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(Text("Clear search"))
            }
        }
        .font(.body)
        .padding(.leading, NoopMetrics.space3)
        .frame(minHeight: NoopMetrics.controlHeight)
        .background(RoundedRectangle(cornerRadius: ForgeRadius.card, style: .continuous).fill(ForgeColor.fill))
    }

    // MARK: Results

    @ViewBuilder private func results(_ q: String) -> some View {
        // One matcher for all three lists, in the reader's language (`SearchWords`, shared with Android).
        let words = SearchMatch.query(q)
        let matches = MetricCatalog.all.filter { words.matches([$0.title, $0.category]) }
        let metrics = matches.prefix(showsAllMetrics ? matches.count : 8)
        let pages = Self.screens(switches).filter { words.matches([$0.title] + $0.keywords) }
        // A page called what was typed stands before one that only knows the word, as on Android.
        let screens = pages.filter { $0.title.localizedCaseInsensitiveContains(q) } + pages.filter { !$0.title.localizedCaseInsensitiveContains(q) }
        let settings = SettingsSearchCatalog.matching(q, watchActive: repo.activeDeviceIsAppleWatch)
        if metrics.isEmpty && screens.isEmpty && settings.isEmpty {
            ForgeEmptyState(section: .today, title: String(localized: "Nothing found for “\(q)”."))
        }
        if !metrics.isEmpty {
            if matches.count > 8 {
                ForgeSectionTitle(title: "Metrics", action: (
                    label: showsAllMetrics ? "Show less" : "Show all", run: { showsAllMetrics.toggle() }))
            } else {
                ForgeSectionTitle(title: "Metrics")
            }
            ForgeGroup {
                ForEach(Array(metrics.enumerated()), id: \.element.id) { index, m in
                    if index > 0 { ForgeRowDivider() }
                    NavigationLink(value: TabRoute.metricSourced(key: m.key, source: m.source)) {
                        ForgeRow(systemImage: m.icon, tint: ForgeColor.accent, title: m.title, subtitle: m.sourceLabel)
                    }
                    .simultaneousGesture(TapGesture().onEnded { remember(q) })
                }
            }
            .buttonStyle(.plain)
        }
        if !screens.isEmpty {
            ForgeSectionTitle(title: "Screens")
            ForgeGroup {
                ForEach(Array(screens.enumerated()), id: \.element.id) { index, s in
                    if index > 0 { ForgeRowDivider() }
                    link(s.target) {
                        ForgeRow(systemImage: s.symbol, tint: ForgeColor.accent, title: s.title, subtitle: s.place)
                    }
                    .simultaneousGesture(TapGesture().onEnded { remember(q) })
                }
            }
            .buttonStyle(.plain)
        }
        if !settings.isEmpty {
            ForgeSectionTitle(title: "Settings")
            ForgeGroup {
                ForEach(Array(settings.enumerated()), id: \.element.id) { index, entry in
                    if index > 0 { ForgeRowDivider() }
                    // The page that holds the setting, in the new design; the old settings menu is gone from search.
                    NavigationLink(value: MoreDestination.settingsPage(entry.page)) {
                        ForgeRow(systemImage: "gearshape.fill", tint: .gray, title: String(localized: entry.title),
                                 subtitle: String(localized: entry.page.title))
                    }
                    .simultaneousGesture(TapGesture().onEnded { remember(q) })
                }
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder private func link<L: View>(_ target: Target, @ViewBuilder label: () -> L) -> some View {
        switch target {
        case .forge(let r): NavigationLink(value: r, label: label)
        case .tab(let r): NavigationLink(value: r, label: label)
        case .more(let r): NavigationLink(value: r, label: label)
        }
    }

    // MARK: Recent

    @ViewBuilder private var recentSection: some View {
        if !recents.isEmpty {
            ForgeSectionTitle(title: "Recent", action: ("Clear", { recentRaw = "" }))
            FlowRows(spacing: NoopMetrics.space2) {
                ForEach(recents, id: \.self) { r in
                    ForgeChip(title: r) { query = r }
                }
            }
        }
        ForgeSectionTitle(title: "Quick actions")
        ForgeGroup {
            NavigationLink(value: MoreDestination.alarms) {
                ForgeRow(systemImage: "alarm", tint: ForgeColor.rest, title: String(localized: "Smart alarm"))
            }
            ForgeRowDivider()
            NavigationLink(value: MoreDestination.devices) {
                ForgeRow(systemImage: "sensor.tag.radiowaves.forward", tint: ForgeColor.charge, title: String(localized: "Devices"))
            }
            ForgeRowDivider()
            NavigationLink(value: MoreDestination.settingsPage(.appearance)) {
                ForgeRow(systemImage: SettingsPage.appearance.icon, tint: ForgeColor.accent,
                         title: String(localized: SettingsPage.appearance.title))
            }
        }
        .buttonStyle(LiquidPressStyle())
    }

    private func remember(_ q: String) {
        let term = q.trimmingCharacters(in: .whitespaces)
        guard !term.isEmpty else { return }
        recentRaw = ([term] + recents.filter { $0.caseInsensitiveCompare(term) != .orderedSame }).prefix(8).joined(separator: "|")
    }
}

/// Keep the entire destination page available. Only the first presentation jumps to the matching section.
struct ForgeSettingsSearchDestination: View {
    let section: SettingsSectionID
    @State private var landed = false

    var body: some View {
        let page = SettingsPage.page(containing: section)
        ScrollViewReader { reader in
            SettingsPageDestination(page: page)
                // empty-card: every Settings page draws its scaffold at once, so there is always a view to hang on.
                .task {
                    guard !landed, !page.isStandaloneScreen, page.sectionIDs.first != section else { return }
                    await Task.yield()
                    guard !Task.isCancelled else { return }
                    reader.scrollTo(section, anchor: .top)
                    landed = true
                }
        }
    }
}

/// The magnifier every redesigned tab carries in its header: one search for metrics, screens and settings.
struct ForgeSearchButton: View {
    var body: some View {
        NavigationLink(value: ForgeRoute.search) {
            ForgeHeaderIcon(symbol: "magnifyingglass")
        }
        .accessibilityLabel(Text("Search"))
    }
}
#endif
