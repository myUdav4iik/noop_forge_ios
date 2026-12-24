#if os(iOS)
import SwiftUI
import StrandDesign
import StrandCore
import StrandDesign

/// The plan page under Nutrition (decision 2026-11-09): what the plan is, where it is heading, this week's look,
/// and every choice open to change. It replaces the old energy plan page in the redesign; the burn's derivation
/// stays one tap deeper.
struct DietPlanView: View {
    let model: ForgeFoodModel
    var onAsk: (String) -> Void = { _ in }
    @AppStorage(CoachFeaturePrefs.enabledKey) private var coachFeatureEnabled = false
    @AppStorage(DietPlanChange.storageKey) private var proposalRaw = ""
    @EnvironmentObject private var repo: Repository
    @State private var editing = false
    @State private var confirmEnd = false
    /// Set when keeping the plan's goal failed; the plan then still runs.
    @State private var keepFailed = false
    @State private var showProteinFoods = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NoopMetrics.space4) {
                if let plan = model.plan, let r = model.planResult {
                    header(plan, r)
                    if !plan.hideNumbers, let progress = model.progress {
                        DietProgressCard(progress: progress,
                                         forecastLine: model.forecast().flatMap { DietForecastText.goal($0, hasGoal: r.goalWeightKg != nil) },
                                         male: model.person?.male)
                    }
                    DietWeekCard(model: model)
                    if let change = DietPlanChange.decode(proposalRaw), !change.isEmpty {
                        DietChangeCard(model: model, change: change, onDone: { proposalRaw = "" })
                    }
                    DietAdviceCard(model: model, proteinFoods: { showProteinFoods = true })
                    if coachFeatureEnabled {
                        Button { onAsk(coachPrompt(plan, r)) } label: {
                            Label("Talk it through with your coach", systemImage: "bubble.left.and.text.bubble.right.fill")
                        }
                        .buttonStyle(ForgeSecondaryButtonStyle(tint: ForgeSection.nutrition.accent))
                    }
                    if !plan.hideNumbers, r.goal != .maintain, r.goal != .recomp, let forecast = model.forecast() {
                        FoodSectionHeader(title: String(localized: "Where it is heading"))
                        VStack(alignment: .leading, spacing: NoopMetrics.space2) {
                            DietForecastChart(forecast: forecast, goalKg: r.goalWeightKg)
                            if let line = DietForecastText.goal(forecast, hasGoal: r.goalWeightKg != nil) {
                                Text(line).font(ForgeFont.body).monospacedDigit().fixedSize(horizontal: false, vertical: true)
                            }
                            Text("A band, not a promise. Forge redraws it every week with your real weight.")
                                .font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .forgeCard()
                    }
                    if !plan.hideNumbers, plan.steering != .manual { DietBurnCard(model: model) }
                    FoodSectionHeader(title: String(localized: "Every day"))
                    // The numbers in force today: a break week or the step down to holding changes them for a while.
                    numbers(plan, model.result(for: Repository.logicalDayKey(.now)) ?? r)
                    FoodSectionHeader(title: String(localized: "Foods that suit it"))
                    fits(plan)
                    ForEach(r.notes, id: \.self) { n in
                        Label(DietText.note(n), systemImage: "info.circle").font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading).forgeCard()
                    }
                    actions(plan)
                } else if model.plan != nil, !model.loaded {
                    // The plan is there, its figures are still being read: never the invitation to make one.
                    ForgePageLoading(cards: 3)
                } else {
                    empty
                }
            }
            .padding(.horizontal, NoopMetrics.space4)
            .padding(.bottom, NoopMetrics.space8)
        }
        .background(ForgeBackground(tab: .nutrition))
        #if DEBUG
        // `--demo-coach-proposal` puts a sample coach change on the page, for screenshots.
        .onAppear {
            if CommandLine.arguments.contains("--demo-coach-proposal"), proposalRaw.isEmpty {
                proposalRaw = DietPlanChange(dayShift: 0.15, breakWeekNow: true,
                                             rationale: "Your lifts went up 12 % while your waist moved only a little. A week at maintenance and a bit more on training days should help.",
                                             createdAt: Int(Date.now.timeIntervalSince1970)).encoded() ?? ""
            }
        }
        #endif
        .navigationTitle("Plan")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showProteinFoods) {
            if let plan = model.plan, let r = model.planResult {
                DietProteinSheet(goalG: r.proteinG, meanG: model.proteinMean7, addon: plan.addon)
            }
        }
        .sheet(isPresented: $editing) { DietPlannerView(model: model, start: model.plan).environmentObject(repo) }
        .confirmationDialog("End the plan?", isPresented: $confirmEnd, titleVisibility: .visible) {
            // The plan's goal can stay as the wearer's own; otherwise the goals from before the plan act again.
            Button("End and keep the plan's goal") {
                Task { if await !model.endPlan(keepingGoal: true, repo: repo) { keepFailed = true } }
            }
            Button("End and use my earlier goals", role: .destructive) {
                Task { _ = await model.endPlan(keepingGoal: false, repo: repo) }
            }
        } message: {
            Text("Keep the plan's calories and macros as your own goal, or go back to the goals you had before the plan. Your logged food stays.")
        }
        .alert("The plan's goal could not be kept", isPresented: $keepFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your plan is still running. Try again in a moment.")
        }
    }

    private func header(_ plan: DietPlan, _ r: DietTargets.Result) -> some View {
        // The picture stands without a veil and the words sit under it, so the daylight picture keeps them
        // readable as well as the night one does.
        // The page's illustrated moment is this photograph, so it takes the illustrated card's radius and no ASCII
        // scene joins it (the harvest scene stands only where no photograph does).
        VStack(alignment: .leading, spacing: NoopMetrics.space3) {
            Image(DietArt.goal(r.goal, male: model.person?.male)).resizable().scaledToFill()
                .frame(maxWidth: .infinity).frame(height: 190).clipped()
                .clipShape(.rect(cornerRadius: ForgeRadius.hero, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: NoopMetrics.space1) {
                Text(DietText.goal(r.goal)).font(ForgeFont.headerTitle).foregroundStyle(ForgeColor.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle(plan, r)).font(ForgeFont.body).foregroundStyle(ForgeColor.secondary).monospacedDigit()
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, NoopMetrics.space1)
        }
        .padding(.top, NoopMetrics.space2)
    }

    /// The plan in plain words for the coach, so it answers about this plan and can propose a change to it.
    /// The shared question for the coach (`DietCoachPrompt`), which Android's plan page sends too.
    private func coachPrompt(_ plan: DietPlan, _ r: DietTargets.Result) -> String {
        DietCoachPrompt.text(opening: String(localized: "Look at my diet plan and tell me how it is going and what you would change."),
                             plan: plan, result: r, phase: model.phase(for: Repository.logicalDayKey(.now)),
                             week: model.planWeek, adviceKinds: model.advice.map(\.kind.rawValue))
    }

    private func subtitle(_ plan: DietPlan, _ r: DietTargets.Result) -> String {
        var parts = [DietText.form(plan.form)]
        if let a = plan.addon { parts.append(DietText.addon(a)) }
        if r.goal != .maintain && r.goal != .recomp && !plan.hideNumbers { parts.append(String(localized: "\(DietText.percent(r.pacePercent)) a week")) }
        parts.append(plan.mode == .simple ? String(localized: "Simple") : String(localized: "Advanced"))
        return parts.joined(separator: " · ")
    }

    private func numbers(_ plan: DietPlan, _ r: DietTargets.Result) -> some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space3) {
            if case let phase = model.phase(for: Repository.logicalDayKey(.now)), phase != .main {
                Label(FoodText.phase(phase), systemImage: "pause.circle.fill").font(ForgeFont.body.weight(.semibold))
                    .foregroundStyle(ForgeSection.nutrition.accent)
            }
            if !plan.hideNumbers {
                // Today's figure as an instrument prints it, its unit small beside it; the effort beside, in words too.
                HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space1) {
                    ForgeFont.figureText(FoodText.kcal(r.averageKcal), size: 34).foregroundStyle(ForgeColor.text)
                        .lineLimit(1)
                        .contentTransition(.numericText())
                    Text("kcal a day").font(ForgeFont.body).foregroundStyle(ForgeColor.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: NoopMetrics.space2)
                    VStack(alignment: .trailing, spacing: NoopMetrics.spaceHalf) {
                        DietEffortDots(effort: Int(r.effortScore.rounded()))
                        Text(DietText.effort(r.effort)).font(ForgeFont.caption).foregroundStyle(DietText.effortTint(r.effortScore))
                    }
                }
                if let fast = r.fastingDayKcal {
                    Text("Eating days \(FoodText.kcal(r.eatingDayKcal)) kcal, fasting days \(FoodText.kcal(fast)) kcal")
                        .font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary).monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let split = DietTargets.trainingAndRestKcal(plan: plan, result: r, training: model.training, day: Repository.logicalDayKey(.now)) {
                    Text("Training days \(FoodText.kcal(split.training)) kcal · rest days \(FoodText.kcal(split.rest)) kcal")
                        .font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary).monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                    Text((plan.trainingWeekdays ?? []).map(DietText.weekday).joined(separator: ", "))
                        .font(ForgeFont.caption.weight(.semibold)).foregroundStyle(ForgeColor.effortInk)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if r.adjustmentKcal != 0 {
                    Text(r.adjustmentKcal < 0 ? String(localized: "Forge has lowered it by \(FoodText.kcal(-r.adjustmentKcal)) kcal so far, from your trend.")
                                              : String(localized: "Forge has raised it by \(FoodText.kcal(r.adjustmentKcal)) kcal so far, from your trend."))
                        .font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary).monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack(spacing: 0) {
                macro(String(localized: "Protein"), r.proteinG, ForgeColor.protein)
                macro(String(localized: "Carbs"), r.carbsG, ForgeColor.carbs)
                macro(String(localized: "Fat"), r.fatG, ForgeColor.fat)
            }
            NavigationLink { ForgeEnergyView() } label: {
                HStack(spacing: NoopMetrics.space2) {
                    Text("How your burn is worked out")
                    Spacer(minLength: NoopMetrics.space2)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
                }
                .font(ForgeFont.body).foregroundStyle(ForgeSection.nutrition.accent)
                .frame(minHeight: 44)
                .contentShape(.rect)
            }
        }
        .forgeCard()
    }

    /// As the plate's legend: the colour paired with its short label in the monospaced face, the grams as a reading.
    private func macro(_ name: String, _ grams: Double, _ tint: Color) -> some View {
        VStack(spacing: NoopMetrics.spaceHalf) {
            HStack(spacing: NoopMetrics.space1) {
                Circle().fill(tint).frame(width: 8, height: 8).accessibilityHidden(true)
                Text(name).font(ForgeFont.dialLabel).foregroundStyle(ForgeColor.secondary).lineLimit(1)
            }
            Text("\(FoodText.grams(grams)) g").font(ForgeFont.figure(18)).foregroundStyle(ForgeColor.text)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func fits(_ plan: DietPlan) -> some View {
        let good = plan.form.suits.filter { plan.form.fit($0, addon: plan.addon) > 0 }
        let rare = Array(Set(plan.form.keepsRare + (plan.addon?.leavesOut ?? []))).sorted { $0.rawValue < $1.rawValue }
        return VStack(alignment: .leading, spacing: NoopMetrics.space3) {
            Text("Often").font(ForgeFont.body.weight(.semibold))
            motifRow(good)
            Text(plan.addon == nil ? String(localized: "Now and then") : String(localized: "Now and then, or not at all"))
                .font(ForgeFont.body.weight(.semibold))
            motifRow(rare)
            Text("Foods that suit your plan carry a small leaf when you add them. Nothing is forbidden.")
                .font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .forgeCard()
    }

    private func motifRow(_ motifs: [FoodGroupMotif]) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: NoopMetrics.space2) {
                ForEach(motifs, id: \.self) { m in
                    VStack(spacing: NoopMetrics.space1) {
                        Image(FoodMealPicture.assetName(m)).resizable().scaledToFill()
                            .frame(width: 72, height: 54).clipShape(.rect(cornerRadius: ForgeRadius.inner, style: .continuous))
                        Text(FoodText.motif(m)).font(.caption2).foregroundStyle(ForgeColor.secondary).lineLimit(1)
                    }
                    .frame(width: 76)
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    private func actions(_ plan: DietPlan) -> some View {
        VStack(spacing: NoopMetrics.space3) {
            if plan.steering != .manual {
                DietCheckRow(title: String(localized: "More on active days"), isOn: Binding(get: { plan.activeDays == true }, set: { on in
                    model.setActiveDays(on)
                }))
                Text("When your strap measures more than your usual burn, half of the extra is added to the day, as carbohydrate.")
                    .font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, NoopMetrics.space1)
            }
            DietCheckRow(title: String(localized: "Hide weight and numbers"), isOn: Binding(get: { plan.hideNumbers }, set: { on in
                var next = plan; next.hideNumbers = on; model.savePlan(next)
            }))
            // The page's main action in the tab's own colour, as the add sheet's button.
            Button { editing = true } label: { Text("Change plan") }
                .buttonStyle(ForgePrimaryButtonStyle(tint: ForgeColor.nutritionAccent, onTint: ForgeColor.onNutritionAccent))
            Button("End plan", role: .destructive) { confirmEnd = true }
                .font(ForgeFont.body.weight(.semibold))
                .foregroundStyle(ForgeColor.destructive)
                .frame(minHeight: 44)
        }
        .padding(.top, NoopMetrics.space2)
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space4) {
            DietExplainCard(image: DietArt.explain("path"), title: DietText.explainStartTitle, text: DietText.explainStart)
            Button { editing = true } label: { Text("Plan your diet") }
                .buttonStyle(ForgePrimaryButtonStyle(tint: ForgeColor.nutritionAccent, onTint: ForgeColor.onNutritionAccent))
        }
        .padding(.top, NoopMetrics.space2)
    }
}

/// Once, after the strap's energy model changed under the plan (`DietBurnModelChange`): what it did to the goal.
/// Reading it clears it.
struct DietBurnModelNote: View {
    let model: ForgeFoodModel

    var body: some View {
        if let note = model.plan?.burnModelNoteKcal, !(model.plan?.hideNumbers ?? false) {
            VStack(alignment: .leading, spacing: NoopMetrics.space2) {
                Label("Your burn", systemImage: "flame").font(ForgeFont.body.weight(.semibold))
                    .foregroundStyle(ForgeColor.secondary)
                Text(note > 0
                     ? String(localized: "Your burn is estimated more closely now: sitting, standing and digesting count too. Your goal rises by about \(FoodText.kcal(note)) kcal.")
                     : String(localized: "Your burn is estimated more closely now. Your goal falls by about \(FoodText.kcal(-note)) kcal."))
                    .font(ForgeFont.body).monospacedDigit()
                    .fixedSize(horizontal: false, vertical: true)
                // An acknowledgement in the page's ink on the inset tone: the inherited Nutrition tint drew it red,
                // which read as a warning (design critique 2026-11-28).
                Button("Got it") { model.dismissBurnModelNote() }
                    .buttonStyle(ForgeSecondaryButtonStyle(tint: ForgeSection.nutrition.accent))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .forgeCard()
        }
    }
}

/// This week's look at the plan: what Forge changed (with undo) or proposes, or why it holds still.
struct DietWeekCard: View {
    let model: ForgeFoodModel

    var body: some View {
        if let week = model.planWeek {
            VStack(alignment: .leading, spacing: NoopMetrics.space2) {
                Label("This week", systemImage: "calendar").font(ForgeFont.body.weight(.semibold)).foregroundStyle(ForgeColor.secondary)
                if let hold = week.hold {
                    Text(DietText.hold(hold)).font(.body).fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(message(week)).font(.body).monospacedDigit().fixedSize(horizontal: false, vertical: true)
                    if model.planWeekApplied {
                        Button("Undo") { model.declinePlanChange() }
                            .buttonStyle(ForgeSecondaryButtonStyle(tint: ForgeSection.nutrition.accent))
                    } else {
                        // Accepting in the tab's own colour as its other main buttons, keeping the goal as the inset
                        // action; stacked at large text sizes.
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: NoopMetrics.space2) { changeActions }
                            VStack(spacing: NoopMetrics.space2) { changeActions }
                        }
                    }
                }
                if let trend = week.trendKgPerWeek, !(model.plan?.hideNumbers ?? false) {
                    Text("Trend \(DietText.weight(trend)) a week, planned \(DietText.weight(week.plannedKgPerWeek)).")
                        .font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary).monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .forgeCard()
        }
    }

    @ViewBuilder private var changeActions: some View {
        Button { model.acceptPlanChange() } label: { Text("Change it").lineLimit(1) }
            .buttonStyle(ForgePrimaryButtonStyle(tint: ForgeColor.nutritionAccent, onTint: ForgeColor.onNutritionAccent))
        Button { model.declinePlanChange() } label: { Text("Keep my goal").lineLimit(1) }
            .buttonStyle(ForgeSecondaryButtonStyle(tint: ForgeSection.nutrition.accent))
    }

    private func message(_ week: DietAdjust.Outcome) -> String {
        let amount = FoodText.kcal(abs(week.changeKcal))
        let slower = week.changeKcal < 0
        if model.planWeekApplied {
            return slower ? String(localized: "Your weight moved slower than planned, so your goal is \(amount) kcal lower from today.")
                          : String(localized: "Your weight moved faster than planned, so your goal is \(amount) kcal higher from today.")
        }
        return slower ? String(localized: "Your weight moved slower than planned. Lower your goal by \(amount) kcal?")
                      : String(localized: "Your weight moved faster than planned. Raise your goal by \(amount) kcal?")
    }
}

/// The plan in one line at the top of Nutrition; a tap opens the plan page. Without a plan it invites to make one.
struct DietPlanLine: View {
    let model: ForgeFoodModel
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            HStack(spacing: NoopMetrics.space3) {
                Image(model.planResult.map { DietArt.goal($0.goal, male: model.person?.male) } ?? DietArt.explain("path")).resizable().scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(.rect(cornerRadius: ForgeRadius.inner, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
                    Text(title).font(ForgeFont.body.weight(.semibold)).foregroundStyle(ForgeColor.text).monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                    Text(detail).font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary).lineLimit(1)
                }
                Spacer(minLength: NoopMetrics.space2)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(ForgeColor.tertiary)
            }
            // A flat card row as the page's other rows (`FoodBadgesStrip`), not a tinted capsule.
            .forgeCard(padding: NoopMetrics.space3)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private var title: String {
        guard let plan = model.plan else { return String(localized: "Plan your diet") }
        // The figures are read after the page is up; until then the plan's own goal names it.
        guard let r = model.planResult else {
            return model.loaded ? String(localized: "Plan your diet") : DietText.goal(plan.goal)
        }
        if r.goal == .maintain || r.goal == .recomp || plan.hideNumbers { return DietText.goal(r.goal) }
        return String(localized: "\(DietText.goal(r.goal)) · \(DietText.percent(r.pacePercent)) a week")
    }

    private var detail: String {
        guard let plan = model.plan else { return String(localized: "Goal, pace, way of eating and a forecast") }
        var parts = [DietText.form(plan.form)]
        if let week = model.planWeek {
            parts.append(week.hold == .onPlan ? String(localized: "on plan") : week.hold == nil ? String(localized: "new goal this week") : String(localized: "watching"))
        }
        return parts.joined(separator: " · ")
    }
}
#endif
