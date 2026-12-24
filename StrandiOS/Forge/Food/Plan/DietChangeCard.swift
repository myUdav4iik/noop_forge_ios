#if os(iOS)
import SwiftUI
import StrandCore
import StrandDesign

/// The coach's proposed plan change (owner, 2026-11-10): what it changes, today's calories before and after, the coach's
/// reason, and the choice. Confirming applies it through `DietPlanChange` and the plan save, with every safety line.
struct DietChangeCard: View {
    let model: ForgeFoodModel
    let change: DietPlanChange
    let onDone: () -> Void

    private var next: DietPlan? {
        guard let plan = model.plan else { return nil }
        return change.apply(to: plan, today: today, weightKg: model.currentWeightKg ?? plan.startWeightKg)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space3) {
            Label("Your coach suggests", systemImage: "bubble.left.fill")
                .font(ForgeFont.body.weight(.semibold)).foregroundStyle(ForgeColor.secondary)
            ForEach(lines, id: \.self) {
                Label($0, systemImage: "arrow.right.circle.fill")
                    .labelStyle(TintedIconLabel(tint: ForgeSection.nutrition.accent))
                    .font(ForgeFont.body.weight(.semibold)).foregroundStyle(ForgeColor.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !change.rationale.isEmpty {
                Text(change.rationale).font(ForgeFont.body).foregroundStyle(ForgeColor.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let plan = model.plan, let next, let before = model.plannedKcal(on: today, plan: plan),
               let after = model.plannedKcal(on: today, plan: next) {
                Text("Today: \(FoodText.kcal(before)) kcal → \(FoodText.kcal(after)) kcal")
                    .font(ForgeFont.body.weight(.semibold).monospacedDigit()).foregroundStyle(ForgeColor.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // The choice: applying in the tab's own colour as its other main buttons, declining as the inset action;
            // stacked at large text sizes.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: NoopMetrics.space2) { actions }
                VStack(spacing: NoopMetrics.space2) { actions }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .forgeCard()
    }

    @ViewBuilder private var actions: some View {
        Button {
            if let next { model.savePlan(next) }
            onDone()
        } label: { Text("Apply").lineLimit(1) }
        .buttonStyle(ForgePrimaryButtonStyle(tint: ForgeColor.nutritionAccent, onTint: ForgeColor.onNutritionAccent))
        Button(action: onDone) { Text("Not now").lineLimit(1) }
            .buttonStyle(ForgeSecondaryButtonStyle(tint: ForgeSection.nutrition.accent))
    }

    private var today: String { Repository.logicalDayKey(.now) }

    private var lines: [String] {
        var out: [String] = []
        if let g = change.goal { out.append(String(localized: "Goal: \(DietText.goal(g))")) }
        if let p = change.pacePercent { out.append(String(localized: "Pace: \(DietText.percent(p)) a week")) }
        if let f = change.form { out.append(String(localized: "Way of eating: \(DietText.form(f))")) }
        if let b = change.dietBreakEveryWeeks {
            out.append(b == 0 ? String(localized: "No diet breaks") : String(localized: "A week at maintenance every \(b) weeks"))
        }
        if let s = change.dayShift { out.append(String(localized: "Moved to training days: \(DietText.percent(s * 100))")) }
        if change.breakWeekNow == true { out.append(String(localized: "A break week from today")) }
        return out
    }
}
#endif
