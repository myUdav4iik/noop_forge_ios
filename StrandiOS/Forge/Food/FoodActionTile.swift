#if os(iOS)
import SwiftUI
import StrandDesign

/// One large action tile: symbol over title, the symbol in the page's ink (what can be pressed), on the inset tone.
struct FoodActionTile: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: NoopMetrics.space1) {
                Image(systemName: systemImage).font(.title3).bold().foregroundStyle(ForgeColor.nutritionInk)
                Text(title).font(ForgeFont.caption.weight(.medium)).foregroundStyle(ForgeColor.text)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, NoopMetrics.space2)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(ForgeColor.raised, in: .rect(cornerRadius: ForgeRadius.card, style: .continuous))
            .contentShape(.rect(cornerRadius: ForgeRadius.card, style: .continuous))
        }
        .buttonStyle(LiquidPressStyle())
    }
}
#endif
