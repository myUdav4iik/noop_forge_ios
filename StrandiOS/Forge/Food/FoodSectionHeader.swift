#if os(iOS)
import SwiftUI
import StrandDesign

/// A section's title standing in the scene above its card, as the score pages set theirs; with an action it opens
/// the section's own page.
struct FoodSectionHeader: View {
    let title: String
    var action: (() -> Void)? = nil

    var body: some View {
        if let action {
            Button(action: action) { label(chevron: true) }.buttonStyle(.plain)
        } else {
            label(chevron: false)
        }
    }

    private func label(chevron: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space2) {
            Text(title).font(ForgeFont.section).foregroundStyle(ForgeColor.text)
            if chevron {
                Image(systemName: "chevron.right").font(.headline).foregroundStyle(ForgeColor.tertiary)
            }
            Spacer()
        }
        .padding(.horizontal, NoopMetrics.space1)
        .frame(minHeight: chevron ? 44 : nil)
        .contentShape(.rect)
        .accessibilityAddTraits(.isHeader)
    }
}
#endif
