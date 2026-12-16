#if os(iOS)
import SwiftUI
import StrandDesign
import StrandCore

/// One numeric field with its unit, empty meaning unknown. The figure keeps stable digits, so a column of them lines up.
struct FoodValueField: View {
    let title: String
    let unit: FoodNutrient.Unit
    @Binding var value: Double?

    var body: some View {
        LabeledContent(title) {
            HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space1) {
                TextField("–", value: $value, format: .number.precision(.fractionLength(0...2)))
                    .keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(minWidth: 64)
                    .monospacedDigit()
                Text(unitText).font(ForgeFont.metadata).foregroundStyle(ForgeColor.secondary)
                    .frame(minWidth: 28, alignment: .leading)
            }
        }
    }

    private var unitText: String {
        switch unit { case .kcal: "kcal"; case .g: "g"; case .mg: "mg"; case .ug: "µg" }
    }
}
#endif
