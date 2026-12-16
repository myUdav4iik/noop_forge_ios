#if os(iOS)
import SwiftUI
import StrandCore
import StrandDesign

/// Where more protein comes from (owner, 2026-11-10), opened by the protein suggestion: the plan's own goal beside
/// last week's mean, so the figure matches the plan page, and the food groups richest in protein with an everyday
/// portion. Groups the wearer's plan leaves out (vegetarian, vegan) are not offered.
struct DietProteinSheet: View {
    let goalG: Double
    let meanG: Double?
    let addon: DietAddon?
    @Environment(\.dismiss) private var dismiss

    /// The groups and a portion's protein, shared with Android (`DietProteinSources`).
    private var groups: [(FoodGroupMotif, Int)] {
        DietProteinSources.groups(addon: addon).map { ($0.group, $0.grams) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: NoopMetrics.space4) {
                    VStack(alignment: .leading, spacing: NoopMetrics.space2) {
                        Text("Your plan: \(Int(goalG.rounded())) g a day").font(ForgeFont.section).foregroundStyle(ForgeColor.text)
                            .monospacedDigit()
                            .fixedSize(horizontal: false, vertical: true)
                        if let meanG {
                            Text("Last week on average \(Int(meanG.rounded())) g, about \(Int(max(0, goalG - meanG).rounded())) g short.")
                                .font(ForgeFont.body).foregroundStyle(ForgeColor.secondary)
                                .monospacedDigit()
                                .fixedSize(horizontal: false, vertical: true)
                            // A portion from the list brings about 30 g.
                            let portions = DietProteinSources.portionsToClose(goalG: goalG, meanG: meanG)
                            if portions > 0 {
                                Text(portions == 1 ? String(localized: "One more portion from this list a day closes it.")
                                                   : String(localized: "About \(portions) more portions from this list a day close it."))
                                    .font(ForgeFont.body).foregroundStyle(ForgeColor.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .forgeCard()
                    VStack(spacing: 0) {
                        ForEach(Array(groups.enumerated()), id: \.offset) { i, g in
                            HStack(spacing: NoopMetrics.space3) {
                                Image(FoodMealPicture.assetName(g.0)).resizable().scaledToFill()
                                    .frame(width: 56, height: 44)
                                    .clipShape(.rect(cornerRadius: ForgeRadius.inner, style: .continuous))
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                                    Text(FoodText.motif(g.0)).font(ForgeFont.cardTitle).foregroundStyle(ForgeColor.text)
                                        .fixedSize(horizontal: false, vertical: true)
                                    Text(portion(g.0)).font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                Spacer(minLength: NoopMetrics.space2)
                                // One localized string, since the unit is translated ("г", "克"); stable digits.
                                Text("\(g.1) g").font(ForgeFont.cardTitle).monospacedDigit().foregroundStyle(ForgeColor.text)
                                    .fixedSize()
                            }
                            .padding(.vertical, NoopMetrics.space3)
                            .accessibilityElement(children: .combine)
                            if i < groups.count - 1 { Divider().overlay(ForgeColor.separator) }
                        }
                    }
                    .forgeCard()
                    Text("Protein per everyday portion, rounded from common food tables.")
                        .font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(NoopMetrics.space4)
            }
            .background(ForgeBackground(tab: .nutrition))
            .navigationTitle("More protein")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
        }
        // The Nutrition tab's own ink for Done (one colour per place, review 2026-11-28).
        .tint(ForgeSection.nutrition.accent)
        .presentationDetents([.medium, .large])
    }

    private func portion(_ m: FoodGroupMotif) -> String {
        switch m {
        case .poultry: String(localized: "A chicken or turkey breast, 150 g")
        case .meat: String(localized: "Lean beef or pork, 150 g")
        case .fish: String(localized: "A fillet of fish, 150 g")
        case .dairy: String(localized: "Skyr, quark or cottage cheese, 250 g")
        case .legumes: String(localized: "Cooked lentils, beans or chickpeas, 200 g")
        case .eggs: String(localized: "Two eggs")
        default: ""
        }
    }
}
#endif
