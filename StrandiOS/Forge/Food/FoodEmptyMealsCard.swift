#if os(iOS)
import SwiftUI
import StrandDesign
import StrandCore

/// The day's meals with nothing logged yet, one slim row each with its own plus (owner, 2026-12-03).
struct FoodEmptyMealsCard: View {
    let slots: [FoodAddSlot]
    let add: (FoodAddSlot) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(slots) { slot in
                if slot != slots.first { Divider() }
                Button { add(slot) } label: {
                    HStack {
                        Text(FoodText.meal(slot.kind)).font(ForgeFont.body).foregroundStyle(ForgeColor.text)
                        Spacer()
                        Image(systemName: "plus").font(.body.weight(.semibold)).foregroundStyle(ForgeColor.nutritionInk)
                    }
                    .frame(minHeight: 48)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: "\(String(localized: "Add food")), \(FoodText.meal(slot.kind))"))
            }
        }
        .padding(.horizontal, NoopMetrics.space4)
        .padding(.vertical, NoopMetrics.space1)
        // The same card, edge and inset as a logged meal, so empty and full meals read as one list.
        .forgeCard(padding: 0)
    }
}
#endif
