#if os(iOS)
import SwiftUI
import StrandDesign
import StrandCore

/// One nutrient: the average against the recommended amount, a thin bar, and on a tap the foods it mostly came from.
/// The badge is the nutrient's hue as a mark; the figures stand in the monospaced face at the trailing edge, so a
/// column of nutrients reads down one edge, and every bar starts under the name at the same inset.
struct FoodNutrientRow: View {
    let row: FoodNutrientReport.Row
    var pinned = false
    @State private var expanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: toggle) {
                HStack(alignment: .top, spacing: NoopMetrics.space3) {
                    FoodNutrientBadge(nutrient: row.nutrient)
                    VStack(alignment: .leading, spacing: NoopMetrics.space2) {
                        HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space1) {
                            Text(FoodText.nutrient(row.nutrient)).font(ForgeFont.body).foregroundStyle(ForgeColor.text)
                                .fixedSize(horizontal: false, vertical: true)
                            if pinned {
                                Image(systemName: "pin.fill").font(.caption2).foregroundStyle(ForgeColor.tertiary)
                                    .accessibilityLabel(Text("Pinned"))
                            }
                            if row.status == .attention {
                                Image(systemName: "exclamationmark.circle.fill").font(.caption).foregroundStyle(ForgeColor.effort)
                            }
                            Spacer(minLength: NoopMetrics.space2)
                            ForgeFont.figureText(FoodText.amount(row.average, row.nutrient), size: 15)
                                .foregroundStyle(ForgeColor.text)
                                .lineLimit(1).fixedSize()
                            if let reference = row.reference {
                                Text(reference.kind == .atLeast ? "of \(FoodText.amount(reference.amount, row.nutrient))"
                                                                : "max \(FoodText.amount(reference.amount, row.nutrient))")
                                    .font(ForgeFont.metadata).foregroundStyle(ForgeColor.secondary)
                                    .lineLimit(1).fixedSize()
                            }
                        }
                        if let reference = row.reference {
                            let scale = max(reference.amount, row.average)
                            FoodShareBar(share: row.average / max(0.0001, scale), tint: tint, height: 4)
                        }
                        if let note {
                            Text(note).font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            if expanded, !row.topFoods.isEmpty {
                VStack(alignment: .leading, spacing: NoopMetrics.space1) {
                    Text("Mostly from").font(ForgeFont.caption.weight(.semibold)).foregroundStyle(ForgeColor.secondary)
                    ForEach(row.topFoods, id: \.name) { source in
                        LabeledContent {
                            Text(FoodText.amount(source.amount, row.nutrient)).font(ForgeFont.metadata)
                        } label: {
                            Text(source.name).font(ForgeFont.caption)
                        }
                    }
                }
                .padding(.leading, 44)
                .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(.vertical, NoopMetrics.space3)
        .accessibilityElement(children: .combine)
        .accessibilityValue(Text(statusWord))
    }

    /// The nutrient's own colour; amber when it is outside what is recommended, grey when it cannot be judged.
    private var tint: Color {
        switch row.status {
        case .attention: ForgeColor.effort
        case .incomplete, .mostlyModel: ForgeColor.tertiary
        default: FoodNutrientBadge.tint(row.nutrient)
        }
    }

    private var statusWord: String {
        switch row.status {
        case .fine: String(localized: "In range")
        case .attention: row.reference?.kind == .atMost ? String(localized: "Above the recommendation") : String(localized: "Below the recommendation")
        case .incomplete: String(localized: "Not enough data")
        case .mostlyModel: String(localized: "Estimated")
        case .none: String(localized: "No recommendation")
        }
    }

    /// Said only when the figure cannot be read at face value.
    private var note: String? {
        switch row.status {
        case .incomplete: return String(localized: "Too few of your foods state it.")
        case .mostlyModel: return String(localized: "Mostly estimated by your coach.")
        default:
            let estimated = row.estimatedShare + row.modelShare
            return estimated >= 0.25 ? String(localized: "\(FoodText.percent(estimated)) estimated") : nil
        }
    }

    private func toggle() { withAnimation(reduceMotion ? nil : .smooth) { expanded.toggle() } }
}
#endif
