#if os(iOS)
import SwiftUI
import StrandDesign

/// How it works (owner 2026-11-28, onboarding round 7): short guides to every part of NOOP, read from the one help
/// source (`HelpCatalog`), with a search field and a "Show me" button that leads to the place itself. The first row
/// of Settings, so someone looking for help finds it at the top of the page they open first.
///
/// Analysis migration required: no. Presentation only.
struct ForgeHelpView: View {
    @EnvironmentObject private var router: NavRouter
    @State private var query = ""
    @State private var tipsOn = HelpTips.isEnabled()

    private var found: [HelpTopic] { HelpCatalog.search(query) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NoopMetrics.sectionSpacing) {
                VStack(alignment: .leading, spacing: NoopMetrics.space3) {
                    Text("Short answers to where things are and how they work. Show me takes you there.")
                        .font(ForgeFont.body)
                        .foregroundStyle(ForgeColor.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, NoopMetrics.space1)
                    searchField
                }
                // The tour and the tips switch as two rows of one group, so both read as settings of the guide.
                ForgeGroup {
                    Button { HelpTour.start(); router.open(help: .today) } label: {
                        HStack(spacing: NoopMetrics.space3) {
                            Image(systemName: "hand.tap.fill")
                                .font(.system(.body, weight: .semibold))
                                .foregroundStyle(ForgeColor.accent)
                                .frame(width: 28, height: 28)
                                .accessibilityHidden(true)
                            Text("Start the tour")
                                .font(.system(.body))
                                .foregroundStyle(ForgeColor.accent)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, NoopMetrics.space4)
                        .frame(minHeight: NoopMetrics.controlHeight)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    ForgeRowDivider(inset: Self.rowInset)
                    Toggle(isOn: $tipsOn) {
                        HStack(spacing: NoopMetrics.space3) {
                            Image(systemName: "lightbulb.fill")
                                .font(.system(.body, weight: .semibold))
                                .foregroundStyle(ForgeColor.secondary)
                                .frame(width: 28, height: 28)
                                .accessibilityHidden(true)
                            Text("Tips").font(.system(.body)).foregroundStyle(ForgeColor.text)
                        }
                    }
                    .toggleStyle(.switch)
                    .tint(StrandPalette.chargeColor)
                    .padding(.horizontal, NoopMetrics.space4)
                    .frame(minHeight: NoopMetrics.controlHeight)
                    .onChange(of: tipsOn) { _, on in HelpTips.setEnabled(on) }
                }
                if found.isEmpty {
                    Text("Nothing found. Try another word or ask the coach.")
                        .font(ForgeFont.body)
                        .foregroundStyle(ForgeColor.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, NoopMetrics.space1)
                }
                ForEach(HelpTopic.Section.allCases, id: \.self) { section in
                    let rows = found.filter { $0.section == section }
                    if !rows.isEmpty {
                        VStack(alignment: .leading, spacing: NoopMetrics.space2) {
                            // The Settings pages' card title (`SettingsListTitle`): sentence case, not capitals.
                            Text(section.title)
                                .font(.system(.subheadline, weight: .semibold))
                                .foregroundStyle(ForgeColor.secondary)
                                .padding(.leading, 6)
                                .accessibilityAddTraits(.isHeader)
                            ForgeGroup {
                                ForEach(Array(rows.enumerated()), id: \.element) { index, topic in
                                    if index > 0 { ForgeRowDivider(inset: Self.rowInset) }
                                    ForgeHelpRow(topic: topic, tint: Self.tint(section)) {
                                        if let target = topic.target { router.open(help: target) }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, NoopMetrics.screenHPadding)
            .padding(.top, NoopMetrics.space2)
            .padding(.bottom, NoopMetrics.space8)
        }
        .background(ForgeColor.canvas.ignoresSafeArea())
        .navigationTitle(Text("Quick guide"))
        .navigationBarTitleDisplayMode(.large)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").accessibilityHidden(true)
            TextField(String(localized: "Search the guide"), text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(ForgeColor.text)
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill").tapArea(12) }
                    .accessibilityLabel(Text("Clear"))
            }
        }
        .font(.system(.body))
        .foregroundStyle(ForgeColor.secondary)
        .padding(.horizontal, 12)
        .frame(minHeight: 44)
        .background(RoundedRectangle(cornerRadius: ForgeRadius.inner, style: .continuous).fill(ForgeColor.fill))
    }

    /// Where the hairline between two rows starts: at their names (16 of padding, the 28-point mark, 12 of gap).
    static let rowInset: CGFloat = NoopMetrics.space4 + 28 + NoopMetrics.space3

    /// One colour per section, the Settings tile colours.
    static func tint(_ section: HelpTopic.Section) -> Color {
        switch section {
        case .today: return ForgeColor.accent
        case .strap: return .green
        case .values: return ForgeColor.charge
        case .training: return ForgeColor.effort
        case .goalsCoach: return .indigo
        case .data: return .gray
        }
    }
}

/// One topic: its symbol, title and text, and "Show me" when it has a place to lead to.
struct ForgeHelpRow: View {
    let topic: HelpTopic
    let tint: Color
    let showMe: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: NoopMetrics.space3) {
            // The list rows' one mark (owner 2026-11-28): the symbol alone in its section's colour, not a white
            // glyph on a coloured square.
            Image(systemName: topic.symbol)
                .font(.system(.body, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 28, height: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: NoopMetrics.space1) {
                Text(topic.title)
                    .font(.system(.callout, weight: .semibold))
                    .foregroundStyle(ForgeColor.text)
                    .fixedSize(horizontal: false, vertical: true)
                Text(topic.body)
                    .font(.system(.footnote))
                    .foregroundStyle(ForgeColor.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if topic.target != nil {
                    Button(action: showMe) {
                        Label("Show me", systemImage: "arrow.right.circle.fill")
                            .font(.system(.footnote, weight: .semibold))
                            .foregroundStyle(ForgeColor.accent)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(Text(topic.title))
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, NoopMetrics.space4)
        .padding(.top, NoopMetrics.space3)
        .padding(.bottom, topic.target != nil ? 0 : NoopMetrics.space3)
    }
}
#endif
