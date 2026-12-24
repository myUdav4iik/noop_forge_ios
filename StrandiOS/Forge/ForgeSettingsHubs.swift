#if os(iOS)
import SwiftUI
import StrandDesign
import StrandCore
import WhoopStore

// The redesign's grouped Settings pages (navigation proposal, 2026-11): one entry where there used to be
// several. Each row opens the page that already holds those controls, so no setting moves or disappears;
// only the index gets shorter.

/// Both hubs identify the selected source. Connection and charge belong to the live status controls.
private struct ForgeDeviceManagementLink: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        NavigationLink(value: MoreDestination.devices) {
            VStack(alignment: .leading, spacing: NoopMetrics.space1) {
                ForgeHubRowLabel(icon: SettingsIcon("sensor.tag.radiowaves.forward.fill"),
                                 title: Text("Devices"),
                                 subtitle: Text("Strap, chest strap, ring, Apple Watch"))
                if let registry = model.deviceRegistry {
                    ActiveDeviceName(registry: registry)
                }
            }
            .multilineTextAlignment(.leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private struct ActiveDeviceName: View {
        @ObservedObject var registry: DeviceRegistry

        var body: some View {
            if let device = registry.devices.first(where: { $0.status == .active && !$0.isImportSource }) {
                Label {
                    Text(verbatim: String(localized: "Active") + " · " + device.displayName)
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(ForgeColor.accent)
                        .accessibilityHidden(true)
                }
                .font(ForgeFont.body.weight(.medium))
                .foregroundStyle(ForgeColor.text)
                .padding(.leading, SettingsListMetrics.separatorInset)
            }
        }
    }
}

/// Keep device selection, battery and strap actions ahead of recording preferences.
struct ForgeStrapSettingsView<DeviceRow: View>: View {
    @ViewBuilder var deviceRow: () -> DeviceRow

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NoopMetrics.sectionSpacing) {
                SettingsList {
                    ForgeDeviceManagementLink()
                    NavigationLink {
                        BatteryDetailView(inSettings: true)
                    } label: {
                        SettingsLinkLabel(icon: SettingsIcon("battery.100percent"), title: Text("Strap battery"))
                    }
                    .buttonStyle(.plain)
                    NavigationLink(value: MoreDestination.settingsPage(.strapActions)) {
                        ForgeHubRowLabel(icon: SettingsIcon(SettingsPage.strapActions.icon),
                                         title: Text("Strap Actions"), subtitle: Text(SettingsPage.strapActions.subtitle))
                    }
                    .buttonStyle(.plain)
                }
                // The one manual sync on the iPhone since the Health Monitor left it.
                SyncStatusSection()
                SettingsView(embedded: [.strap])
                SettingsView(embedded: [.heartRateSharing])
                VStack(alignment: .leading, spacing: NoopMetrics.space2) {
                    SettingsListTitle(title: "Battery & Recording")
                    PowerSavingView(embedded: true)
                }
            }
            .padding(.horizontal, NoopMetrics.screenHPadding)
            .padding(.top, NoopMetrics.space2)
            .padding(.bottom, NoopMetrics.space8)
        }
        .background(ForgeColor.canvas.ignoresSafeArea())
        .environment(\.settingsTint, .blue)
        .settingsHeader("Strap")
    }
}

/// Data sources: the imports and readers that feed NOOP and where the steps come from. The devices themselves are
/// under Strap.
struct ForgeDevicesSourcesView: View {
    @EnvironmentObject private var repo: Repository
    @EnvironmentObject private var intelligence: IntelligenceEngine
    @AppStorage(StepsSource.defaultsKey) private var stepsSourceRaw = StepsSource.automatic.rawValue
    @AppStorage(HealthWearableSourceSettings.preferredKey) private var wearableRaw = HealthWearableSource.automatic
    @EnvironmentObject private var health: HealthKitBridge
    @UnobservedAppModel private var model: AppModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NoopMetrics.sectionSpacing) {
                SettingsList { ForgeDeviceManagementLink() }
                wearablePicker
                stepsSourcePicker
                SettingsView(embedded: [.steps])
                SettingsListGroup(title: "Bring in history") {
                    // Apple Health holds the water topic here, so the imports take indigo.
                    link(.dataSources, SettingsIcon("square.and.arrow.down.fill", hue: .indigo), Text("Imports"))
                    link(.appleHealth, SettingsIcon("heart.fill", topic: .water), Text(verbatim: "Apple Health"))
                    link(.miBand, SettingsIcon("figure.walk.motion", topic: .device), Text(verbatim: "Mi Band"))
                    link(.fusedRecord, SettingsIcon("square.stack.3d.up.fill", topic: .coach), Text("Values by source"))
                }
            }
            .padding(.horizontal, NoopMetrics.screenHPadding)
            .padding(.top, NoopMetrics.space2)
            .padding(.bottom, NoopMetrics.space8)
        }
        .background(ForgeColor.canvas.ignoresSafeArea())
        .environment(\.settingsTint, .teal)
        .settingsHeader("Data sources")
    }

    private func link(_ destination: MoreDestination, _ icon: SettingsIcon, _ title: Text,
                      info: Text? = nil) -> some View {
        NavigationLink(value: destination) {
            SettingsLinkLabel(icon: icon, title: title, info: info)
        }
        .buttonStyle(.plain)
    }

    /// Which wearable NOOP reads from Apple Health in place of a strap (`HealthWearableSource`): automatic or one
    /// the last sync found. Shown only when more than one wrote to Health. A pick reads that wearable's history
    /// again. The Android twin is `WearableFromCard`.
    @ViewBuilder private var wearablePicker: some View {
        let found = HealthWearableSourceSettings.candidates().filter { $0.kind != .phone }
        if found.count > 1 {
            SettingsListGroup(title: "Wearable",
                              info: Text("NOOP reads one wearable from Apple Health so two never mix. Automatic keeps the one that measured the most nights. A change reads that wearable's history again.")) {
                Picker(selection: $wearableRaw) {
                    Text("Automatic").tag(HealthWearableSource.automatic)
                    ForEach(found, id: \.key) { source in Text(verbatim: source.name).tag(source.key) }
                } label: {
                    Text("Wearable")
                }
                .pickerStyle(.menu)
                .padding(.vertical, NoopMetrics.space1)
            }
            .onChange(of: wearableRaw) { _, _ in
                Task {
                    await HealthSyncRefreshCoordinator.run(
                        sync: { await health.sync() },
                        refresh: { await model.refreshAfterAppleHealthSync(authorized: health.auth == .authorized) })
                }
            }
        }
    }

    /// Where the daily steps come from (`StepsSource`), read by the one steps resolver. A new choice rebuilds the
    /// AgeLess weeks, the only stored values that read steps, and refreshes the screens.
    private var stepsSourcePicker: some View {
        SettingsListGroup(title: "Steps from",
                          info: repo.activeDeviceIsAppleWatch ? Text("Automatic takes the count Apple Health holds.")
                                                              : Text("Automatic takes the strap's count first, then the phone's.")) {
            VStack(spacing: 0) {
                stepOption(.automatic, Text("Automatic"))
                // No strap, no strap count: the choice is left out while the Apple Watch is the active device.
                if !repo.activeDeviceIsAppleWatch {
                    Divider()
                    stepOption(.strap, Text("Strap"))
                }
                Divider()
                stepOption(.phone, Text(verbatim: "Apple Health"))
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(Text("Steps from"))
        }
        .onChange(of: stepsSourceRaw) { _, _ in
            Task {
                if let store = await repo.storeHandle() {
                    try? await DailyAnalysis.deleteHealthspanWeeks(store: store, deviceId: repo.deviceId)
                }
                await intelligence.analyzeRecent(allowDayReuse: false)
                await repo.refresh()
            }
        }
    }

    private func stepOption(_ source: StepsSource, _ label: Text) -> some View {
        let selected = source.rawValue == stepsSourceRaw
        return Button {
            if !selected { stepsSourceRaw = source.rawValue }
        } label: {
            HStack(spacing: NoopMetrics.space2) {
                label.foregroundStyle(ForgeColor.text)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if selected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(ForgeColor.accent)
                        .accessibilityHidden(true)
                }
            }
            .frame(minHeight: NoopMetrics.controlHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// How NOOP scores: the guide in words and the model working on this iPhone, as two tabs of one page.
/// Before, the guide was "How scores work" in Settings and the model "How Scoring Works" in More.
struct ForgeHowScoresView: View {
    let onClose: () -> Void
    @State private var part = 0

    var body: some View {
        VStack(spacing: 0) {
            Picker("Part", selection: $part) {
                Text("Explained").tag(0)
                Text("Your model").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, NoopMetrics.screenHPadding)
            .padding(.vertical, NoopMetrics.space2)
            if part == 0 {
                ScoringGuideView(onClose: onClose)
            } else {
                IntelligenceView()
            }
        }
        .background(ForgeColor.canvas.ignoresSafeArea())
        .navigationTitle(Text("How NOOP scores"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
#endif
