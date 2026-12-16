#if os(iOS)
import SwiftUI
import StrandDesign

// MARK: - ASCII scenes (STYLE.md, "Draw the signature")
//
// Each area of the app carries one small piece of character art, drawn from a density field the way the Today
// horizon is: the silhouette first, light modelled by glyph density along `. : - = + * # 0 8 @`, and isolated specks
// trailing into empty space at the edges of a bright subject. The art is decoration only: hidden from VoiceOver,
// outside hit testing, never a health state, and drawn once into a `Canvas` (no per-glyph views). It arrives once
// with the reveal STYLE.md gives the landscape (720 ms, easing out, dense cells first) and stands still under
// `NoopMotionState.poseStill`. Analysis migration required: no.

/// The scenes, one per area. Today keeps its raster horizon (`AsciiHorizon`).
enum ForgeAsciiScene: Equatable {
    /// Sleep: a crescent moon with a dispersing halo, a sparse field of stars and low violet dunes.
    case nightSky
    /// Health: an instrument trace on a measured grid, fading behind its write head.
    case pulse
    /// Training: contour lines of a summit with a dashed route across them.
    case contour
    /// Recovery: an organic bloom of rings, densest at its core.
    case bloom
    /// Nutrition: a low sun over furrowed fields in perspective.
    case harvest
    /// The coach: a sphere lit from the upper left, specks drifting off its rim.
    case orb
}

/// The glyph ramp, lightest first. STYLE.md's ramp has `0` and `8` in its dense end; in these small scenes a digit read
/// as a figure ("80" beside the moon looked like a reading, screenshot review 2026-12-14), so the dense end uses marks.
enum ForgeAsciiRamp {
    static let glyphs: [String] = [".", ":", "-", "=", "+", "*", "#", "%", "@", "@"]

    static func glyph(for density: Double) -> Int {
        min(glyphs.count - 1, max(0, Int(density * Double(glyphs.count))))
    }
}

/// A cell of a scene: how dense it is (0…1) and which of the scene's inks draws it.
struct ForgeAsciiSample {
    var density: Double
    var tone: Int
    /// Halos, glows and drift break into specks at their thin edges; lines and solid forms stay whole.
    var disperses = false

    static let empty = ForgeAsciiSample(density: 0, tone: 0)
}

extension ForgeAsciiScene {
    /// The inks of a scene, darker on paper and lifted on graphite (STYLE.md: "Deepen the teal and indigo on paper.
    /// Lift the peaks toward icy blue on graphite."). `tint` colours the Recovery bloom with the actual score.
    func inks(tint: Color?) -> [Color] {
        switch self {
        case .nightSky:
            return [ForgeColor.dyn(0x3F3398, 0xEDEAFF),          // moon
                    ForgeColor.dyn(0x7265FF, 0x8B80FF),          // halo
                    ForgeColor.dyn(0x5B4DBF, 0xC2B5FB),          // stars
                    ForgeColor.dyn(0x2A2270, 0x5B4DBF)]          // dunes
        case .pulse:
            return [ForgeColor.dyn(0x13896B, 0x3DDC97),          // trace
                    ForgeColor.dyn(0x0E5C4A, 0xB4F5D6),          // write head
                    ForgeColor.dyn(0x3C3C43, 0xEBEBF5, light: 0.32, dark: 0.26)]  // grid
        case .contour:
            return [ForgeColor.dyn(0xF05A00, 0xFF7A00, light: 0.72, dark: 0.74),  // contours
                    ForgeColor.dyn(0x8C3911, 0xFFB07A),          // summit
                    ForgeColor.dyn(0xB34400, 0xFFC9A0)]          // route, in the area's own hue
        case .bloom:
            let ink = tint ?? ForgeColor.charge
            // Strong steps: the score colours are bright, and a faint lime on paper vanished (review 2026-12-14).
            return [ink, ink.opacity(0.86), ink.opacity(0.66)]
        case .harvest:
            return [ForgeColor.dyn(0xD9661F, 0xFFB35C),          // sun
                    ForgeColor.dyn(0x5E7330, 0xB7C98A),          // field
                    ForgeColor.dyn(0x7A5A2A, 0xE3CFA8)]          // soil
        case .orb:
            return [ForgeColor.dyn(0x2B2F8F, 0xF4F5FF),          // lit face
                    ForgeColor.dyn(0x5B6CFF, 0x8C96FF),          // body
                    ForgeColor.dyn(0x7A84B8, 0x4A5290)]          // shadow and specks
        }
    }

    /// The scene's density at a point. `x` runs 0…`aspect` and `y` 0…1 from the top, so shapes keep their proportions
    /// at any width. `phase` moves only the coach's thinking band; every other scene ignores it.
    func sample(x: Double, y: Double, aspect: Double, cell: (Int, Int), phase: Double) -> ForgeAsciiSample {
        let speck = ForgeAscii.hash(cell.0, cell.1)
        switch self {
        case .nightSky: return Self.nightSky(x: x, y: y, aspect: aspect, speck: speck)
        case .pulse: return Self.pulse(x: x, y: y, aspect: aspect, cell: cell)
        case .contour: return Self.contour(x: x, y: y, aspect: aspect, cell: cell)
        case .bloom: return Self.bloom(x: x, y: y, aspect: aspect)
        case .harvest: return Self.harvest(x: x, y: y, aspect: aspect)
        case .orb: return Self.orb(x: x, y: y, aspect: aspect, phase: phase)
        }
    }

    // MARK: Scenes

    private static func nightSky(x: Double, y: Double, aspect: Double, speck: Double) -> ForgeAsciiSample {
        // Two ridges of dunes: a far, lighter one and a near, denser one, each denser toward its foot.
        let near = 0.90 + 0.035 * sin(x * 2.1 + 0.6) + 0.015 * sin(x * 5.3)
        let far = 0.82 + 0.045 * sin(x * 1.4 + 2.2) + 0.015 * sin(x * 4.1 + 1)
        if y > near {
            return ForgeAsciiSample(density: 0.40 + 0.36 * min(1, (y - near) / 0.10), tone: 3)
        }
        if y > far {
            return ForgeAsciiSample(density: 0.12 + 0.16 * min(1, (y - far) / 0.08), tone: 3)
        }
        // The moon: a sphere lit from the right, so it reads as a crescent with a soft terminator.
        let cx = aspect * 0.74, cy = 0.42, r = 0.28
        let nx = (x - cx) / r, ny = (y - cy) / r
        let rr = nx * nx + ny * ny
        if rr <= 1 {
            let nz = (1 - rr).squareRoot()
            let lit = max(0, nx * 0.86 - ny * 0.12 + nz * 0.30)
            if lit < 0.12 { return ForgeAsciiSample(density: 0.10, tone: 1, disperses: true) }
            return ForgeAsciiSample(density: 0.42 + 0.58 * min(1, lit), tone: 0)
        }
        // A halo that thins into specks.
        let halo = 0.36 * exp(-(rr.squareRoot() - 1) * r / 0.06)
        if halo > 0.05 { return ForgeAsciiSample(density: halo, tone: 1, disperses: true) }
        // Scattered stars, a few brighter than the rest.
        if speck > 0.978 && y < far - 0.06 {
            return ForgeAsciiSample(density: speck > 0.996 ? 0.58 : speck > 0.988 ? 0.24 : 0.06, tone: 2)
        }
        return .empty
    }

    private static func pulse(x: Double, y: Double, aspect: Double, cell: (Int, Int)) -> ForgeAsciiSample {
        // The trace: three beats across the width, its nearest point found along a short stretch of the curve so
        // the steep strokes of a beat stay joined.
        var nearest = Double.greatestFiniteMagnitude
        let step = 0.01
        var previous = (x - 5 * step, beat(x - 5 * step, aspect: aspect))
        for k in -4...5 {
            let sx = x + Double(k) * step
            let current = (sx, beat(sx, aspect: aspect))
            nearest = min(nearest, segmentDistance(x, y, previous, current))
            previous = current
        }
        let head = aspect * 0.86
        if x <= head + 0.02 {
            // Older beats fade toward the left, as behind an oscilloscope's write head.
            let age = max(0.3, min(1, x / head))
            let line = exp(-pow(nearest / 0.03, 2)) * age
            if line > 0.12 { return ForgeAsciiSample(density: 0.36 + 0.64 * line, tone: abs(x - head) < 0.05 ? 1 : 0) }
        }
        // The measured grid: a dot at every interval, a tick on every major line.
        if cell.0 % 6 == 0 && cell.1 % 3 == 0 { return ForgeAsciiSample(density: 0.05, tone: 2) }
        return .empty
    }

    /// The distance from a point to the segment between two points of the trace, so steep strokes stay joined.
    private static func segmentDistance(_ px: Double, _ py: Double, _ a: (Double, Double), _ b: (Double, Double)) -> Double {
        let dx = b.0 - a.0, dy = b.1 - a.1
        let length = dx * dx + dy * dy
        let t = length == 0 ? 0 : max(0, min(1, ((px - a.0) * dx + (py - a.1) * dy) / length))
        return hypot(px - (a.0 + t * dx), py - (a.1 + t * dy))
    }

    private static func beat(_ x: Double, aspect: Double) -> Double {
        let period = aspect / 3.1
        let t = (x / period).truncatingRemainder(dividingBy: 1)
        func bump(_ c: Double, _ w: Double, _ h: Double) -> Double { h * exp(-pow((t - c) / w, 2)) }
        return 0.58 - bump(0.16, 0.035, 0.06) + bump(0.30, 0.012, 0.10) - bump(0.335, 0.014, 0.46)
            + bump(0.37, 0.014, 0.22) - bump(0.58, 0.06, 0.10)
    }

    private static func contour(x: Double, y: Double, aspect: Double, cell: (Int, Int)) -> ForgeAsciiSample {
        // A summit right of centre and a lower shoulder to its left.
        let peak = exp(-(pow(x - aspect * 0.68, 2) / 0.16 + pow(y - 0.46, 2) / 0.10))
        let shoulder = 0.62 * exp(-(pow(x - aspect * 0.30, 2) / 0.12 + pow(y - 0.62, 2) / 0.14))
        let field = peak + shoulder + 0.05 * sin(x * 3.2 + y * 2.1)
        // Five bands, each a line two glyphs wide: at phone size thinner rings broke into scattered marks and a
        // dashed route through them read as noise (screenshot review 2026-12-14).
        let levels = field * 5
        let fraction = levels - levels.rounded(.down)
        let gap = min(fraction, 1 - fraction)
        let line = exp(-pow(gap / 0.22, 2))
        if field < 0.16 { return .empty }
        if field > 0.93 { return ForgeAsciiSample(density: 0.72 + 0.28 * min(1, (field - 0.93) / 0.07), tone: 1) }
        if line > 0.34 { return ForgeAsciiSample(density: 0.22 + 0.50 * line * min(1, field + 0.35), tone: field > 0.66 ? 1 : 0) }
        return .empty
    }

    private static func bloom(x: Double, y: Double, aspect: Double) -> ForgeAsciiSample {
        let cx = aspect * 0.5, cy = 0.55
        let dx = x - cx, dy = (y - cy) * 1.15
        let r = hypot(dx, dy)
        let angle = atan2(dy, dx)
        let wobble = r + 0.035 * sin(angle * 5 + r * 9) + 0.02 * sin(angle * 3 - 1.2)
        let rings = wobble * 9
        let fraction = rings - rings.rounded(.down)
        let line = exp(-pow(min(fraction, 1 - fraction) / 0.14, 2))
        let fade = max(0, 1 - r / 0.62)
        if r < 0.09 { return ForgeAsciiSample(density: 0.9, tone: 0) }
        let density = line * fade
        if density < 0.12 { return .empty }
        return ForgeAsciiSample(density: 0.12 + 0.80 * density, tone: r < 0.24 ? 0 : r < 0.42 ? 1 : 2)
    }

    private static func harvest(x: Double, y: Double, aspect: Double) -> ForgeAsciiSample {
        let horizon = 0.56
        if y < horizon {
            // A low sun, dense at its core and scattering into the sky.
            let d = hypot(x - aspect * 0.30, (y - 0.42) * 1.1)
            if d < 0.15 { return ForgeAsciiSample(density: 0.70 + 0.30 * (1 - d / 0.15), tone: 0) }
            let glow = 0.40 * exp(-(d - 0.15) / 0.06)
            return glow > 0.06 ? ForgeAsciiSample(density: glow, tone: 0, disperses: true) : .empty
        }
        // Furrows converging on a point on the horizon, denser toward the viewer.
        let vanish = aspect * 0.55
        let depth = (y - horizon) / (1 - horizon)
        let spread = (x - vanish) / max(0.02, depth)
        let rows = spread * 3.2
        let fraction = rows - rows.rounded(.down)
        let line = exp(-pow(min(fraction, 1 - fraction) / 0.18, 2))
        let density = (0.10 + 0.55 * depth) * line
        if density < 0.06 { return depth < 0.12 ? ForgeAsciiSample(density: 0.08, tone: 2) : .empty }
        return ForgeAsciiSample(density: density, tone: line > 0.7 ? 1 : 2)
    }

    private static func orb(x: Double, y: Double, aspect: Double, phase: Double) -> ForgeAsciiSample {
        let cx = aspect * 0.5, cy = 0.5, r = 0.42
        let nx = (x - cx) / r, ny = (y - cy) / r
        let rr = nx * nx + ny * ny
        if rr <= 1 {
            let nz = (1 - rr).squareRoot()
            // Light from the upper left, slightly in front.
            let lx = -0.48, ly = -0.58, lz = 0.66
            var shade = max(0, nx * lx + ny * ly + nz * lz)
            if phase != 0 {
                // Thinking: one bright band turning slowly around the sphere.
                let band = (phase * 0.35).truncatingRemainder(dividingBy: 2) - 1
                shade = min(1, shade + 0.45 * exp(-pow((nx - band) / 0.16, 2)))
            }
            return ForgeAsciiSample(density: 0.10 + 0.90 * shade, tone: shade > 0.62 ? 0 : shade > 0.22 ? 1 : 2)
        }
        let out = rr.squareRoot() - 1
        let drift = 0.30 * exp(-out / 0.12)
        return drift > 0.05 ? ForgeAsciiSample(density: drift, tone: 2, disperses: true) : .empty
    }
}

enum ForgeAscii {
    /// A stable value in 0…1 for a cell, so specks fall in the same places on every draw.
    static func hash(_ x: Int, _ y: Int) -> Double {
        var h = UInt32(truncatingIfNeeded: x &* 374_761_393 &+ y &* 668_265_263)
        h = (h ^ (h >> 13)) &* 1_274_126_177
        h ^= h >> 16
        return Double(h) / Double(UInt32.max)
    }
}

/// One area's character art. Decorative: never read aloud, never in the way of a tap.
struct ForgeAsciiArt: View {
    let scene: ForgeAsciiScene
    var height: CGFloat = 112
    /// Cells across the width. The originals use 160 for a full-width landscape; a card-wide piece reads best near 96,
    /// fine enough for the silhouette to read before the characters do.
    var columns: Int = 96
    /// The ink of a scene that follows a reading (Recovery's bloom takes the score's colour).
    var tint: Color? = nil
    /// The coach's restrained thinking band; only while an answer is being written.
    var thinking = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var motion = NoopMotionState.shared
    @State private var revealed = false

    var body: some View {
        let still = motion.poseStill(reduceMotion)
        Group {
            if thinking && !still {
                // About eight frames a second: enough to read as alive, too few to draw the eye from the words.
                TimelineView(.periodic(from: .now, by: 0.125)) { context in
                    ForgeAsciiCanvas(scene: scene, columns: columns, inks: scene.inks(tint: tint), progress: 1,
                                     phase: context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 600) + 1)
                }
            } else {
                ForgeAsciiCanvas(scene: scene, columns: columns, inks: scene.inks(tint: tint),
                                 progress: revealed || still ? 1 : 0, phase: 0)
            }
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
        .onAppear {
            guard !revealed else { return }
            withAnimation(still ? nil : .easeOut(duration: 0.72)) { revealed = true }
        }
    }
}

/// The drawing itself. `progress` is animatable, so the reveal runs as a sweep of the density threshold: dense cells
/// arrive first and the specks at the edges last, the way a halftone image resolves.
private struct ForgeAsciiCanvas: View, Animatable {
    let scene: ForgeAsciiScene
    let columns: Int
    let inks: [Color]
    var progress: Double
    let phase: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        Canvas { context, size in
            guard size.width > 1, size.height > 1, columns > 0 else { return }
            // 7 × 9 cells, as the landscape originals.
            let cellW = size.width / CGFloat(columns)
            let cellH = cellW * 9 / 7
            let rows = max(1, Int(size.height / cellH))
            let aspect = Double(size.width / (CGFloat(rows) * cellH))
            let font = Font.system(size: cellW * 1.72, weight: .semibold, design: .monospaced)
            var resolved: [Int: GraphicsContext.ResolvedText] = [:]
            let glyphCount = ForgeAsciiRamp.glyphs.count

            for row in 0..<rows {
                let y = (Double(row) + 0.5) / Double(rows)
                for column in 0..<columns {
                    let x = (Double(column) + 0.5) / Double(columns) * aspect
                    let sample = scene.sample(x: x, y: y, aspect: aspect, cell: (column, row), phase: phase)
                    guard sample.density > 0.03 else { continue }
                    let speck = ForgeAscii.hash(column &+ 17, row &+ 31)
                    // Halftone dispersal: thin areas keep only some of their cells, so they break into specks.
                    if sample.disperses && sample.density < 0.3 && speck > sample.density * 3.1 { continue }
                    // The reveal: dense cells pass the threshold first.
                    let threshold = 0.04 + (1 - sample.density) * 0.52 + speck * 0.40
                    guard progress >= min(threshold, 0.999) else { continue }
                    let glyph = ForgeAsciiRamp.glyph(for: sample.density)
                    let tone = min(max(0, sample.tone), inks.count - 1)
                    let key = tone * glyphCount + glyph
                    let text: GraphicsContext.ResolvedText
                    if let cached = resolved[key] {
                        text = cached
                    } else {
                        text = context.resolve(Text(ForgeAsciiRamp.glyphs[glyph]).font(font).foregroundColor(inks[tone]))
                        resolved[key] = text
                    }
                    context.draw(text, at: CGPoint(x: (CGFloat(column) + 0.5) * cellW, y: (CGFloat(row) + 0.5) * cellH))
                }
            }
        }
    }
}

// MARK: - Section identity

/// The personality of an area, from STYLE.md and the redesign brief: one accent for what can be pressed, one scene for
/// the moments that earn a picture. Pages read it instead of choosing colours of their own.
enum ForgeSection {
    case today, recovery, training, sleep, nutrition, health, coach, settings

    var accent: Color {
        switch self {
        case .today, .settings: return ForgeColor.accent
        case .recovery, .health: return ForgeColor.charge
        case .training: return ForgeColor.trainingAccent
        case .sleep: return ForgeColor.rest
        case .nutrition: return ForgeColor.nutritionInk
        case .coach: return ForgeColor.dyn(0x4A57E0, 0x8C96FF)
        }
    }

    /// Text and symbols on the accent, at 4.5:1 or better in both appearances.
    var onAccent: Color {
        switch self {
        case .today, .settings: return ForgeColor.onAccent
        case .training: return ForgeColor.onTrainingAccent
        // White on the deep light-mode inks, near-black on the bright dark-mode ones.
        case .recovery, .health: return ForgeColor.dyn(0xFFFFFF, 0x00261A)
        case .sleep, .coach: return ForgeColor.dyn(0xFFFFFF, 0x0D0E12)
        case .nutrition: return ForgeColor.dyn(0xFFFFFF, 0x2A1E0C)
        }
    }

    /// The scene for this area's illustrated moments; Settings has none (STYLE.md: no art on routine forms).
    var scene: ForgeAsciiScene? {
        switch self {
        case .today: return nil
        case .recovery: return .bloom
        case .training: return .contour
        case .sleep: return .nightSky
        case .nutrition: return .harvest
        case .health: return .pulse
        case .coach: return .orb
        case .settings: return nil
        }
    }
}
#endif
