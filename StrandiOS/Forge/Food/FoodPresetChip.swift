#if os(iOS)
import SwiftUI
import StrandDesign

/// A tappable amount ("1 portion (40 g)", "100 g"); the chosen one in the page's sand, its figures in stable digits.
struct FoodPresetChip: View {
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .font(ForgeFont.caption.weight(selected ? .semibold : .regular))
            .monospacedDigit()
            .foregroundStyle(selected ? ForgeColor.onNutritionAccent : ForgeColor.text)
            .padding(.horizontal, NoopMetrics.space3).padding(.vertical, NoopMetrics.space2)
            .background(selected ? ForgeColor.nutritionAccent : ForgeColor.raised, in: .capsule)
            .frame(minHeight: 44)
            .contentShape(.capsule)
            .buttonStyle(.plain)
            .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
#endif
