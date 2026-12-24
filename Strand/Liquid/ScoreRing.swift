import SwiftUI
import StrandDesign

/// All score views and settings previews use the same style resolver and normalized reading.
struct ScoreRing: View {
    let model: OrganicScoreVisualModel
    let tint: Color
    let score: Double?
    let decimals: Int
    let frame: OrganicScoreFrame
    var diameter: CGFloat = 104
    var hitDiameter: CGFloat? = nil
    var memoKey: String? = nil
    /// Whether the classic Charge ring names its band inside. A page that names it under the ring passes
    /// false, so the word is not shown twice.
    var namesBand = true
    /// A fixed style, for the picture of each choice in Settings. Without one the wearer's setting holds.
    var style: ScoreRingStyle? = nil
    /// The first read has not come back (`LoadPhase.loading`, wave 3): an empty track without the dash, in every style.
    var loading = false

    @AppStorage(ScoreRingStyle.storageKey) private var styleRaw = ScoreRingStyle.defaultStyle.rawValue

    var body: some View {
        switch style ?? ScoreRingStyle.resolve(styleRaw) {
        case .ascii:
            SegmentedScoreDial(fraction: model.normalizedValue ?? 0, label: score.map(format) ?? "–",
                               tint: tint, diameter: diameter, preview: style != nil)
                .contentShape(Circle().inset(by: max(0, (diameter - (hitDiameter ?? diameter)) / 2)))
        case .organic:
            OrganicScoreRing(model: model, tint: tint, score: score, decimals: decimals, frame: frame,
                             diameter: diameter, hitDiameter: hitDiameter, memoKey: memoKey, loading: loading)
        case .classic:
            classic
        case .colored:
            colored
        }
    }

    /// Flat and in fixed colours: the caller's tint is not used, so every page draws one score in one colour.
    /// Charge and Rest are percentages and say so; Effort is a load, on either scale, and carries no sign.
    private var colored: some View {
        let ring = diameter * 0.76
        let color = StrandPalette.coloredRingTint(metric: model.metric, score: score)
        let unit = model.metric == .effort ? nil : "%"
        return Group {
            if let score, let fraction = model.normalizedValue {
                FlatScoreRing(fraction: fraction, value: score, format: format, color: color,
                              diameter: ring, lineWidth: ring * 0.075, unit: unit)
            } else {
                FlatScoreRing(fraction: 0, value: 0, format: { _ in loading ? "" : "–" }, color: color,
                              diameter: ring, lineWidth: ring * 0.075)
            }
        }
        .frame(width: diameter, height: diameter)
        .contentShape(Circle().inset(by: max(0, (diameter - (hitDiameter ?? diameter)) / 2)))
    }

    /// The arc sits where the organic contour does, a little inside the ring's square.
    private var classic: some View {
        let ring = diameter * 0.76
        // The shipped design colours Charge by its band and names the band inside. The new design keeps
        // Charge in its one colour everywhere, as the living ring does, and names the band under the ring.
        let bandCharge = model.metric == .charge && NoopVisualStyle.skin != .forge
        return Group {
            if let score, let fraction = model.normalizedValue {
                GlowRing(fraction: fraction, value: score, format: format,
                         color: bandCharge ? StrandPalette.chargeRingColor(score) : tint,
                         diameter: ring, lineWidth: ring * 0.09,
                         caption: bandCharge && namesBand ? StrandPalette.recoveryState(score) : nil)
            } else {
                GlowRing(fraction: 0, value: 0, format: { _ in loading ? "" : "–" }, color: tint,
                         diameter: ring, lineWidth: ring * 0.09)
            }
        }
        .frame(width: diameter, height: diameter)
        .contentShape(Circle().inset(by: max(0, (diameter - (hitDiameter ?? diameter)) / 2)))
    }

    private func format(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(decimals)).locale(AppLanguage.activeLocale))
    }
}

/// The reading stays exact while a dashed arc sweeps around it. A partial tick can represent a
/// fraction of a division, including Effort on the 21-point scale. No timer or sensor is involved.
/// The segmented dial of the ASCII look (STYLE.md, "Dials"), shared so a page's small score rings match Today's.
struct SegmentedScoreDial: View {
    let fraction: Double
    let label: String
    let tint: Color
    let diameter: CGFloat
    let preview: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var motion = NoopMotionState.shared
    @State private var appeared = false

    var body: some View {
        let still = preview || motion.poseStill(reduceMotion)
        let side = diameter * 0.72
        let pitch = CGFloat.pi * side / 60
        let marks = StrokeStyle(lineWidth: diameter * 0.064, dash: [pitch * 0.65, pitch * 0.35])
        let progress = still || appeared ? min(1, max(0, fraction)) : 0
        ZStack {
            Circle().stroke(StrandPalette.textSecondary.opacity(0.24), style: marks)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(tint, style: marks)
                .rotationEffect(.degrees(-90))
                .animation(still ? nil : .easeOut(duration: 0.68), value: progress)
            Text(verbatim: label)
                .font(StrandFont.dial(diameter * 0.27))
                .foregroundStyle(StrandPalette.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.68)
                .frame(width: diameter * 0.57)
        }
        .frame(width: side, height: side)
        .frame(width: diameter, height: diameter)
        .onAppear { appeared = true }
    }
}
