#if os(iOS)
import SwiftUI
import Charts
import StrandCore
import WhoopStore
import StrandDesign

/// The last weeks' notes as bars on a labelled 0 to 10 axis, each bar the seven days ending on its date.
struct FoodNoteTrend: View {
    let notes: [FoodQuality.Note]

    var body: some View {
        Chart(notes, id: \.day) { note in
            BarMark(x: .value("Week", label(note.day)), y: .value("Note", note.score), width: .ratio(0.6))
                // Flat bars in the note's own colour: the chart's colour is its data, not a decoration (STYLE.md).
                .foregroundStyle(ForgeColor.nutrientLeaf)
                .clipShape(.rect(cornerRadius: NoopMetrics.space1))
                .annotation(position: .top) {
                    Text(FoodText.note(note.score)).font(ForgeFont.dialLabel).foregroundStyle(ForgeColor.secondary)
                        .monospacedDigit()
                }
        }
        .chartYScale(domain: 0...10)
        // Measured axes in the instrument's face: hairline grid, mono labels.
        .chartYAxis {
            AxisMarks(values: [0, 5, 10]) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: NoopMetrics.hairlineWidth)).foregroundStyle(ForgeColor.separator)
                AxisValueLabel().font(ForgeFont.dialLabel).foregroundStyle(ForgeColor.secondary)
            }
        }
        .chartXAxis {
            AxisMarks { _ in AxisValueLabel().font(ForgeFont.dialLabel).foregroundStyle(ForgeColor.secondary) }
        }
        .frame(height: 160)
        .padding(.vertical, NoopMetrics.space2)
        .spokenChart(String(localized: "Food note of the last weeks"), .dated(notes.compactMap { note in
            WeightSeries.date(forDay: note.day).map { (date: $0, value: note.score) }
        }), as: .number(decimals: 1))
    }

    private func label(_ day: String) -> String {
        guard let date = WeightSeries.date(forDay: day) else { return day }
        return date.formatted(.dateTime.day().month(.abbreviated))
    }
}
#endif
