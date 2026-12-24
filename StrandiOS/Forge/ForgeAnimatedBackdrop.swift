#if os(iOS)
import SwiftUI
import StrandDesign

/// What Today's backdrop shows when the sky is on (plan 9): the day-cycle scene it always had, two skies that
/// slide (ASCII clouds and a blue-white halftone, each layer drawn once and moved), and three ASCII animations
/// whose characters change place and shape (`ForgeAsciiAnimation`). Chosen beside the scene's motifs in Settings;
/// the sky switch, Sky behind cards and a photo backdrop keep their meaning and their precedence.
enum ForgeBackdropStyle: String, CaseIterable {
    case scene, clouds, halftone, cloudscape, ocean, dotWave

    static let storageKey = "forge.backdropStyle"
    static let defaultValue = ForgeBackdropStyle.scene
    /// Animated (default) or static: the drawn skies hold one frame when this is off.
    static let animatedKey = "forge.backdropAnimated"

    static func resolve(_ raw: String?) -> ForgeBackdropStyle {
        raw.flatMap(ForgeBackdropStyle.init(rawValue:)) ?? defaultValue
    }

    /// Drawn in code and laid over the whole page, rather than the day-cycle scene at the top.
    var fillsPage: Bool { self != .scene }

    var title: LocalizedStringKey {
        switch self {
        case .scene: return "Time-of-day sky"
        case .clouds: return "Clouds"
        case .halftone: return "Halftone"
        case .cloudscape: return "Cloudscape"
        case .ocean: return "Ocean"
        case .dotWave: return "Dot wave"
        }
    }
}

/// Today's drawn sky over the whole page, fixed behind the cards: the chosen style, animated or holding one
/// frame. Decoration only. It stands still under Reduce Motion, the app's own quiet-motion setting, the
/// Static choice, and while the page scrolls, so a scroll never pays for a frame.
struct ForgePageSky: View {
    let style: ForgeBackdropStyle
    @AppStorage(ForgeBackdropStyle.animatedKey) private var animatedSetting = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var motion = NoopMotionState.shared
    @ObservedObject private var activity = ForgeBackdropActivity.shared

    var body: some View {
        let moving = animatedSetting && !motion.poseStill(reduceMotion)
        let paused = activity.scrolling
        let dark = colorScheme == .dark
        Group {
            switch style {
            case .scene: EmptyView()
            case .clouds, .halftone:
                GeometryReader { geo in
                    ForgeAnimatedBackdrop(style: style, height: geo.size.height, fades: false, moves: moving && !paused)
                }
            case .cloudscape: ForgeAsciiSceneView<ForgeAsciiCloudScene>(moving: moving, paused: paused, dark: dark).equatable()
            case .ocean: ForgeAsciiSceneView<ForgeAsciiOceanScene>(moving: moving, paused: paused, dark: dark).equatable()
            case .dotWave: ForgeAsciiSceneView<ForgeAsciiDotWaveScene>(moving: moving, paused: paused, dark: dark).equatable()
            }
        }
        // Quieter behind the status bar and the date heading, so the page's own header stays easy to read.
        .mask {
            GeometryReader { geo in
                let h = max(geo.size.height, 1)
                LinearGradient(stops: [.init(color: .black.opacity(0.3), location: 0),
                                       .init(color: .black.opacity(0.3), location: min(0.9, 110 / h)),
                                       .init(color: .black, location: min(0.95, 190 / h)),
                                       .init(color: .black, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// One ASCII scene in a canvas, redrawn on a timeline at the scene's rate (never above 12 a second) while it
/// moves, else its still frame. A paused page keeps the frame it was on. Equatable on its inputs, so the page
/// around it re-evaluating never costs a frame of glyphs.
struct ForgeAsciiSceneView<Scene: ForgeAsciiAnimation>: View, Equatable {
    let moving: Bool
    var paused = false
    let dark: Bool

    var body: some View {
        // On a dark page the dense glyphs are the near-white cloud ink and the quiet ones blue; on a light page a
        // pale ink would vanish, so there the dense glyphs take the stronger blue and the edges the pale one.
        let palette = ForgeAsciiPalette(ink: dark ? ForgeColor.artCloud : ForgeColor.artSky,
                                        accent: dark ? ForgeColor.artSky : ForgeColor.artCloud,
                                        highlight: ForgeColor.trainingAccent, dark: dark)
        let rate = min(12, max(1, Scene.framesPerSecond))
        if moving {
            // Read once, when the page starts to scroll: this view is equatable, so it is not evaluated again
            // until the scroll ends, and the frame under the finger is the last one shown.
            let heldAt = paused ? Date() : nil
            TimelineView(HoldableFrameSchedule(interval: 1 / rate, held: paused)) { timeline in
                frame(at: (heldAt ?? timeline.date).timeIntervalSinceReferenceDate
                    .truncatingRemainder(dividingBy: 86_400), palette: palette)
            }
        } else {
            // Still for good: no timeline at all, since a paused one keeps the render server busy (`LiquidSky`).
            frame(at: Scene.stillTime, palette: palette)
        }
    }

    private func frame(at time: Double, palette: ForgeAsciiPalette) -> some View {
        Canvas(rendersAsynchronously: true) { context, size in
            var c = context
            Scene.draw(in: &c, size: size, time: time, palette: palette)
        }
    }
}

/// Whether Today is scrolling, for its drawn sky alone: the sky holds its frame until the page rests, so a scroll
/// never pays for one.
final class ForgeBackdropActivity: ObservableObject {
    static let shared = ForgeBackdropActivity()
    @Published var scrolling = false
}

/// A sliding sky (Clouds, Halftone): layers drawn once each and slid sideways, so the motion costs a moved image
/// and never a redraw. Every layer wraps seamlessly, the nearer ones drifting faster; it stops while off screen.
/// Decoration only: no touches, nothing for VoiceOver.
struct ForgeAnimatedBackdrop: View {
    let style: ForgeBackdropStyle
    let height: CGFloat
    /// Fade into the canvas toward the bottom, so the readings below never sit on artwork.
    var fades = true
    /// Drifting, or holding its place (Static, reduced motion, a scrolling page; the caller decides).
    var moves = true
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let still = !moves
        let dark = colorScheme == .dark
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                // A breath of sky colour at the top, so the art sits in air rather than on bare canvas.
                LinearGradient(colors: [ForgeColor.artSky.opacity(dark ? 0.16 : 0.10), .clear],
                               startPoint: .top, endPoint: .bottom)
                switch style {
                case .clouds:
                    ForEach(ForgeSkyLayer.cloudLayers, id: \.self) { layer in
                        DriftingLayer(width: geo.size.width, seconds: layer.seconds, still: still) {
                            ForgeCloudLayerArt(layer: layer, dark: dark).equatable()
                        }
                    }
                case .halftone:
                    DriftingLayer(width: geo.size.width, seconds: 240, still: still) {
                        ForgeHalftoneLayerArt(dark: dark).equatable()
                    }
                case .scene, .cloudscape, .ocean, .dotWave:
                    EmptyView()
                }
            }
        }
        .frame(height: height)
        .mask {
            if fades {
                LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.55),
                                       .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            } else {
                Color.black
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// One tile of art, twice side by side, slid left by its own width over `seconds` and started again: the second
/// copy is where the first began, so the loop has no seam. Still, it holds its place and later goes on from there:
/// going back to the start after every scroll made a sky this slow look as if it never moved.
private struct DriftingLayer<Art: View>: View {
    let width: CGFloat
    let seconds: Double
    let still: Bool
    @ViewBuilder let art: () -> Art
    /// How far the slide stands in its loop, 0 to 1; animated by `follow`.
    @State private var shift: CGFloat = 0
    @State private var drift = LoopDrift()
    /// Counts the starts and stops, so the end of an older slide never restarts a newer one.
    @State private var turn = 0

    var body: some View {
        HStack(spacing: 0) {
            art().frame(width: width)
            art().frame(width: width)
        }
        // One texture per layer: sliding it moves pixels and never re-runs the drawing.
        .drawingGroup()
        .offset(x: -width * shift)
        .frame(width: width, alignment: .leading)
        .clipped()
        .onAppear { follow(still: still) }
        .onDisappear { follow(still: true) }
        .onChange(of: still) { _, now in follow(still: now) }
        .onChange(of: width) { _, _ in follow(still: still) }
    }

    /// Puts the layer where its drift stands and, unless still, slides it on: the rest of this loop first, then
    /// whole loops without end, which the two copies make seamless.
    private func follow(still: Bool) {
        turn += 1
        let current = turn, now = Date()
        if still { drift.hold(at: now, loop: seconds) } else { drift.start(at: now, loop: seconds) }
        let place = drift.fraction(at: now, loop: seconds)
        put(place)
        guard !still, width > 0 else { return }
        DispatchQueue.main.async {
            guard turn == current else { return }
            withAnimation(.linear(duration: seconds * (1 - place))) { shift = 1 } completion: {
                guard turn == current else { return }
                put(0)
                DispatchQueue.main.async {
                    guard turn == current else { return }
                    withAnimation(.linear(duration: seconds).repeatForever(autoreverses: false)) { shift = 1 }
                }
            }
        }
    }

    private func put(_ place: Double) {
        var jump = Transaction(); jump.disablesAnimations = true
        withTransaction(jump) { shift = place }
    }
}

/// A depth of the cloud sky: how large its type is, how strong, how fast it drifts, and where its banks sit.
struct ForgeSkyLayer: Hashable {
    let seed: Int
    let fontSize: CGFloat
    let opacity: Double
    let seconds: Double
    /// The band of the picture (0 top, 1 bottom) its banks float in.
    let band: ClosedRange<Double>
    let banks: Int
    /// A bank's size, in the picture's heights.
    let scale: Double

    /// Far, middle and near: smaller, fainter and slower with distance.
    static let cloudLayers: [ForgeSkyLayer] = [
        ForgeSkyLayer(seed: 11, fontSize: 8, opacity: 0.38, seconds: 300, band: 0.04...0.36, banks: 4, scale: 0.12),
        ForgeSkyLayer(seed: 23, fontSize: 10, opacity: 0.62, seconds: 190, band: 0.12...0.55, banks: 3, scale: 0.17),
        ForgeSkyLayer(seed: 37, fontSize: 12.5, opacity: 0.9, seconds: 120, band: 0.25...0.70, banks: 2, scale: 0.24),
    ]

    struct Puff { let x: Double; let y: Double; let r: Double }

    /// The layer's puffs, from its seed: each bank a cluster of overlapping circles, flatter at the base.
    var puffs: [Puff] {
        var out: [Puff] = []
        for b in 0..<banks {
            let cx = (Double(b) + 0.2 + 0.6 * Self.noise(seed, b, 0)) / Double(banks)
            let cy = band.lowerBound + (band.upperBound - band.lowerBound) * Self.noise(seed, b, 1)
            let count = 4 + Int(Self.noise(seed, b, 2) * 3)
            for p in 0..<count {
                let t = (Double(p) / Double(count - 1)) - 0.5
                let r = scale * (0.75 + 0.5 * Self.noise(seed, b, 10 + p)) * (1 - 0.45 * abs(t) * 2)
                out.append(Puff(x: cx + t * scale * 3.2, y: cy - r * 0.35 + scale * 0.25 * abs(t), r: r))
            }
        }
        return out
    }

    /// Cloud cover at a point, with the picture wrapping left to right so the tile repeats without a seam.
    /// Positions are 0…1 of the picture's width and height; a puff's radius is measured against the shorter of
    /// the height and about half the width, so a full-page sky keeps clouds the size of clouds instead of
    /// blowing each puff up to the page's height.
    func density(x: Double, y: Double, size: CGSize, puffs: [Puff]) -> (amount: Double, depth: Double) {
        let w = Double(size.width), h = Double(size.height)
        let unit = min(h, w * 0.55)
        var best = 0.0, depth = 0.0
        for p in puffs {
            var dx = abs(x - p.x).truncatingRemainder(dividingBy: 1)
            dx = min(dx, 1 - dx) * w
            let dy = (y - p.y) * h
            let r = p.r * unit
            let d = (dx * dx + dy * dy).squareRoot() / r
            let c = min(max(1 - d, 0), 1), v = c * c * (3 - 2 * c)
            if v > best { best = v; depth = min(max((dy / r + 1) / 2, 0), 1) }
        }
        return (best, depth)
    }

    static func noise(_ seed: Int, _ a: Int, _ b: Int) -> Double {
        var h = UInt32(truncatingIfNeeded: seed &* 2_654_435_761 ^ a &* 40_503 ^ b &* 97_787)
        h ^= h >> 15; h = h &* 2_246_822_519; h ^= h >> 13; h = h &* 3_266_489_917; h ^= h >> 16
        return Double(h % 10_000) / 10_000
    }
}

/// One cloud layer set in type, lit from above: dense whites at the tops, thinning to blue at the base.
private struct ForgeCloudLayerArt: View, Equatable {
    let layer: ForgeSkyLayer
    let dark: Bool

    private static let ramp: [String] = [".", ":", "-", "=", "+", "*", "#"]

    var body: some View {
        Canvas(rendersAsynchronously: false) { context, size in
            let font = Font.system(size: layer.fontSize, weight: .bold, design: .monospaced)
            let cloud = Self.ramp.map { context.resolve(Text(verbatim: $0).font(font).foregroundStyle(ForgeColor.artCloud)) }
            let edge = Self.ramp.map { context.resolve(Text(verbatim: $0).font(font).foregroundStyle(ForgeColor.artSky)) }
            let cw = layer.fontSize * 0.64, ch = layer.fontSize * 1.0
            let cols = Int(size.width / cw), rows = Int(size.height / ch)
            guard cols > 0, rows > 0 else { return }
            let puffs = layer.puffs
            context.opacity = layer.opacity
            for row in 0..<rows {
                let y = (Double(row) + 0.5) / Double(rows)
                for col in 0..<cols {
                    let x = (Double(col) + 0.5) / Double(cols)
                    let (amount, depth) = layer.density(x: x, y: y, size: size, puffs: puffs)
                    guard amount >= 0.05 else { continue }
                    let lit = amount * (1 - 0.45 * depth)
                    let index = min(Self.ramp.count - 1, Int(lit * Double(Self.ramp.count)))
                    var c = context
                    c.opacity = layer.opacity * (0.55 + 0.45 * amount)
                    c.draw(lit > 0.32 ? cloud[index] : edge[index],
                           at: CGPoint(x: (CGFloat(col) + 0.5) * cw, y: (CGFloat(row) + 0.5) * ch))
                }
            }
        }
    }
}

/// The halftone sky: dots on a staggered grid, largest at the top, with cloud shapes left open. The swell
/// across it repeats a whole number of times over the tile, so the drift never shows a seam.
private struct ForgeHalftoneLayerArt: View, Equatable {
    let dark: Bool

    private static let spacing: CGFloat = 9
    private static let clouds = ForgeSkyLayer(seed: 53, fontSize: 10, opacity: 1, seconds: 0,
                                              band: 0.10...0.50, banks: 3, scale: 0.2)

    var body: some View {
        Canvas(rendersAsynchronously: false) { context, size in
            let s = Self.spacing
            let rows = Int(size.height / (s * 0.866)) + 1
            let cols = max(1, Int((size.width / s).rounded()))
            let step = size.width / CGFloat(cols)
            let puffs = Self.clouds.puffs
            var dots = Path()
            for row in 0..<rows {
                let cy = CGFloat(row) * s * 0.866 + s / 2
                let shift = row.isMultiple(of: 2) ? 0 : step / 2
                for col in 0..<cols {
                    let cx = CGFloat(col) * step + shift
                    let x = Double(cx / size.width), y = Double(cy / size.height)
                    let sky = pow(max(0, 1 - y), 1.3) * (0.8 + 0.2 * sin(x * 2 * .pi * 2 + y * 3))
                    let cloud = Self.clouds.density(x: x, y: y, size: size, puffs: puffs).amount
                    let r = CGFloat(min(max(sky * (1 - cloud), 0), 1)) * s * 0.46
                    guard r > 0.4 else { continue }
                    dots.addEllipse(in: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
                }
            }
            context.fill(dots, with: .color(ForgeColor.artSky.opacity(dark ? 0.7 : 0.55)))
        }
    }
}
#endif
