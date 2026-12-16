#if os(iOS)
import SwiftUI
import StrandDesign
import StrandCore
import StrandWatchLink

/// Settings › Apple Watch: how the watch app opens and how a workout behaves on the wrist. Listed only
/// while a watch is paired. Each change goes to the watch at once (`WatchWorkoutPrefs`).
struct ForgeWatchSettingsView: View {
    @AppStorage(WatchWorkoutPrefs.startPageKey) private var startPage = WatchWorkoutSettings.standard.startPage.rawValue
    @AppStorage(WatchWorkoutPrefs.zoneAlertsKey) private var zoneAlerts = WatchWorkoutSettings.standard.zoneAlerts
    @AppStorage(WatchWorkoutPrefs.splitAlertsKey) private var splitAlerts = WatchWorkoutSettings.standard.splitAlerts
    @AppStorage(WatchWorkoutPrefs.showsZonesKey) private var showsZones = WatchWorkoutSettings.standard.showsZones
    @State private var sportIds = WatchWorkoutPrefs.sportIds()
    @State private var addingSport = false

    var body: some View {
        ScrollView {
            // The Settings pages' own cards (`SettingsListGroup`): a title above, the rows with their tiles and
            // hairlines, the explanation under the card, so this page reads like the index that opens it.
            VStack(alignment: .leading, spacing: NoopMetrics.sectionSpacing) {
                SettingsListGroup(title: "When the app opens",
                                  note: Text("Swipe up or turn the Digital Crown for the other pages.")) {
                    FormRow(icon: SettingsIcon("applewatch", tint: ForgeColor.accent), label: "Start page") {
                        Picker("Start page", selection: $startPage) {
                            Text("Workouts").tag(WatchWorkoutSettings.StartPage.workouts.rawValue)
                            Text("Today").tag(WatchWorkoutSettings.StartPage.today.rawValue)
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .settingsMenuTint()
                    }
                }
                SettingsListGroup(title: "Workouts on the watch",
                                  note: Text("The ones you used last come first on the watch. Add or remove sports here or on the watch.")) {
                    ForEach(sportIds, id: \.self) { id in
                        sportRow(id)
                    }
                    Button {
                        addingSport = true
                    } label: {
                        HStack(spacing: SettingsListMetrics.gap) {
                            SettingsTile(icon: SettingsIcon("plus", tint: ForgeColor.accent))
                            Text("Add workout")
                                .font(.system(.body))
                                .foregroundStyle(ForgeColor.accent)
                            Spacer(minLength: 0)
                        }
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                SettingsListGroup(title: "During a workout",
                                  note: Text("Zones come from your heart rate settings in your profile. Splits follow your distance unit.")) {
                    toggle($showsZones, "Heart rate zones", "Show the zone view among the workout views",
                           symbol: "heart.circle.fill", tint: .red)
                    toggle($zoneAlerts, "Tap when the zone changes", "Off if you just want to train without zones",
                           symbol: "waveform.path", tint: .orange)
                        .disabled(!showsZones)
                    toggle($splitAlerts, "Split alerts", "A tap and the time at every kilometre or mile",
                           symbol: "flag.checkered", tint: .green)
                }
                SettingsList {
                    ForgeWatchMediaToggle()
                }
            }
            .padding(.horizontal, NoopMetrics.screenHPadding)
            .padding(.top, NoopMetrics.space2)
            .padding(.bottom, NoopMetrics.space8)
        }
        .background(ForgeColor.canvas.ignoresSafeArea())
        // The head every Settings page wears; the hub's row already uses this same "Apple Watch" key.
        .settingsHeader("Apple Watch")
        .onChange(of: startPage) { changed() }
        .onChange(of: zoneAlerts) { changed() }
        .onChange(of: splitAlerts) { changed() }
        .onChange(of: showsZones) { changed() }
        .onReceive(NotificationCenter.default.publisher(for: WatchWorkoutPrefs.changedNotification)) { _ in
            // An edit made on the watch lands here too.
            let stored = WatchWorkoutPrefs.sportIds()
            if stored != sportIds { sportIds = stored }
        }
        .sheet(isPresented: $addingSport) {
            ForgeWatchAddSportSheet(listed: Set(sportIds)) { id in
                setSports(WatchSportList.adding(id, to: sportIds))
            }
        }
    }

    private func sportRow(_ id: String) -> some View {
        HStack(spacing: SettingsListMetrics.gap) {
            SettingsTile(icon: SettingsIcon(sportSymbol(id), tint: ForgeColor.accent))
            Text(WorkoutSource.displaySport(id))
                .font(.system(.body))
                .foregroundStyle(ForgeColor.text)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: NoopMetrics.space2)
            Button {
                setSports(WatchSportList.removing(id, from: sportIds))
            } label: {
                Image(systemName: "minus.circle.fill")
                    .font(.title3)
                    .foregroundStyle(ForgeColor.destructive)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Remove \(WorkoutSource.displaySport(id))"))
        }
        .frame(minHeight: 44)
    }

    private func setSports(_ ids: [String]) {
        sportIds = ids
        WatchWorkoutPrefs.setSportIds(ids, at: Date())
    }

    private func changed() {
        NotificationCenter.default.post(name: WatchWorkoutPrefs.changedNotification, object: nil)
    }

    private func toggle(_ isOn: Binding<Bool>, _ title: LocalizedStringKey, _ subtitle: LocalizedStringKey,
                        symbol: String, tint: Color) -> some View {
        // The Settings pages' switch (`SettingsToggleRow`): the tile, the name, and here one grey line under it.
        Toggle(isOn: isOn) {
            HStack(spacing: SettingsListMetrics.gap) {
                SettingsTile(icon: SettingsIcon(symbol, tint: tint))
                VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                    Text(title).font(.system(.body)).foregroundStyle(ForgeColor.text)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(subtitle).font(.system(.subheadline)).foregroundStyle(ForgeColor.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .toggleStyle(.switch)
        .tint(StrandPalette.chargeColor)
    }
}
/// Every sport the watch can record that is not listed yet, searchable, as Apple's "Add Workout".
private struct ForgeWatchAddSportSheet: View {
    let listed: Set<String>
    let onAdd: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var sports: [(id: String, name: String)] {
        WatchTrainingPackBuilder.catalogue
            .map { (id: $0.rawValue, name: WorkoutSource.displaySport($0.rawValue)) }
            .filter { !listed.contains($0.id) }
            .filter { query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    var body: some View {
        NavigationStack {
            List(sports, id: \.id) { sport in
                Button {
                    onAdd(sport.id)
                    dismiss()
                } label: {
                    Label { Text(sport.name).foregroundStyle(ForgeColor.text) } icon: {
                        Image(systemName: sportSymbol(sport.id)).foregroundStyle(ForgeColor.accent)
                    }
                }
            }
            .searchable(text: $query)
            .navigationTitle(Text("Add workout"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
    }
}
#endif
