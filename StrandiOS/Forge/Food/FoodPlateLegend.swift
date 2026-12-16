#if os(iOS)
import SwiftUI
import StrandDesign

/// The three macronutrients beside the plate, each by its ring's colour: grams eaten and the day's goal. The name is
/// the label the colour pairs with; the grams stand in the monospaced face, so the three rows line up digit for digit.
struct FoodPlateLegend: View {
    let macros: [FoodPlate.Macro]

    var body: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space3) {
            ForEach(macros, id: \.name) { macro in
                VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                    HStack(spacing: NoopMetrics.space2) {
                        RoundedRectangle(cornerRadius: 1.5, style: .continuous).fill(macro.tint)
                            .frame(width: NoopMetrics.space2, height: 3)
                            .accessibilityHidden(true)
                        Text(macro.name).font(ForgeFont.dialLabel).foregroundStyle(ForgeColor.secondary)
                    }
                    HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space1) {
                        Text("\(FoodText.grams(macro.grams))").font(ForgeFont.figure(20)).foregroundStyle(ForgeColor.text)
                            .contentTransition(.numericText())
                        Text(macro.goal.map { "/ \(FoodText.grams($0)) g" } ?? "g").font(ForgeFont.metadata)
                            .foregroundStyle(ForgeColor.secondary)
                    }
                    .lineLimit(1)
                    .padding(.leading, NoopMetrics.space4)
                    .animation(.smooth, value: macro.grams)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
#endif
