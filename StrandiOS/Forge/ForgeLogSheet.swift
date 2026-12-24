#if os(iOS)
import SwiftUI
import PhotosUI
import StrandDesign
import StrandAnalytics
import StrandCore
import WhoopStore

/// What the redesign's Log sheet can open. The shell maps each to a screen that already exists, so the
/// sheet only gathers the entry points that were spread over the quick-action menu, Today and More.
enum ForgeLogChoice: Hashable {
    case coachWrite, coachSpeak
    /// A photo for the coach to read (PNG, base64), when the provider can read one.
    case coachPhoto(String)
    case workout, weight, journal, drink, energy, sleep, labMarkers, breathe, liveHeartRate
    /// The fasting timer: the sheet starts or ends the fast itself, the shell then shows it on the Nutrition page.
    case fasting
    /// A live session now, or back to the one running; `workout` adds one that already happened.
    case startWorkout
    /// The wearer's own day status: active, sick, injured or on a break.
    case status
}

/// Keep the common actions in fixed positions. A recent secondary action can move up into the first screen.
struct ForgeLogSheet: View {
    let onPick: (ForgeLogChoice) -> Void
    /// Whether the coach's provider can read a photo; the Photo button only shows when it can.
    var acceptsPhotos = false
    var workoutActive = false
    @EnvironmentObject private var repo: Repository
    @State private var photoItem: PhotosPickerItem?
    @AppStorage(CoachFeaturePrefs.enabledKey) private var coachFeatureEnabled = false
    /// A secondary entry can move up beside the common actions on the next visit.
    @AppStorage("forge.logSheet.lastItem") private var lastItemID = ""
    @AppStorage(HydrationStore.enabledKey) private var hydrationEnabled = false
    @State private var waterML: Double?
    /// The journal's one-tap sets ("Morning": creatine, magnesium): one tap enters all of them for today, now.
    @State private var stacks: [JournalStack] = []
    @Environment(\.dismiss) private var dismiss
    @State private var appliedStacks = Set<String>()
    /// The one fast the core stores, so the entry reads "Start fast" or "End fast".
    @ObservedObject private var fasting = ForgeFastingModel.shared
    @State private var pendingStacks = Set<String>()
    @State private var failedStacks = Set<String>()
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private struct Item: Identifiable {
        /// Stable across languages: the title is translated, this is what the sheet remembers.
        let id: String
        let choice: ForgeLogChoice
        let title: String
        let systemImage: String
        enum Placement { case session, daily, more }
        var placement: Placement = .daily
        /// The colour of the area the entry belongs to (training, sleep, food, health, recovery), neutral for notes:
        /// fourteen hues read as a toy box (screenshot review 2026-12-14).
        var tint: Color = ForgeColor.accent
    }

    /// The prototype's order. Blood pressure and biomarkers open the lab book (blood pressure is one of its
    /// paired markers); mood and medication open the journal, where both are logged. Each entry takes its topic's
    /// hue (menu colours, 2026-12-18); fifteen entries are more than there are hues, so the two repeats sit far
    /// apart in the grid: Breathe shares cyan with Fasting, Live heart rate orange with Start workout.
    private var direct: [Item] {
        [
            Item(id: "startWorkout", choice: .startWorkout, title: workoutActive ? String(localized: "Return to workout") : String(localized: "Start workout"), systemImage: "figure.run", placement: .session, tint: ForgeSection.training.accent),
            Item(id: "workout", choice: .workout, title: String(localized: "Log past workout"), systemImage: "figure.walk", placement: .session, tint: ForgeSection.training.accent),
            Item(id: "weight", choice: .weight, title: String(localized: "Weight"), systemImage: "figure.stand", tint: ForgeSection.health.accent),
            Item(id: "status", choice: .status, title: String(localized: "Status"), systemImage: "bolt.fill", tint: ForgeSection.recovery.accent),
            Item(id: "journal", choice: .journal, title: String(localized: "Journal"), systemImage: "book.fill", tint: ForgeColor.secondary),
            Item(id: "drink", choice: .drink, title: String(localized: "Drink"), systemImage: "drop.fill", tint: ForgeSection.nutrition.accent),
            Item(id: "food", choice: .energy, title: String(localized: "Food"), systemImage: "fork.knife", tint: ForgeSection.nutrition.accent),
            Item(id: "fasting", choice: .fasting,
                 title: fasting.running == nil ? String(localized: "Start fast") : String(localized: "End fast"),
                 systemImage: "timer", tint: ForgeSection.nutrition.accent),
            Item(id: "sleep", choice: .sleep, title: String(localized: "Sleep"), systemImage: "moon.fill", tint: ForgeSection.sleep.accent),
            Item(id: "bloodPressure", choice: .labMarkers, title: String(localized: "Blood pressure"), systemImage: "drop.fill", placement: .more, tint: ForgeSection.health.accent),
            Item(id: "mood", choice: .journal, title: String(localized: "Mood"), systemImage: "face.smiling.inverse", placement: .more, tint: ForgeColor.secondary),
            Item(id: "records", choice: .labMarkers, title: String(localized: "Health records"), systemImage: "flask.fill", placement: .more, tint: ForgeSection.health.accent),
            Item(id: "medication", choice: .journal, title: String(localized: "Medication"), systemImage: "cross.case.fill", placement: .more, tint: ForgeSection.health.accent),
            Item(id: "breathe", choice: .breathe, title: String(localized: "Breathe"), systemImage: "wind", placement: .more, tint: ForgeSection.recovery.accent),
            Item(id: "liveHR", choice: .liveHeartRate, title: String(localized: "Live heart rate"), systemImage: "heart.fill", placement: .more, tint: ForgeSection.health.accent),
        ]
    }

    var body: some View {
        let items = direct
        let more = items.filter { $0.placement == .more }
        ScrollView {
            VStack(alignment: .leading, spacing: NoopMetrics.space5) {
                VStack(spacing: NoopMetrics.space3) {
                    HStack {
                        Text("Add entry").font(ForgeFont.section).foregroundStyle(ForgeColor.text)
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(ForgeFont.section).foregroundStyle(ForgeColor.secondary)
                                .frame(width: 44, height: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("Close"))
                    }
                    workoutButtons(items.filter { $0.placement == .session })
                    LazyVGrid(columns: columns(tileCount), spacing: NoopMetrics.space2) {
                        ForEach(items.filter { $0.placement == .daily }) { item in
                            Button { pick(item) } label: {
                                tile(Text(verbatim: item.title), item.systemImage, tint: item.tint)
                            }
                            .buttonStyle(LiquidPressStyle())
                        }
                    }
                    if let last = more.first(where: { $0.id == lastItemID }) { againRow(last) }
                    if hydrationEnabled { waterCounter }
                }
                group("More") {
                    VStack(spacing: 0) {
                        ForEach(more.filter { $0.id != lastItemID }) { item in
                            Button { pick(item) } label: {
                                HStack(spacing: NoopMetrics.space3) {
                                    Image(systemName: item.systemImage)
                                        .foregroundStyle(item.tint).frame(width: NoopMetrics.space6)
                                        .accessibilityHidden(true)
                                    Text(verbatim: item.title).font(ForgeFont.body).foregroundStyle(ForgeColor.text)
                                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                                    Spacer(minLength: 0)
                                    Image(systemName: "chevron.right").font(ForgeFont.caption)
                                        .foregroundStyle(ForgeColor.tertiary).accessibilityHidden(true)
                                }
                                .padding(.vertical, NoopMetrics.space2)
                                .frame(minHeight: NoopMetrics.controlHeight)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(LiquidPressStyle())
                        }
                    }
                    .padding(.horizontal, NoopMetrics.space4)
                    .forgeCard(radius: ForgeRadius.card, padding: 0)
                }
                // Mood and medication with one tap, taken back on the line below (`QuickLog`).
                ForgeQuickLogCard()
                if coachFeatureEnabled {
                    group("Log with the coach") {
                        LazyVGrid(columns: columns(min(tileCount, acceptsPhotos ? 3 : 2)), spacing: NoopMetrics.space2) {
                            coachButton(.coachWrite, "Write", "bubble.left.fill")
                            coachButton(.coachSpeak, "Speak", "mic.fill")
                            if acceptsPhotos {
                                let label = coachIcon("Photo", "camera.fill")
                                PhotosPicker(selection: $photoItem, matching: .images) { label }
                                .buttonStyle(LiquidPressStyle())
                            }
                        }
                    }
                }
                if !stacks.isEmpty {
                    group("Your sets") {
                        FlowRows(spacing: NoopMetrics.space2) {
                            ForEach(stacks, id: \.id) { stack in
                                Button { Task { await apply(stack) } } label: {
                                    HStack(spacing: NoopMetrics.space2) {
                                        Image(systemName: appliedStacks.contains(stack.id) ? "checkmark.circle.fill" : "square.stack.fill")
                                            .font(.system(.subheadline, weight: .semibold))
                                            .foregroundStyle(ForgeColor.accent)
                                        VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                                            Text(verbatim: stack.name).font(ForgeFont.body).foregroundStyle(ForgeColor.text)
                                            if failedStacks.contains(stack.id) {
                                                Text("Try again").font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                                            }
                                        }
                                        .fixedSize(horizontal: false, vertical: true)
                                    }
                                    .padding(.horizontal, NoopMetrics.space4)
                                    .padding(.vertical, NoopMetrics.space1)
                                    .frame(minHeight: 44)
                                    .background(Capsule().fill(ForgeColor.fill))
                                    .contentShape(Capsule())
                                }
                                .buttonStyle(LiquidPressStyle())
                                .disabled(appliedStacks.contains(stack.id) || pendingStacks.contains(stack.id))
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, NoopMetrics.screenHPadding)
            .padding(.top, NoopMetrics.space3)
            .padding(.bottom, NoopMetrics.space6)
        }
        .background(ForgeColor.canvas.ignoresSafeArea())
        .onChange(of: photoItem) { _, item in
            Task { await handlePhoto(item) }
        }
        .task { stacks = (try? await repo.storeHandle()?.journalStacks()) ?? [] }
        .task { await fasting.load(repo: repo) }
        .task(id: hydrationEnabled) {
            guard hydrationEnabled else { return }
            waterML = await repo.hydrationTotal(day: Repository.logicalDayKey(Date()))
        }
    }

    private var tileCount: Int {
        dynamicTypeSize.isAccessibilitySize ? 1 : (dynamicTypeSize >= .xxLarge ? 2 : 3)
    }

    private func workoutButtons(_ items: [Item]) -> some View {
        let layout = dynamicTypeSize >= .xxLarge
            ? AnyLayout(VStackLayout(spacing: NoopMetrics.space2))
            : AnyLayout(HStackLayout(spacing: NoopMetrics.space2))
        return layout {
            ForEach(items) { item in
                let button = Button { pick(item) } label: {
                    Text(verbatim: item.title).fixedSize(horizontal: false, vertical: true)
                }
                if item.choice == .startWorkout {
                    button.buttonStyle(ForgePrimaryButtonStyle(tint: item.tint, onTint: ForgeColor.onTrainingAccent))
                } else {
                    button.buttonStyle(ForgeSecondaryButtonStyle(tint: item.tint))
                }
            }
        }
    }

    private func columns(_ count: Int) -> [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: NoopMetrics.space2, alignment: .top), count: count)
    }

    /// A titled group of the sheet: its name, then its choices 12 points under it.
    private func group<Content: View>(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space3) {
            Text(title)
                .font(ForgeFont.cardTitle)
                .foregroundStyle(ForgeColor.text)
                .accessibilityAddTraits(.isHeader)
                .legibleOnPhoto()
            content()
        }
    }

    private func tile(_ title: Text, _ symbol: String, tint: Color) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(HStackLayout(spacing: NoopMetrics.space3))
            : AnyLayout(VStackLayout(spacing: NoopMetrics.space2))
        return layout {
            Image(systemName: symbol)
                .font(ForgeFont.section)
                .foregroundStyle(tint)
                .accessibilityHidden(true)
            title
                .font(ForgeFont.body)
                .foregroundStyle(ForgeColor.text)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, NoopMetrics.space1)
        .padding(.vertical, NoopMetrics.space3)
        .frame(maxWidth: .infinity, minHeight: 44)
        .forgeCard(radius: ForgeRadius.card, padding: 0)
        .contentShape(RoundedRectangle(cornerRadius: ForgeRadius.card, style: .continuous))
    }

    /// Enters the set's entries for today at the current time.
    private func apply(_ stack: JournalStack) async {
        guard !appliedStacks.contains(stack.id), pendingStacks.insert(stack.id).inserted else { return }
        defer { pendingStacks.remove(stack.id) }
        failedStacks.remove(stack.id)
        guard let store = await repo.storeHandle() else {
            failedStacks.insert(stack.id)
            return
        }
        let day = JournalBookModel.today
        do {
            try await JournalBook.apply(stack: stack, store: store, day: day, minuteOfDay: JournalBookModel.minuteNow())
            repo.journalWritten(day: day)
            appliedStacks.insert(stack.id)
        } catch {
            failedStacks.insert(stack.id)
        }
    }

    private func pick(_ item: Item) {
        if item.choice == .fasting {
            // Starting or ending a fast is no entry to log again; the sheet runs it and the shell shows the clock.
            Task { await fasting.toggle(repo: repo) }
        } else {
            lastItemID = item.id
        }
        onPick(item.choice)
    }

    /// The entry logged last, offered again first: most days a wearer logs the same thing they did before.
    private func againRow(_ item: Item) -> some View {
        Button { pick(item) } label: {
            HStack(spacing: NoopMetrics.space3) {
                Image(systemName: item.systemImage)
                    .font(.system(.body, weight: .semibold))
                    .foregroundStyle(item.tint)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(item.tint.opacity(ForgeOpacity.wash)))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                    Text("Log again").font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                    Text(item.title).font(.system(.body, weight: .semibold)).foregroundStyle(ForgeColor.text)
                }
                Spacer(minLength: 8)
                Image(systemName: "arrow.clockwise").foregroundStyle(ForgeColor.tertiary)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 52)
            .forgeCard(radius: ForgeRadius.card, padding: NoopMetrics.space3)
        }
        .buttonStyle(LiquidPressStyle())
    }

    /// Water counted in place: the day's total and two taps that add a cup or a bottle, the same amounts and
    /// the same store the water page logs through.
    private var waterCounter: some View {
        // At the accessibility sizes the two buttons take a row of their own under the total.
        let stacked = dynamicTypeSize >= .xxLarge
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: NoopMetrics.space3))
                             : AnyLayout(HStackLayout(spacing: NoopMetrics.space3))
        return layout {
            HStack(spacing: NoopMetrics.space3) {
                waterTotal
                if stacked { Spacer(minLength: 0) }
            }
            if !stacked { Spacer(minLength: NoopMetrics.space2) }
            let buttons = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: NoopMetrics.space2))
                : AnyLayout(HStackLayout(spacing: NoopMetrics.space2))
            buttons {
                addWater("+ Cup", ml: HydrationStore.localCupML)
                addWater("+ Bottle", ml: HydrationGoal.bottleML)
            }
        }
        .frame(minHeight: 52)
        .forgeCard(radius: ForgeRadius.card, padding: NoopMetrics.space3)
    }

    /// The drop and the day's total so far.
    private var waterTotal: some View {
        HStack(spacing: NoopMetrics.space3) {
            Image(systemName: "drop.fill")
                .font(.system(.body, weight: .semibold))
                .foregroundStyle(StrandPalette.metricCyan)
                .frame(width: 40, height: 40)
                .background(Circle().fill(StrandPalette.metricCyan.opacity(ForgeOpacity.wash)))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                Text("Water today").font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                ForgeFont.figureText(waterML.map { Measurement(value: HydrationGoal.litres(fromML: $0), unit: UnitVolume.liters)
                    .formatted(.measurement(width: .abbreviated, usage: .asProvided,
                                            numberFormatStyle: .number.precision(.fractionLength(1)))
                        .locale(AppLanguage.activeLocale)) } ?? "–", size: 17).foregroundStyle(ForgeColor.text)
                    .contentTransition(.numericText())
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func addWater(_ title: LocalizedStringKey, ml: Int) -> some View {
        Button {
            Task {
                // Read back the combined total, the figure shown before the tap (imported water included).
                await repo.logHydration(amountMl: ml)
                let total = await repo.hydrationTotal(day: Repository.logicalDayKey(Date()))
                withAnimation(.smooth) { waterML = total }
            }
        } label: {
            Text(title).font(.system(.subheadline, weight: .semibold))
                .foregroundStyle(StrandPalette.metricCyan)
                .padding(.horizontal, NoopMetrics.space3).frame(minHeight: 44)
                .background(Capsule().fill(StrandPalette.metricCyan.opacity(ForgeOpacity.wash)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func coachButton(_ choice: ForgeLogChoice, _ title: LocalizedStringKey, _ image: String) -> some View {
        Button { onPick(choice) } label: { coachIcon(title, image) }
            .buttonStyle(LiquidPressStyle())
    }

    /// A way to log through the coach: the same tile as the forms below, in the coach's own colour.
    private func coachIcon(_ title: LocalizedStringKey, _ image: String) -> some View {
        tile(Text(title), image, tint: ForgeSection.coach.accent)
    }

    /// Scales the picked photo down (long side 1024 pt) before it is encoded, so a full-resolution image
    /// is never sent.
    private func handlePhoto(_ item: PhotosPickerItem?) async {
        guard let item, let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return }
        let longSide = max(image.size.width, image.size.height)
        let scale = min(1, 1024 / max(longSide, 1))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let scaled = UIGraphicsImageRenderer(size: size).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
        guard let png = scaled.pngData() else { return }
        photoItem = nil
        onPick(.coachPhoto(png.base64EncodedString()))
    }
}

/// Lays chips out left to right and wraps them onto further rows.
struct FlowRows: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, maxX: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
            if x > 0, x + size.width > width { x = 0; y += rowHeight + spacing; rowHeight = 0 }
            x += size.width + spacing
            maxX = max(maxX, x - spacing)
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: proposal.width ?? maxX, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            if x > bounds.minX, x + size.width > bounds.maxX { x = bounds.minX; y += rowHeight + spacing; rowHeight = 0 }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
#endif
