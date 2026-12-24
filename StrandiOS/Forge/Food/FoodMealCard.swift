#if os(iOS)
import SwiftUI
import StrandCore
import StrandDesign
import WhoopStore

/// One meal: its name, time and calories, a menu for the whole meal, and its entries. The meal's energy and every
/// entry's energy end on one trailing edge, in the monospaced face, so the column adds up by eye; the meal's
/// protein, carbohydrate and fat sit under its name as a proportion bar with their grams.
struct FoodMealCard: View {
    let meal: FoodLog.Meal
    var picture: FoodMealPicture.Source? = nil
    let onEdit: (FoodLogEntry) -> Void
    let onCopy: ([FoodLogEntry]) -> Void
    let onRecipe: ([FoodLogEntry]) -> Void
    /// Keeps the meal as a favourite, to log it again in one tap.
    var onKeep: (([FoodLogEntry]) -> Void)? = nil
    let onDelete: ([FoodLogEntry]) -> Void
    /// Adds a food to this meal.
    let onAdd: () -> Void
    /// Pot names by recipe id, so a pot portion shows as one dish under its pot's name (N4).
    var potNames: [String: String] = [:]
    /// The hidden single plates' recipe ids and what keeps one ("Save as dish").
    var keepableDishes: Set<String> = []
    var onKeepDish: (([FoodLogEntry]) -> Void)? = nil
    /// Asked before a whole meal of several dishes goes (`UndoDelete.needsConfirmation`); the undo bar follows.
    @State private var confirmingDelete = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let picture {
                FoodMealPicture(source: picture).padding(.bottom, NoopMetrics.space3)
            }
            HStack(alignment: .center, spacing: NoopMetrics.space2) {
                HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space2) {
                    Text(FoodText.meal(meal.kind)).font(ForgeFont.cardTitle).foregroundStyle(ForgeColor.text)
                    Text(meal.start, format: .dateTime.hour().minute()).font(ForgeFont.metadata)
                        .foregroundStyle(ForgeColor.secondary)
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                Button("Add food", systemImage: "plus", action: onAdd)
                    .labelStyle(.iconOnly)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(ForgeColor.nutritionInk)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(.rect)
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(verbatim: "\(String(localized: "Add food")), \(FoodText.meal(meal.kind))"))
                Menu("Meal actions", systemImage: "ellipsis.circle") {
                    if onKeep != nil, meal.entries.contains(where: { $0.grams != nil }) {
                        Button("Keep as favourite", systemImage: "star", action: keepMeal)
                    }
                    Button("Copy to other days", systemImage: "doc.on.doc", action: copyMeal)
                    if meal.entries.contains(where: { $0.grams != nil }) {
                        Button("Save as recipe", systemImage: "book.closed", action: recipeMeal)
                    }
                    Button("Delete meal", systemImage: "trash", role: .destructive, action: deleteMeal)
                }
                .labelStyle(.iconOnly)
                .foregroundStyle(ForgeColor.secondary)
                .frame(minWidth: 44, minHeight: 44)
            }
            .padding(.trailing, -NoopMetrics.space3)
            // At accessibility sizes the grams take a line of their own above the energy, which keeps the trailing edge.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: NoopMetrics.space3) {
                    FoodMacroSplit(totals: meal.totals)
                    Spacer(minLength: 0)
                    FoodKcalFigure(kcal: meal.totals[.energyKcal], emphasis: true)
                }
                VStack(alignment: .trailing, spacing: NoopMetrics.space2) {
                    FoodMacroSplit(totals: meal.totals).frame(maxWidth: .infinity, alignment: .leading)
                    FoodKcalFigure(kcal: meal.totals[.energyKcal], emphasis: true)
                }
            }
            .padding(.bottom, NoopMetrics.space1)
            ForEach(FoodLog.dishes(meal.entries)) { dish in
                Divider()
                if dish.portionId != nil {
                    FoodPortionRow(dish: dish, name: dish.recipeId.flatMap { potNames[$0] }, onEdit: onEdit,
                                   onCopy: onCopy, onDelete: onDelete,
                                   onSaveDish: dish.recipeId.map(keepableDishes.contains) == true
                                       ? onKeepDish.map { keep in { keep(dish.entries) } } : nil)
                } else if let entry = dish.entries.first {
                    FoodEntryRow(entry: entry, onEdit: onEdit, onCopy: { onCopy([$0]) }, onDelete: { onDelete([$0]) })
                }
            }
        }
        .forgeCard()
        .confirmationDialog(Text("Delete \(FoodText.meal(meal.kind))?"), isPresented: $confirmingDelete,
                            titleVisibility: .visible) {
            Button("Delete meal", role: .destructive) { onDelete(meal.entries) }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("All \(FoodLog.dishes(meal.entries).count) foods of this meal go. You can undo it right after.")
        }
    }

    private func copyMeal() { onCopy(meal.entries) }
    private func recipeMeal() { onRecipe(meal.entries) }
    private func keepMeal() { onKeep?(meal.entries) }
    private func deleteMeal() {
        if UndoDelete.needsConfirmation(.meal, count: FoodLog.dishes(meal.entries).count) {
            confirmingDelete = true
        } else {
            onDelete(meal.entries)
        }
    }
}

/// A portion from a pot: one dish, named after the pot, with its ingredients folded under it. Copying or deleting
/// it takes the whole portion; a tap on an ingredient edits only that one in this portion.
struct FoodPortionRow: View {
    let dish: FoodLog.Dish
    let name: String?
    let onEdit: (FoodLogEntry) -> Void
    let onCopy: ([FoodLogEntry]) -> Void
    let onDelete: ([FoodLogEntry]) -> Void
    /// Keeps a single plate's dish; nil for a pot portion.
    var onSaveDish: (() -> Void)? = nil
    @State private var expanded = false

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { expanded.toggle() }
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(name ?? String(localized: "Portion from a pot")).font(.body).foregroundStyle(ForgeColor.text).lineLimit(2)
                        // The fold mark sits by the count, so the calories stay in the column of every other row.
                        HStack(spacing: 4) {
                            Text("\(dish.entries.count) ingredients")
                            Image(systemName: "chevron.down")
                                .font(.caption2.weight(.semibold))
                                .rotationEffect(.degrees(expanded ? 180 : 0))
                        }
                        .font(.footnote).foregroundStyle(ForgeColor.secondary)
                    }
                    Spacer(minLength: 8)
                    Text(FoodText.kcal(dish.totals[.energyKcal])).font(ForgeFont.rounded(17, .medium)).monospacedDigit()
                        .foregroundStyle(ForgeColor.text)
                }
                .padding(.vertical, 12)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityValue(Text(expanded ? "Expanded" : "Collapsed"))
            .contextMenu {
                if let onSaveDish {
                    Button("Save as dish", systemImage: "book.closed", action: onSaveDish)
                }
                Button("Copy to other days", systemImage: "doc.on.doc") { onCopy(dish.entries) }
                Button("Delete portion", systemImage: "trash", role: .destructive) { onDelete(dish.entries) }
            }
            if expanded {
                // Set in by one step, with the same rows and hairlines as the meal, so the ingredients read as parts
                // of the dish and not as meals of their own.
                ForEach(dish.entries) { entry in
                    Divider().padding(.leading, 16)
                    FoodEntryRow(entry: entry, onEdit: onEdit, onCopy: { _ in onCopy(dish.entries) },
                                 onDelete: { _ in onDelete(dish.entries) })
                        .padding(.leading, 16)
                }
            }
        }
    }
}

/// An energy figure at the trailing edge of a meal or an entry: the number in the monospaced face with "kcal" small
/// beside it. One view for both, so a meal's total and its entries line up on the same edge in the same face.
struct FoodKcalFigure: View {
    let kcal: Double?
    var emphasis = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.spaceHalf) {
            ForgeFont.figureText(FoodText.kcal(kcal), size: emphasis ? 20 : 17)
                .foregroundStyle(ForgeColor.text)
                .contentTransition(.numericText())
            Text(verbatim: "kcal").font(ForgeFont.dialLabel).foregroundStyle(ForgeColor.secondary)
        }
        .lineLimit(1)
        .fixedSize()
    }
}

/// A meal's protein, carbohydrate and fat: their grams in the monospaced face, each after a short mark in its ring's
/// colour, over a thin bar split by the energy each brings. The plate's legend names the colours; VoiceOver reads the
/// names with the grams.
struct FoodMacroSplit: View {
    let totals: NutrientAmounts

    struct Part { let nutrient: FoodNutrient; let grams: Double; let kcal: Double; let tint: Color }

    /// The energy factors come from the core's one table (`FoodEnergy.factors`), the one a label's figure uses.
    private var parts: [Part] {
        [(FoodNutrient.proteinG, ForgeColor.protein), (FoodNutrient.carbsG, ForgeColor.carbs), (FoodNutrient.fatG, ForgeColor.fat)]
            .map { nutrient, tint in
                let grams = totals[nutrient] ?? 0
                let factor = FoodEnergy.factors.first { $0.nutrient == nutrient }?.kcalPerGram ?? 0
                return Part(nutrient: nutrient, grams: grams, kcal: grams * factor, tint: tint)
            }
    }

    var body: some View {
        let parts = parts
        let energy = parts.reduce(0) { $0 + $1.kcal }
        HStack(spacing: NoopMetrics.space3) {
            ForEach(parts, id: \.nutrient) { part in
                HStack(alignment: .center, spacing: NoopMetrics.space1) {
                    RoundedRectangle(cornerRadius: 1.5, style: .continuous).fill(part.tint)
                        .frame(width: NoopMetrics.space2, height: 3)
                    Text(verbatim: "\(FoodText.grams(part.grams)) g").font(ForgeFont.metadata)
                        .foregroundStyle(ForgeColor.secondary)
                }
            }
        }
        .lineLimit(1)
        .padding(.bottom, energy > 0 ? NoopMetrics.space2 : 0)
        // The split under the grams, as wide as they are: each macronutrient's share of the energy they bring.
        .overlay(alignment: .bottom) {
            if energy > 0 {
                Canvas { context, size in
                    let gap: CGFloat = 1
                    let shown = parts.filter { $0.kcal > 0 }
                    let usable = size.width - gap * CGFloat(max(0, shown.count - 1))
                    var x: CGFloat = 0
                    for part in shown {
                        let width = usable * CGFloat(part.kcal / energy)
                        context.fill(Path(roundedRect: CGRect(x: x, y: 0, width: width, height: size.height),
                                          cornerRadius: size.height / 2), with: .color(part.tint))
                        x += width + gap
                    }
                }
                .frame(height: 3)
            }
        }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: parts.map { "\(FoodText.nutrient($0.nutrient)) \(FoodText.grams($0.grams)) g" }
            .joined(separator: ", ")))
    }
}
#endif
