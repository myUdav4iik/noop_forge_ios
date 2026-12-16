#if os(iOS)
import SwiftUI
import StrandDesign

/// One small figure under the plate: a quiet label over the number, its unit small beside it, in the instrument's
/// monospaced face with stable digits. Takes an equal share of its row.
struct FoodEnergyFigure: View {
    let title: String
    let value: String
    var showsInfo = false

    var body: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
            HStack(spacing: NoopMetrics.space1) {
                Text(title).lineLimit(2).fixedSize(horizontal: false, vertical: true)
                if showsInfo { Image(systemName: "info.circle").imageScale(.small) }
            }
            .font(ForgeFont.dialLabel).foregroundStyle(ForgeColor.secondary)
            HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space1) {
                ForgeFont.figureText(value, size: 20).foregroundStyle(ForgeColor.text)
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .contentTransition(.numericText())
                Text(verbatim: "kcal").font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                    .lineLimit(1).fixedSize()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
#endif
