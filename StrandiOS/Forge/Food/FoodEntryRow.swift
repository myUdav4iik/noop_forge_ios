#if os(iOS)
import SwiftUI
import StrandDesign
import StrandCore
import WhoopStore

/// One logged food: name, amount and brand, calories; a tap edits it, a hold offers copy and delete.
struct FoodEntryRow: View {
    let entry: FoodLogEntry
    let onEdit: (FoodLogEntry) -> Void
    let onCopy: (FoodLogEntry) -> Void
    let onDelete: (FoodLogEntry) -> Void

    var body: some View {
        Button(action: edit) {
            HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space3) {
                VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                    Text(title).font(ForgeFont.body).foregroundStyle(ForgeColor.text).lineLimit(2)
                    if !detail.isEmpty {
                        Text(detail).font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary).lineLimit(1)
                            .monospacedDigit()
                    }
                }
                Spacer(minLength: NoopMetrics.space2)
                // The same figure and edge as the meal's total above it (`FoodKcalFigure`).
                FoodKcalFigure(kcal: entry.totals["energy_kcal"])
            }
            .padding(.vertical, NoopMetrics.space3)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Copy to other days", systemImage: "doc.on.doc", action: copy)
            Button("Delete", systemImage: "trash", role: .destructive, action: delete)
        }
        .accessibilityHint(Text("Edit amount, time or meal"))
    }

    /// A database name like "Vollmilch frisch, 3,5 % Fett, pasteurisiert" reads as its first part; the rest
    /// moves to the grey line under it.
    private var nameParts: (title: String, rest: String?) {
        guard let comma = entry.name.range(of: ", ") else { return (entry.name, nil) }
        return (String(entry.name[..<comma.lowerBound]), String(entry.name[comma.upperBound...]))
    }
    private var title: String { nameParts.title }

    private var detail: String {
        var parts: [String] = []
        if let rest = nameParts.rest { parts.append(rest) }
        if let label = entry.portionLabel { parts.append(label) } else if let grams = entry.grams { parts.append("\(FoodText.grams(grams)) g") }
        if let brand = entry.brand { parts.append(brand) }
        return parts.joined(separator: " · ")
    }

    private func edit() { onEdit(entry) }
    private func copy() { onCopy(entry) }
    private func delete() { onDelete(entry) }
}
#endif
