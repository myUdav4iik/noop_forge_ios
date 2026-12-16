#if os(iOS)
import SwiftUI
import StrandDesign

// MARK: - Shared parts of the ASCII Horizon look (STYLE.md)
//
// Readouts, actions, states and the measured rule that pages share, so no screen styles its own. Colours come from
// `ForgeColor` / `ForgeSection`, spacing from `NoopMetrics`, radii from `ForgeRadius`, motion from `NoopMotion`.
// Analysis migration required: no. Presentation only.

/// A reading as an instrument writes it: the figure in the monospaced face with stable digits, its unit small beside
/// it, an optional label above. Missing data shows "–" and drops the unit, so an empty reading never looks measured.
struct ForgeReadout: View {
    var label: String? = nil
    let value: String?
    var unit: String = ""
    var size: CGFloat = 28
    var tint: Color = ForgeColor.text

    var body: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.spaceHalf) {
            if let label {
                Text(verbatim: label)
                    .font(ForgeFont.dialLabel)
                    .foregroundStyle(ForgeColor.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space1) {
                ForgeFont.figureText(value ?? "–", size: size)
                    .foregroundStyle(value == nil ? ForgeColor.secondary : tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .contentTransition(.numericText())
                if value != nil, !unit.isEmpty {
                    Text(verbatim: unit)
                        .font(.system(.footnote, weight: .medium))
                        .foregroundStyle(ForgeColor.secondary)
                        .lineLimit(1)
                        .fixedSize()
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// A row of evenly spaced ticks on a hairline: the measured interval of the dashboards STYLE.md borrows from. Used under
/// an illustrated head or between groups of an instrument page, never as decoration on a form.
struct ForgeTickRule: View {
    var tint: Color = ForgeColor.secondary
    /// Every `major`th tick is taller.
    var major = 5
    var spacing: CGFloat = 8

    var body: some View {
        Canvas { context, size in
            let count = Int(size.width / spacing)
            var minor = Path(), majors = Path()
            for i in 0...max(0, count) {
                let x = CGFloat(i) * spacing + 0.5
                if i % major == 0 {
                    majors.move(to: CGPoint(x: x, y: 0)); majors.addLine(to: CGPoint(x: x, y: size.height))
                } else {
                    minor.move(to: CGPoint(x: x, y: size.height * 0.5)); minor.addLine(to: CGPoint(x: x, y: size.height))
                }
            }
            context.stroke(minor, with: .color(tint.opacity(0.22)), lineWidth: NoopMetrics.hairlineWidth)
            context.stroke(majors, with: .color(tint.opacity(0.40)), lineWidth: NoopMetrics.hairlineWidth)
        }
        .frame(height: 6)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// An area's illustrated moment: its ASCII scene with the page's own content over its lower edge. Only for the one
/// place per page that earns a picture (STYLE.md: "Reserve large illustrations for moments where they genuinely
/// improve the experience"). Under Reduce Transparency or a photo backdrop the scene stays; it carries no reading.
struct ForgeSceneHead<Content: View>: View {
    let section: ForgeSection
    var height: CGFloat = 104
    var tint: Color? = nil
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let scene = section.scene {
                ForgeAsciiArt(scene: scene, height: height, tint: tint)
            }
            content()
        }
    }
}

// MARK: Actions

/// The page's main action: full width, 48 points tall at least, the area's accent behind a word that names the action.
struct ForgePrimaryButtonStyle: ButtonStyle {
    var tint: Color = ForgeColor.accent
    var onTint: Color = ForgeColor.onAccent
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var motion = NoopMotionState.shared

    func makeBody(configuration: Configuration) -> some View {
        let still = motion.poseStill(reduceMotion)
        return configuration.label
            .font(.system(.body, weight: .semibold))
            .foregroundStyle(isEnabled ? onTint : ForgeColor.secondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, NoopMetrics.space4)
            .padding(.vertical, NoopMetrics.space3)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(RoundedRectangle(cornerRadius: ForgeRadius.card, style: .continuous)
                .fill(isEnabled ? tint : ForgeColor.fill))
            .contentShape(RoundedRectangle(cornerRadius: ForgeRadius.card, style: .continuous))
            .scaleEffect(configuration.isPressed && !still ? 0.977 : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(still ? nil : .spring(response: 0.26, dampingFraction: 0.82), value: configuration.isPressed)
    }
}

/// A secondary action beside or under the main one: the inset tone, text in the area's accent.
struct ForgeSecondaryButtonStyle: ButtonStyle {
    var tint: Color = ForgeColor.accent
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var motion = NoopMotionState.shared

    func makeBody(configuration: Configuration) -> some View {
        let still = motion.poseStill(reduceMotion)
        return configuration.label
            .font(.system(.body, weight: .semibold))
            .foregroundStyle(isEnabled ? tint : ForgeColor.secondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, NoopMetrics.space4)
            .padding(.vertical, NoopMetrics.space3)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(RoundedRectangle(cornerRadius: ForgeRadius.card, style: .continuous)
                .fill(isEnabled ? ForgeColor.raised : ForgeColor.fill))
            .contentShape(RoundedRectangle(cornerRadius: ForgeRadius.card, style: .continuous))
            .scaleEffect(configuration.isPressed && !still ? 0.977 : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(still ? nil : .spring(response: 0.26, dampingFraction: 0.82), value: configuration.isPressed)
    }
}

// MARK: States

/// An empty area: a small piece of its scene, what is missing in one line, why or what to do in a second, and the
/// action that fills it. Reads as waiting, never as broken.
struct ForgeEmptyState: View {
    let section: ForgeSection
    let title: String
    var message: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space3) {
            if let scene = section.scene {
                ForgeAsciiArt(scene: scene, height: 64, columns: 48)
            }
            VStack(alignment: .leading, spacing: NoopMetrics.space1) {
                Text(verbatim: title)
                    .font(ForgeFont.cardTitle)
                    .foregroundStyle(ForgeColor.text)
                    .fixedSize(horizontal: false, vertical: true)
                if let message {
                    Text(verbatim: message)
                        .font(ForgeFont.body)
                        .foregroundStyle(ForgeColor.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .combine)
            if let actionTitle, let action {
                Button(action: action) { Text(verbatim: actionTitle) }
                    .buttonStyle(ForgeSecondaryButtonStyle(tint: section.accent))
            }
        }
        .forgeCard()
    }
}

/// Work under way, said with the glyph ramp instead of a spinner: the density steps through `. : - = +` at a calm
/// pace. Still (a plain ellipsis) under Reduce Motion, Low Power Mode and the app's quiet-motion preference.
struct ForgeWorkingGlyphs: View {
    var tint: Color = ForgeColor.secondary
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var motion = NoopMotionState.shared

    var body: some View {
        Group {
            if motion.poseStill(reduceMotion) {
                Text(verbatim: "···")
            } else {
                TimelineView(.periodic(from: .now, by: 0.16)) { context in
                    let step = Int(context.date.timeIntervalSinceReferenceDate / 0.16)
                    Text(verbatim: (0..<3).map { i in ForgeAsciiRamp.glyphs[(step + i * 2) % 5] }.joined())
                }
            }
        }
        .font(.system(.body, design: .monospaced, weight: .semibold))
        .foregroundStyle(tint)
        // Read as the system's own progress indicator is: "In progress", once, not the glyphs.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("In progress"))
        .accessibilityAddTraits(.updatesFrequently)
    }
}
#endif
