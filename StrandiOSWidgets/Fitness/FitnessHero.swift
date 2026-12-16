import SwiftUI
import StrandDesign

/// The widget's figure: large where it fits, a size down where it does not, never squeezed. The redesign sets it
/// monospaced (`StrandFont.numberText`) at the three styles' default sizes.
struct FitnessHero: View {
    let value: String
    var unit: String?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            figure(.title2, size: 22)
            figure(.title3, size: 20)
            figure(.headline, size: 17)
        }
    }

    private func figure(_ style: Font.TextStyle, size: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            if WidgetForge.isOn {
                StrandFont.numberText(value, size: size)
            } else {
                Text(value).font(.system(style).weight(.bold)).fontDesign(.rounded).monospacedDigit()
            }
            if let unit {
                Text(unit).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            }
        }
        .lineLimit(1)
    }
}
