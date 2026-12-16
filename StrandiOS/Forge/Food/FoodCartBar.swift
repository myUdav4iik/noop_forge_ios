#if os(iOS)
import SwiftUI
import StrandDesign
import StrandCore

/// The cart above the keyboard: what will be added, the meal and time, and one button with the total.
struct FoodCartBar: View {
    @Binding var cart: [FoodCartLine]
    @Binding var meal: FoodLog.MealKind?
    @Binding var time: Date
    let saving: Bool
    let add: () -> Void
    /// Keeps what is in the cart as a meal to log again later; nil hides it.
    var saveAsMeal: (() -> Void)? = nil
    /// The day's energy with this cart, when it takes a losing day clearly over the goal (`FoodGoalState.overWarning`).
    var overGoal: (dayKcal: Double, goalKcal: Double)? = nil

    var body: some View {
        VStack(spacing: NoopMetrics.space2) {
            ScrollView(.horizontal) {
                HStack(spacing: NoopMetrics.space2) {
                    ForEach(cart) { line in
                        HStack(spacing: NoopMetrics.space1) {
                            Text("\(line.item.name) · \(FoodText.grams(line.grams)) g").lineLimit(1).monospacedDigit()
                            Button("Remove", systemImage: "xmark.circle.fill") { remove(line) }.labelStyle(.iconOnly)
                                .foregroundStyle(ForgeColor.secondary)
                                .frame(minWidth: 32, minHeight: 32)
                                .contentShape(.rect)
                        }
                        .font(ForgeFont.caption)
                        .padding(.leading, NoopMetrics.space3).padding(.trailing, NoopMetrics.space1)
                        .background(ForgeColor.fill, in: .capsule)
                        .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .scrollIndicators(.hidden)
            .animation(.smooth, value: cart.map(\.id))
            // Meal, time and keeping the cart as a meal on one line; the add button has a line of its own, so its
            // figure never wraps.
            HStack(spacing: NoopMetrics.space2) {
                FoodMealPicker(meal: $meal).labelsHidden().fixedSize()
                DatePicker("Time", selection: $time, displayedComponents: [.hourAndMinute]).labelsHidden()
                Spacer(minLength: NoopMetrics.space2)
                if let saveAsMeal {
                    Button(action: saveAsMeal) {
                        Label("Keep", systemImage: "star")
                            .font(ForgeFont.caption.weight(.semibold))
                            .foregroundStyle(ForgeColor.nutritionInk)
                            .lineLimit(1)
                            .padding(.horizontal, NoopMetrics.space3)
                            .frame(minHeight: 32)
                            .background(ForgeColor.fill, in: .capsule)
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text("Save as meal"))
                }
            }
            if let overGoal {
                Label(String(localized: "With this, today comes to \(FoodText.kcal(overGoal.dayKcal)) of \(FoodText.kcal(overGoal.goalKcal)) kcal."),
                      systemImage: "exclamationmark.circle")
                    .font(ForgeFont.caption).foregroundStyle(ForgeColor.effortInk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.opacity)
            }
            // The sheet's one main action in the Nutrition tab's own colour, as the page's Add food button (one colour
            // per place, review 2026-11-28), with the total in stable digits.
            Button(action: add) {
                Group {
                    if saving { ProgressView().tint(ForgeColor.onNutritionAccent) }
                    else { Text("Add \(cart.count) · \(FoodText.kcal(total)) kcal").lineLimit(1).monospacedDigit() }
                }
            }
            .buttonStyle(ForgePrimaryButtonStyle(tint: ForgeColor.nutritionAccent, onTint: ForgeColor.onNutritionAccent))
            .disabled(saving)
        }
        .padding(NoopMetrics.space3)
        // The whole bar takes touches: a tap between its controls must not reach the list behind it.
        .contentShape(.rect)
        .background(.regularMaterial)
    }

    private var total: Double? { NutrientAmounts.sum(cart.map(\.totals))[.energyKcal] }
    private func remove(_ line: FoodCartLine) { cart.removeAll { $0.id == line.id } }
}
#endif
