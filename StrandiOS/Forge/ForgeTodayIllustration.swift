#if os(iOS)
import SwiftUI
import StrandDesign

/// The picture above Today's dials in the ASCII look (plan 9): the raster Horizon it shipped with, two drawn
/// in code (ASCII clouds and a blue-white halftone sky) and Minimal, the dials alone. A choice of artwork only:
/// the day-cycle sky, Sky behind cards and a photo backdrop keep their own settings and win as before.
///
/// Clouds and Halftone are original, drawn from fixed shapes rather than traced from any picture, so they come
/// out the same on every launch and in both appearances without an image per variant.
enum ForgeTodayIllustration: String, CaseIterable, Identifiable {
    case horizon, clouds, halftone, minimal

    static let storageKey = "forge.todayIllustration"
    static let defaultValue = ForgeTodayIllustration.horizon

    var id: String { rawValue }

    static func resolve(_ raw: String?) -> ForgeTodayIllustration {
        raw.flatMap(ForgeTodayIllustration.init(rawValue:)) ?? defaultValue
    }

    var title: LocalizedStringKey {
        switch self {
        case .horizon: return "Horizon"
        case .clouds: return "Clouds"
        case .halftone: return "Halftone"
        case .minimal: return "Minimal"
        }
    }
}

/// The chosen picture, sized for the top of Today's score card. Decoration only: it takes no touches and
/// VoiceOver passes over it. It thins out toward the card's sides and, for the drawn ones, into the card
/// above the readings, so the dials never sit on artwork.
struct ForgeTodayArt: View {
    let kind: ForgeTodayIllustration
    /// The picture's height; Settings shows a smaller copy of the same drawing.
    var height: CGFloat = NoopMetrics.tileHeight + NoopMetrics.space6
    /// Today brings the picture in once, rising into place; the Settings preview stands still.
    var reveals = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var motion = NoopMotionState.shared
    @State private var revealed = false

    var body: some View {
        let visible = !reveals || revealed || motion.poseStill(reduceMotion)
        Group {
            switch kind {
            case .horizon:
                Image(decorative: "AsciiHorizon").resizable().scaledToFit()
                    .frame(maxHeight: height)
            case .clouds:
                ForgeAsciiClouds(dark: colorScheme == .dark).equatable()
                    .frame(height: height)
                    // Drawn once into a texture: the page scrolls a still image, never re-runs the drawing.
                    .drawingGroup()
                    .mask { Self.fadeIntoCard }
            case .halftone:
                ForgeHalftoneSky(dark: colorScheme == .dark).equatable()
                    .frame(height: height)
                    .drawingGroup()
                    .mask { Self.fadeIntoCard }
            case .minimal:
                EmptyView()
            }
        }
        .frame(maxWidth: .infinity)
        // The art thins out toward the card's sides instead of stopping at its edge.
        .mask {
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.05),
                                   .init(color: .black, location: 0.95), .init(color: .clear, location: 1)],
                           startPoint: .leading, endPoint: .trailing)
        }
        .opacity(visible ? 1 : 0)
        .offset(y: visible ? 0 : NoopMetrics.space3)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
        // empty-card: "Minimal" draws no picture, so there is nothing to bring in.
        .onAppear {
            guard reveals else { return }
            withAnimation(visible ? nil : .easeOut(duration: 0.72)) { revealed = true }
        }
    }

    /// Full strength at the top, gone by the bottom edge, where the dials begin.
    private static var fadeIntoCard: some View {
        LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.72),
                               .init(color: .clear, location: 1)],
                       startPoint: .top, endPoint: .bottom)
    }
}

/// The cloud banks both drawn pictures share, in a space one picture-height tall: x runs 0…1 across the width,
/// y 0…1 down the height, and a puff's radius is in heights so clouds keep their shape on any width.
private enum ForgeCloudBanks {
    struct Puff { let x: Double; let y: Double; let r: Double }

    static let puffs: [Puff] = [
        // A low bank on the left.
        Puff(x: 0.09, y: 0.66, r: 0.22), Puff(x: 0.18, y: 0.48, r: 0.30), Puff(x: 0.28, y: 0.56, r: 0.26),
        Puff(x: 0.36, y: 0.70, r: 0.17),
        // A small one drifting high in the middle.
        Puff(x: 0.47, y: 0.30, r: 0.14), Puff(x: 0.53, y: 0.24, r: 0.17), Puff(x: 0.58, y: 0.32, r: 0.12),
        // The larger bank on the right.
        Puff(x: 0.63, y: 0.66, r: 0.20), Puff(x: 0.71, y: 0.46, r: 0.32), Puff(x: 0.81, y: 0.53, r: 0.27),
        Puff(x: 0.90, y: 0.68, r: 0.20),
    ]

    /// How much cloud covers a point (0 open sky, 1 a cloud's heart), with a soft edge, and how high inside
    /// that cloud the point sits (0 its top, 1 its base), which the drawings shade by.
    static func density(x: Double, y: Double, aspect: Double) -> (amount: Double, depth: Double) {
        var best = 0.0, depth = 0.0
        for p in puffs {
            let dx = (x - p.x) * aspect, dy = y - p.y
            let d = (dx * dx + dy * dy).squareRoot() / p.r
            let v = smooth(1 - d)
            if v > best { best = v; depth = min(max((dy / p.r + 1) / 2, 0), 1) }
        }
        return (best, depth)
    }

    static func smooth(_ t: Double) -> Double {
        let c = min(max(t, 0), 1)
        return c * c * (3 - 2 * c)
    }

    /// A fixed scatter for the sky between clouds: the same cells on every draw.
    static func hash(_ col: Int, _ row: Int) -> Double {
        var h = UInt32(truncatingIfNeeded: col &* 73_856_093 ^ row &* 19_349_663)
        h ^= h >> 13; h = h &* 1_274_126_177; h ^= h >> 16
        return Double(h % 1_000) / 1_000
    }
}

/// Clouds set in type: a monospaced ramp from "." to "#" by how much cloud a cell holds, lit from above (the
/// tops denser and whiter, the bases thinning into blue), with a faint scatter of dots for the sky between.
private struct ForgeAsciiClouds: View, Equatable {
    let dark: Bool

    private static let ramp: [String] = [".", ":", "-", "=", "+", "*", "#"]
    private static let cell = CGSize(width: 7.5, height: 11)

    var body: some View {
        Canvas(rendersAsynchronously: false) { context, size in
            let font = Font.system(size: 11.5, weight: .bold, design: .monospaced)
            let cloud = Self.ramp.map { context.resolve(Text(verbatim: $0).font(font).foregroundStyle(ForgeColor.artCloud)) }
            let edge = Self.ramp.map { context.resolve(Text(verbatim: $0).font(font).foregroundStyle(ForgeColor.artSky)) }
            let skyDot = context.resolve(Text(verbatim: "·").font(font).foregroundStyle(ForgeColor.artSky))
            let cols = Int(size.width / Self.cell.width), rows = Int(size.height / Self.cell.height)
            guard cols > 0, rows > 0 else { return }
            let aspect = size.width / size.height
            for row in 0..<rows {
                for col in 0..<cols {
                    let x = (Double(col) + 0.5) / Double(cols), y = (Double(row) + 0.5) / Double(rows)
                    let at = CGPoint(x: (CGFloat(col) + 0.5) * Self.cell.width, y: (CGFloat(row) + 0.5) * Self.cell.height)
                    let (amount, depth) = ForgeCloudBanks.density(x: x, y: y, aspect: aspect)
                    if amount < 0.05 {
                        // Open sky: one cell in sixteen carries a dot, thinning toward the bottom.
                        if ForgeCloudBanks.hash(col, row) < 0.065 * (1 - y * 0.6) {
                            var c = context; c.opacity = dark ? 0.55 : 0.45; c.draw(skyDot, at: at)
                        }
                        continue
                    }
                    // Lit from above: the top of a cloud reads denser than its base.
                    let lit = amount * (1 - 0.45 * depth)
                    let index = min(Self.ramp.count - 1, Int(lit * Double(Self.ramp.count)))
                    var c = context
                    c.opacity = 0.6 + 0.4 * amount
                    c.draw(lit > 0.32 ? cloud[index] : edge[index], at: at)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// A halftone sky: dots on a staggered grid, large and blue at the top, shrinking toward the readings, with
/// the cloud banks left as white space where the dots give way.
private struct ForgeHalftoneSky: View, Equatable {
    let dark: Bool

    private static let spacing: CGFloat = 7

    var body: some View {
        Canvas(rendersAsynchronously: false) { context, size in
            let s = Self.spacing
            let rows = Int(size.height / (s * 0.866)) + 1, cols = Int(size.width / s) + 1
            guard rows > 0, cols > 0 else { return }
            let aspect = size.width / size.height
            var dots = Path(), light = Path()
            for row in 0..<rows {
                let cy = CGFloat(row) * s * 0.866 + s / 2
                let shift = row.isMultiple(of: 2) ? 0 : s / 2
                for col in 0..<cols {
                    let cx = CGFloat(col) * s + shift
                    let x = Double(cx / size.width), y = Double(cy / size.height)
                    // Denser at the top of the sky, with a slow swell across it so the field is not a ramp.
                    let sky = pow(1 - y, 1.15) * (0.82 + 0.18 * sin(x * 7.4 + y * 2.1))
                    let cloud = ForgeCloudBanks.density(x: x, y: y, aspect: aspect).amount
                    let coverage = sky * (1 - cloud)
                    let r = CGFloat(min(max(coverage, 0), 1)) * s * 0.48
                    if r > 0.35 {
                        dots.addEllipse(in: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
                    } else if cloud > 0.4 {
                        // Inside a cloud a fine white grain keeps its shape against the card.
                        let g = s * 0.11
                        light.addEllipse(in: CGRect(x: cx - g, y: cy - g, width: g * 2, height: g * 2))
                    }
                }
            }
            context.fill(dots, with: .color(ForgeColor.artSky.opacity(dark ? 0.85 : 0.7)))
            context.fill(light, with: .color(ForgeColor.artCloud.opacity(dark ? 0.7 : 0.9)))
        }
        .accessibilityHidden(true)
    }
}
#endif
