#if os(iOS)
import SwiftUI
import StrandDesign

// Analysis migration required: no. Moves the deleted-sleep list off the main Sleep page; the list, its
// recompute and its hide are `DeletedSleepNightsSection`'s, unchanged.

/// "Edit sleep periods", one quiet link at the foot of the Sleep page: the sleeps the wearer deleted, each with
/// its recompute and hide. Upkeep like this used to sit between the history and the goals, in the middle of
/// the page about last night.
struct ForgeSleepPeriodsView: View {
    /// Passed in so the recompute reaches the engine wherever this page is pushed from.
    let appModel: AppModel?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NoopMetrics.space3) {
                Text("A sleep you delete stays listed here, so a night deleted by mistake can come back.")
                    .font(ForgeFont.body).foregroundStyle(ForgeColor.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, NoopMetrics.space1)
                DeletedSleepNightsSection()
            }
            .padding(.horizontal, NoopMetrics.space4).padding(.top, NoopMetrics.space2).padding(.bottom, NoopMetrics.space8)
        }
        .background(ForgeBackground(tab: .sleep))
        .forgeDetailBar(title: String(localized: "Sleep periods"), showsTitle: true)
        .environment(\.dashboardAppModel, appModel)
    }
}

/// The quiet link that opens it: secondary text, no card, so it reads as upkeep rather than content.
struct ForgeSleepPeriodsLink: View {
    let appModel: AppModel?

    var body: some View {
        NavigationLink { ForgeSleepPeriodsView(appModel: appModel) } label: {
            HStack(spacing: NoopMetrics.space1) {
                Text("Edit sleep periods").font(.system(.subheadline, weight: .medium))
                Image(systemName: "chevron.right").font(.system(.caption, weight: .semibold))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(ForgeColor.secondary)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
#endif
