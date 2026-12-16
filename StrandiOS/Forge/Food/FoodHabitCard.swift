#if os(iOS)
import SwiftUI
import StrandDesign
import StrandCore

/// "As usual": a meal eaten on several of the last days, offered again at its time of day. Quieter than a logged
/// meal, so it reads as a suggestion; one tap adds it, the other hides it for today.
struct FoodHabitCard: View {
    let habit: FoodRepeat.Suggestion
    let picture: FoodMealPicture.Source?
    let add: () -> Void
    let dismiss: () -> Void

    var body: some View {
        HStack(spacing: NoopMetrics.space3) {
            if case .motif(let motif) = picture {
                FoodThumbnail(motif: motif, size: 56)
            } else if let picture {
                FoodMealPicture(source: picture, height: 56).frame(width: 56).clipped()
            }
            VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                Text("As usual · \(FoodText.meal(habit.kind))").font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                Text(names).font(ForgeFont.body).foregroundStyle(ForgeColor.text).lineLimit(2)
                Text("\(FoodText.kcal(kcal)) kcal").font(ForgeFont.metadata).foregroundStyle(ForgeColor.secondary)
            }
            Spacer(minLength: NoopMetrics.space2)
            // Adding is the page's action: its ink, not the energy red the plate's ring carries.
            Button("Add", systemImage: "plus.circle.fill", action: add)
                .labelStyle(.iconOnly).font(.title2).tint(ForgeColor.nutritionInk)
                .frame(minWidth: 44, minHeight: 44)
            Button("Not today", systemImage: "xmark", action: dismiss)
                .labelStyle(.iconOnly).font(.footnote.weight(.semibold)).tint(ForgeColor.secondary)
                .frame(minWidth: 44, minHeight: 44)
        }
        .forgeCard(padding: NoopMetrics.space3)
        .opacity(0.86)
        .accessibilityElement(children: .contain)
    }

    /// The foods by their short names ("Haferflocken, Vollmilch").
    private var names: String {
        habit.entries.map { $0.name.components(separatedBy: ", ").first ?? $0.name }.joined(separator: ", ")
    }

    private var kcal: Double { habit.entries.reduce(0) { $0 + ($1.totals["energy_kcal"] ?? 0) } }
}
#endif
