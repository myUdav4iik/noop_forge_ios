#if os(iOS)
import SwiftUI
import StrandDesign
import StrandCore

/// The day's food note as one line on the Day view; a tap opens what it is made of. The whole card is in History.
struct FoodNoteLine: View {
    let day: Result<FoodQuality.Note, FoodQuality.MissingError>?
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            HStack(spacing: NoopMetrics.space2) {
                Label("Nutrition quality", systemImage: "leaf.fill")
                    .font(ForgeFont.body.weight(.semibold)).foregroundStyle(ForgeColor.text)
                    .labelStyle(TintedIconLabel(tint: ForgeColor.nutrientLeaf))
                    .lineLimit(1)
                Spacer(minLength: 8)
                if let note {
                    // The figure in the instrument's face, the word beside it in the score's colour.
                    HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space1) {
                        ForgeFont.figureText(FoodText.note(note.score), size: 17).foregroundStyle(ForgeColor.text)
                            .contentTransition(.numericText())
                        Text(verbatim: FoodText.noteWord(note.score)).font(ForgeFont.body.weight(.semibold))
                            .foregroundStyle(FoodQualityRing.tint(note.score))
                    }
                    .lineLimit(1)
                } else {
                    ForgeFont.figureText("–", size: 17).foregroundStyle(ForgeColor.secondary)
                }
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(ForgeColor.tertiary)
            }
            .padding(.horizontal, NoopMetrics.space4)
            .frame(minHeight: 48)
            .forgeCard(padding: 0)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .animation(.smooth, value: note?.score)
    }

    private var note: FoodQuality.Note? { if case .success(let n) = day { n } else { nil } }
}
#endif
