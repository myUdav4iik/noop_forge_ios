#if os(iOS)
import SwiftUI
import StrandDesign

/// The wearer's consent to copy exercise animations to the Apple Watch. Off by default. Turning it on
/// lets the watch bridge send small frame files of the exercises in the wearer's routines and recent
/// workouts (within 40 MB); turning it off sends a manifest that makes the watch delete them. The copy
/// goes phone to watch only, over the pairing; nothing leaves the wearer's own devices.
struct ForgeWatchMediaToggle: View {
    @AppStorage(WatchMediaPrefs.enabledKey) private var enabled = false
    @ObservedObject private var media = ExerciseMediaStore.shared

    var body: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space2) {
            Toggle(isOn: Binding(get: { enabled }, set: { on in
                enabled = on
                NotificationCenter.default.post(name: WatchMediaPrefs.changedNotification, object: nil)
            })) {
                VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                    Text("Exercise animations on Apple Watch")
                        .font(.system(.body)).foregroundStyle(ForgeColor.text)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Copies small animations of the exercises in your routines to your watch, up to 40 MB. They go from your iPhone to your watch only.")
                        .font(.system(.subheadline)).foregroundStyle(ForgeColor.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            // The Settings pages' switch colour (`SettingsToggleRow`).
            .toggleStyle(.switch)
            .tint(StrandPalette.chargeColor)
            if enabled && !media.isAvailable {
                Text("Download the exercise media on the Exercise media page first. Your watch gets the animations after that.")
                    .font(.system(.footnote)).foregroundStyle(ForgeColor.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
#endif
