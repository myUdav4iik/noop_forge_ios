#if os(iOS)
import SwiftUI
import StrandDesign
import StrandCore
import WhoopStore

/// The Food page's favourites (2026-11-21): kept meals first, then starred foods, side by side. A meal is logged
/// with one tap; a food opens its amount, set to what was eaten last time.
struct FoodFavouritesBar: View {
    let meals: [FoodSavedMeal]
    let foods: [FoodItem]
    let logMeal: (FoodSavedMeal) -> Void
    let pickFood: (FoodItem) -> Void
    var editMeal: (FoodSavedMeal) -> Void = { _ in }
    var removeMeal: (FoodSavedMeal) -> Void = { _ in }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: NoopMetrics.space2) {
                ForEach(meals) { meal in
                    tile(motif: FoodSavedMealRow.motif(meal), title: meal.name,
                         detail: "\(FoodText.kcal(FoodLog.kcal(of: meal))) kcal") { logMeal(meal) }
                        .accessibilityLabel(Text("Log \(meal.name) again"))
                        .contextMenu {
                            Button("Edit meal", systemImage: "pencil") { editMeal(meal) }
                            Button("Remove from favourites", systemImage: "star.slash", role: .destructive) { removeMeal(meal) }
                        }
                }
                ForEach(foods) { food in
                    tile(motif: FoodGroupMotif.forFoodId(food.id) ?? FoodGroupMotif.forGroup(food.group), title: food.name,
                         detail: "\(FoodText.kcal(food.per100g[.energyKcal])) kcal / 100 g") { pickFood(food) }
                }
            }
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned)
        .contentMargins(.horizontal, NoopMetrics.space4, for: .scrollContent)
        .padding(.horizontal, -NoopMetrics.space4)
    }

    private func tile(motif: FoodGroupMotif?, title: String, detail: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: NoopMetrics.space3) {
                FoodThumbnail(motif: motif, size: 40)
                VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                    Text(title).font(ForgeFont.body.weight(.semibold)).foregroundStyle(ForgeColor.text).lineLimit(1)
                    Text(detail).font(ForgeFont.dialLabel).foregroundStyle(ForgeColor.secondary).lineLimit(1)
                }
                // Logging is the page's action, so the plus wears the page's ink rather than the energy red.
                Image(systemName: "plus").font(ForgeFont.caption.weight(.bold)).foregroundStyle(ForgeColor.nutritionInk)
            }
            .padding(.leading, NoopMetrics.space2)
            .padding(.trailing, NoopMetrics.space3)
            .padding(.vertical, NoopMetrics.space2)
            .frame(maxWidth: 240, alignment: .leading)
            .forgeCard(padding: 0)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
#endif
