#if os(iOS)
import SwiftUI
import StrandCore
import StrandDesign
import StrandAnalytics

/// Pushes inside the redesign's Settings sheet that are not a `MoreDestination`.
enum ForgeSettingsRoute: Hashable {
    /// How Charge, Effort and Rest are scored: the guide and the model, as one page.
    case scoringGuide
    /// The grouped Strap page and the Devices and data sources page.
    case strap
    case devicesSources
    /// How the watch app opens and how workouts run on it; listed only with a paired watch.
    case appleWatch
}

/// The redesign's Settings (opened from the profile photo): profile and strap first, then the existing
/// Settings pages grouped as in the prototype. Every row opens a page that already exists
/// (`MoreDestination.settingsPage`), so this is a new index, not new settings.
struct ForgeSettingsView<DeviceRow: View>: View {
    /// The gear sheet provides its own section switcher, search and close. A pushed index uses the native back button.
    var embedded = false
    @ViewBuilder var deviceRow: () -> DeviceRow

    @EnvironmentObject private var profile: ProfileStore
    @EnvironmentObject private var watch: WatchSessionBridge
    @EnvironmentObject private var repo: Repository
    @AppStorage(CoachFeaturePrefs.enabledKey) private var coachEnabled = false
    @AppStorage(AppLanguage.storageKey) private var languageRaw = AppLanguage.system.rawValue

    var body: some View {
        if embedded {
            index
        } else {
            index.settingsHeader("Settings")
                .toolbar { ToolbarItem(placement: .topBarTrailing) { ForgeSearchButton() } }
        }
    }

    private var index: some View {
        ScrollView {
            // The spacing and margins of every Settings page (`ScreenScaffold`: 16 at the sides, the section gap
            // between cards), so the index and the pages it opens line up.
            VStack(alignment: .leading, spacing: NoopMetrics.sectionSpacing) {
                SettingsList {
                    NavigationLink(value: MoreDestination.settingsPage(.profile)) {
                        HStack(spacing: SettingsListMetrics.gap) {
                            ProfileAvatarView(imageData: profile.avatarImageData, size: Self.headMark,
                                              fallbackTint: ForgeColor.accent)
                            VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                                Text(profile.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                     ? String(localized: "Your profile") : profile.name)
                                    .font(.system(.headline)).foregroundStyle(ForgeColor.text)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text(SettingsPage.profile.subtitle)
                                    .font(.system(.subheadline)).foregroundStyle(ForgeColor.secondary)
                                    .lineLimit(3)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: NoopMetrics.space2)
                            Image(systemName: "chevron.forward")
                                .font(.system(.footnote, weight: .semibold))
                                .foregroundStyle(ForgeColor.tertiary)
                                .accessibilityHidden(true)
                        }
                        .padding(.vertical, NoopMetrics.space1)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    StrapOnly {
                        NavigationLink(value: ForgeSettingsRoute.strap) {
                            ForgeStrapRow(mark: Self.headMark)
                        }
                    }
                }
                // Goals live on the "You" page since 2026-12-05; one home, not two.
                group("Plan and coach") {
                    pageRow(.training)
                    pageRow(.coach, value: coachEnabled ? String(localized: "On") : String(localized: "Off"))
                }
                // One "Strap" entry above holds the strap, its actions, battery and recording and the devices
                // (navigation round 2026-12-17); the watch keeps its own row while one is paired or is the wearer's
                // device. The row is the NOOP app on the watch, named so, because the watch can be the data source
                // (through Apple Health) while that app is not installed: when this installation cannot use it, the
                // row is greyed out with the one reason `AppleWatchAvailability` gives (signature, bundle, pairing).
                if watch.hasPairedWatch || repo.activeDeviceIsAppleWatch {
                    SettingsList {
                    if case .unusable(let reason) = AppleWatchAvailability.watchApp(
                        AppleWatchAvailabilityReader.facts(watch: watch)) {
                        // Grey says the watch app cannot be used here: a status, not a topic.
                        ForgeHubRowLabel(icon: SettingsIcon("applewatch", tint: .gray),
                                         title: Text("NOOP on Apple Watch"),
                                         subtitle: Text(verbatim: AppleWatchAvailabilityReader.text(reason)))
                            .opacity(0.5)
                            .accessibilityElement(children: .combine)
                    } else {
                        NavigationLink(value: ForgeSettingsRoute.appleWatch) {
                            ForgeHubRowLabel(icon: SettingsIcon("applewatch", topic: .device),
                                             title: Text("NOOP on Apple Watch"),
                                             subtitle: Text("Start page, zones, splits, animations"))
                        }
                        .buttonStyle(.plain)
                    }
                    }
                }
                group("Look and language") {
                    pageRow(.appearance, value: profileValue)
                    pageRow(.todayTrends)
                    pageRow(.languageUnits, value: languageValue)
                }
                group("Reminders and shortcuts") {
                    pageRow(.notifications, title: "Alerts and reminders")
                    pageRow(.siri)
                }
                group("Data and calculation") {
                    pageRow(.dataBackup)
                    NavigationLink(value: ForgeSettingsRoute.devicesSources) {
                        // Data sources are the water topic, which Data & Backup holds here; mint is free.
                        ForgeHubRowLabel(icon: SettingsIcon("square.and.arrow.down", hue: .mint),
                                         title: Text("Data sources"),
                                         subtitle: Text("Imports, Apple Health and where steps come from"))
                    }
                    .buttonStyle(.plain)
                    pageRow(.calculations)
                }
                group("Help and more") {
                    pageRow(.help)
                    pageRow(.roadmap)
                    pageRow(.lab)
                    pageRow(.about)
                }
            }
            .padding(.horizontal, NoopMetrics.screenHPadding)
            .padding(.top, NoopMetrics.space2)
            .padding(.bottom, NoopMetrics.space6)
        }
        // The plain canvas the tabs and every Settings page stand on: the colour belongs to the rows' tiles, not
        // to a wash behind the index (STYLE.md, no decorative gradients).
        .background(ForgeColor.canvas.ignoresSafeArea())
    }

    private static var headMark: CGFloat { NoopMetrics.space10 }

    @AppStorage(NoopVisualStyle.ForgeColorProfile.storageKey) private var profileRaw = NoopVisualStyle.ForgeColorProfile.colorful.rawValue

    private var profileValue: String {
        switch NoopVisualStyle.ForgeColorProfile.resolve(profileRaw) {
        case .colorful: return String(localized: "Colorful")
        case .stone: return String(localized: "Stone")
        case .slate: return String(localized: "Slate")
        case .sage: return String(localized: "Sage")
        case .ember: return String(localized: "Ember")
        }
    }

    /// The language the wearer picked, in its own name; nothing while the app follows the system.
    private var languageValue: String? {
        let language = AppLanguage.resolve(languageRaw)
        return language == .system ? nil : language.autonym
    }

    /// Keep a description where the page name alone leaves the destination ambiguous.
    private func pageRow(_ page: SettingsPage, title: LocalizedStringKey? = nil, value: String? = nil) -> some View {
        let showsSummary = [.todayTrends, .calculations, .dataBackup, .lab].contains(page)
        return NavigationLink(value: MoreDestination.settingsPage(page)) {
            ForgeHubRowLabel(icon: SettingsIcon(page.icon, tint: page.forgeTint),
                             title: title.map { Text($0) } ?? Text(page.title),
                             subtitle: showsSummary ? Text(page.subtitle) : nil, value: value)
        }
        .buttonStyle(LiquidPressStyle())
        .accessibilityHint(showsSummary ? Text("") : Text(page.subtitle))
    }

    private func group<Content: View>(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) -> some View {
        SettingsListGroup(title: title) { content() }
    }
}

/// A row of the index: the page's tile and name, and in grey under the name what the page holds. Also used
/// by the grouped pages (`ForgeSettingsHubs`), so a link row reads the same wherever it sits.
struct ForgeHubRowLabel: View {
    let icon: SettingsIcon
    let title: Text
    let subtitle: Text?
    var value: String? = nil
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // At the accessibility sizes the value moves under the subtitle, so a long translated name keeps the
        // row's width and the value is never cut.
        let stacked = dynamicTypeSize >= .xxLarge || (value?.count ?? 0) > 12
        HStack(spacing: NoopMetrics.space2) {
            HStack(spacing: SettingsListMetrics.gap) {
                SettingsTile(icon: icon)
                VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                    title
                        .font(.system(.body))
                        .foregroundStyle(ForgeColor.text)
                        .multilineTextAlignment(.leading)
                    if let subtitle {
                        subtitle.font(ForgeFont.caption)
                            .foregroundStyle(ForgeColor.secondary)
                            .multilineTextAlignment(.leading)
                    }
                    if stacked, let value { valueText(value) }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: NoopMetrics.space2)
            if !stacked, let value {
                valueText(value).fixedSize(horizontal: true, vertical: false)
            }
            Image(systemName: "chevron.forward")
                .font(.system(.footnote, weight: .semibold))
                .foregroundStyle(ForgeColor.tertiary)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, minHeight: SettingsListMetrics.rowHeight - 16)
        .contentShape(Rectangle())
    }

    /// The page's current choice, quiet and at the row's end as iOS Settings writes it.
    private func valueText(_ value: String) -> some View {
        Text(verbatim: value).font(ForgeFont.body).foregroundStyle(ForgeColor.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// The strap's row at the head of the index with its state under the name. Its own view, so the strap's
/// ticks redraw only this row. The state is the one strap battery status (`StrapBatteryStatusReader`)
/// the battery page and the strap settings show, so this row cannot claim a level they do not. The row carries
/// the strap page's device tile like every other row (owner, 2026-12-18); the level and how fresh it is are in
/// the line under the name, which is where the ring beside it used to repeat them.
private struct ForgeStrapRow: View {
    /// The ring's diameter, the profile photo's above it.
    var mark: CGFloat = 44

    var body: some View {
        StrapBatteryStatusReader { status, _ in
            row(status)
        }
    }

    private func row(_ status: StrapBatteryStatus) -> some View {
        let fraction = status.strapIsActive ? status.percent.map { CGFloat($0 / 100) } : nil
        return HStack(spacing: SettingsListMetrics.gap) {
            ZStack {
                Circle().strokeBorder(ForgeColor.fill, lineWidth: NoopMetrics.space1)
                if let fraction {
                    // Full colour for a level from the live link; a level from an earlier link is drawn
                    // quieter, so the ring never looks like a current reading it is not.
                    Circle().trim(from: 0, to: fraction)
                        .stroke(ForgeColor.charge.opacity(status.isLive ? 1 : 0.4),
                                style: StrokeStyle(lineWidth: NoopMetrics.space1, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .padding(NoopMetrics.spaceHalf)
                }
            }
            .padding(2.5)
            .frame(width: mark, height: mark)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                Text("Strap").font(.system(.headline)).foregroundStyle(ForgeColor.text)
                Text(StrapBatteryCopy.summary(status)).font(.system(.subheadline)).foregroundStyle(ForgeColor.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: NoopMetrics.space2)
            Image(systemName: "chevron.forward")
                .font(.system(.footnote, weight: .semibold))
                .foregroundStyle(ForgeColor.tertiary)
                .accessibilityHidden(true)
        }
        .padding(.vertical, NoopMetrics.space1)
        .contentShape(Rectangle())
    }
}
#endif
