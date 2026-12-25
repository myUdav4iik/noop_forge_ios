#if os(iOS)
import SwiftUI
import StrandCore
import StrandAnalytics
import StrandDesign

/// The day the Food page shows: the day before and after a tap away, the date itself opens a calendar, and a
/// way back to today whenever another day is shown (owner, 2026-11-25). Swiping and the week strip still work.
struct FoodDayPicker: View {
    @Bindable var model: ForgeFoodModel
    @State private var choosing = false

    static func title(_ day: String, now: Date = .now) -> String {
        // Today and yesterday by the logical day (04:00 roll), the day the page opens on.
        let today = Repository.logicalDay(now)
        if day == Repository.localDayKey(today) { return String(localized: "Today") }
        if let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today),
           day == Repository.localDayKey(yesterday) { return String(localized: "Yesterday") }
        guard let date = WeightSeries.date(forDay: day) else { return day }
        return date.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.activeLocale))
    }

    var body: some View {
        HStack(spacing: NoopMetrics.space1) {
            Button("Previous day", systemImage: "chevron.left") { model.shiftDay(by: -1) }
                .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
            Spacer(minLength: 0)
            Button { choosing = true } label: {
                HStack(spacing: NoopMetrics.space2) {
                    Text(Self.title(model.day)).font(ForgeFont.cardTitle).foregroundStyle(ForgeColor.text)
                        .fixedSize(horizontal: false, vertical: true)
                    Image(systemName: "calendar").font(ForgeFont.body).foregroundStyle(ForgeColor.secondary)
                }
                .frame(minHeight: 44)
            }
            .accessibilityHint(Text("Choose a day"))
            if !model.isToday {
                // The chip's inset tone with the tab's ink, as the page's other small controls (ForgeChip).
                Button("Today") { model.day = Repository.logicalDayKey(.now) }
                    .font(ForgeFont.body.weight(.semibold))
                    .padding(.horizontal, NoopMetrics.space3).padding(.vertical, NoopMetrics.space1 + NoopMetrics.spaceHalf)
                    .background(Capsule().fill(ForgeColor.fill))
                    .frame(minHeight: 44)
                    .contentShape(.rect)
                    .transition(.opacity)
            }
            Spacer(minLength: 0)
            Button("Next day", systemImage: "chevron.right") { model.shiftDay(by: 1) }
                .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
        }
        // The Nutrition tab's own ink for what can be pressed (one colour per place, review 2026-11-28).
        .tint(ForgeSection.nutrition.accent)
        .buttonStyle(.plain)
        .foregroundStyle(ForgeSection.nutrition.accent)
        .animation(.easeOut(duration: 0.2), value: model.isToday)
        .sheet(isPresented: $choosing) {
            NavigationStack {
                DatePicker("Choose a day", selection: chosenDate, in: ...Repository.logicalDay(.now), displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .environment(\.locale, AppLanguage.activeLocale)
                    .padding(.horizontal, NoopMetrics.space4)
                    .navigationTitle("Choose a day")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { choosing = false } } }
                Spacer(minLength: 0)
            }
            .tint(ForgeSection.nutrition.accent)
            .presentationDetents([.medium, .large])
        }
    }

    /// The shown day as a date for the calendar, written back as the local day key the page reads.
    private var chosenDate: Binding<Date> {
        Binding(get: { WeightSeries.date(forDay: model.day) ?? .now },
                set: { model.day = Repository.localDayKey($0) })
    }
}
#endif
