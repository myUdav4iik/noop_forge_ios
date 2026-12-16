#if os(iOS)
import SwiftUI
import StrandDesign

/// Asks once whether the food reminders may start: a morning look back and an evening reminder only when one meal
/// can still close a gap. Notifications stay off until the wearer says yes, as everywhere in the project.
struct FoodReminderInvite: View {
    let accept: () -> Void
    let decline: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space3) {
            Label("Daily look back", systemImage: "bell.badge")
                .font(ForgeFont.cardTitle).foregroundStyle(ForgeColor.text)
            Text("Each morning your note and goal from yesterday, and on Mondays the week. In the evening only when one meal can still close a gap.")
                .font(ForgeFont.body).foregroundStyle(ForgeColor.secondary)
                .fixedSize(horizontal: false, vertical: true)
            // Side by side while both fit, stacked at large text sizes so neither word wraps mid-button.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: NoopMetrics.space2) { actions }
                VStack(spacing: NoopMetrics.space2) { actions }
            }
        }
        .forgeCard(radius: ForgeRadius.card, padding: NoopMetrics.space4)
    }

    /// The Nutrition tab's own colour for the main button, as its other main buttons (one colour per place, review
    /// 2026-11-28), not the look's blue; declining is the quieter inset action beside it.
    @ViewBuilder private var actions: some View {
        Button(action: accept) { Text("Turn on").lineLimit(1) }
            .buttonStyle(ForgePrimaryButtonStyle(tint: ForgeColor.nutritionAccent, onTint: ForgeColor.onNutritionAccent))
        Button(action: decline) { Text("Not now").lineLimit(1) }
            .buttonStyle(ForgeSecondaryButtonStyle(tint: ForgeSection.nutrition.accent))
    }
}
#endif
