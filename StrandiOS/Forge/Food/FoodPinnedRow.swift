#if os(iOS)
import SwiftUI
import StrandDesign
import StrandCore

/// One pinned nutrient for the day: the amount eaten against the recommended one, and a thin bar.
struct FoodPinnedRow: View {
    let nutrient: FoodNutrient
    let row: FoodNutrientReport.Row?

    var body: some View {
        HStack(alignment: .top, spacing: NoopMetrics.space3) {
            FoodNutrientBadge(nutrient: nutrient)
            VStack(alignment: .leading, spacing: NoopMetrics.space2) {
                // The same row as the nutrient page's (`FoodNutrientRow`): figures in the monospaced face at the
                // trailing edge, the bar under the name.
                HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space1) {
                    Text(FoodText.nutrient(nutrient)).font(ForgeFont.body).foregroundStyle(ForgeColor.text)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: NoopMetrics.space2)
                    ForgeFont.figureText(FoodText.amount(eaten, nutrient), size: 15).foregroundStyle(ForgeColor.text)
                        .lineLimit(1).fixedSize()
                        .contentTransition(.numericText())
                    if let reference = row?.reference {
                        Text(reference.kind == .atLeast ? "of \(FoodText.amount(reference.amount, nutrient))"
                                                        : "max \(FoodText.amount(reference.amount, nutrient))")
                            .font(ForgeFont.metadata).foregroundStyle(ForgeColor.secondary)
                            .lineLimit(1).fixedSize()
                    }
                }
                if let reference = row?.reference {
                    let scale = max(reference.amount, eaten)
                    FoodShareBar(share: eaten / max(0.0001, scale), tint: tint(reference), height: 4)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var eaten: Double { row?.today ?? 0 }

    /// The nutrient's own colour while it is fine; amber when a limit is passed.
    private func tint(_ reference: FoodReference.Value) -> Color {
        reference.kind == .atMost && eaten > reference.amount ? ForgeColor.effort : FoodNutrientBadge.tint(nutrient)
    }
}
#endif
