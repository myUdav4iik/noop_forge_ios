#if os(iOS)
import SwiftUI

/// An ASCII aquarium behind Today: a rippling surface line near the top, a few fish crossing the middle of the
/// water at different depths and speeds, bubbles rising from the bottom, and swaying seaweed over a sandy floor.
///
/// Everything is computed from `time` alone. A fish's position is its swim distance modulo one lap (the screen
/// width, its own length and a seeded gap off screen), and the lap number seeds the depth it swims at on that
/// pass, so fish leave one side and come back later at another depth without anything being stored. Most of the
/// screen stays empty water, because the scene sits behind cards with numbers on them.
enum ForgeAsciiOceanScene: ForgeAsciiAnimation {
    static let stillTime: Double = 50
    static let framesPerSecond: Double = 9

    private static let fontSize: CGFloat = 12.5

    static func draw(in context: inout GraphicsContext, size: CGSize, time: Double, palette: ForgeAsciiPalette) {
        let grid = ForgeAsciiGrid(size: size, fontSize: fontSize)
        guard grid.cols >= 4, grid.rows >= 3 else { return }
        var painter = Painter(grid: grid, glyphs: ForgeAsciiGlyphs(fontSize: fontSize, weight: .medium),
                              palette: palette)
        let layout = Layout(rows: grid.rows)

        drawSurface(&painter, layout: layout, time: time, in: &context)
        drawPlankton(&painter, layout: layout, time: time, in: &context)
        drawSand(&painter, layout: layout, time: time, in: &context)
        drawSeaweed(&painter, layout: layout, time: time, in: &context)
        drawBubbles(&painter, layout: layout, time: time, in: &context)
        drawFish(&painter, layout: layout, time: time, in: &context)
    }

    // MARK: - Layout

    /// The horizontal bands of the scene, in grid rows.
    private struct Layout {
        /// The row of the rippling surface line.
        let surface: Int
        /// The bottom row: the sand.
        let floor: Int
        /// The tallest a seaweed stalk grows, in rows.
        let seaweedMax: Int
        /// The rows a fish's top line may swim in.
        let fishBand: ClosedRange<Int>

        init(rows: Int) {
            surface = min(rows - 1, max(0, Int(Double(rows) * 0.09)))
            floor = rows - 1
            seaweedMax = max(1, Int(Double(rows) * 0.2))
            let top = min(floor, surface + max(1, Int(Double(rows) * 0.12)))
            let bottom = max(top, min(floor - 1, Int(Double(rows) * 0.74)))
            fishBand = top...bottom
        }
    }

    /// Plots glyphs on the grid, dropping any that fall outside it.
    private struct Painter {
        let grid: ForgeAsciiGrid
        var glyphs: ForgeAsciiGlyphs
        let palette: ForgeAsciiPalette

        mutating func plot(_ glyph: Character, col: Int, row: Int, color: Color, opacity: Double,
                           in context: inout GraphicsContext) {
            guard col >= 0, col < grid.cols, row >= 0, row < grid.rows else { return }
            // Pale glyphs read weaker on a light page than on a dark one, so they get a little more there.
            let shown = palette.dark ? opacity : min(1, opacity * 1.25)
            glyphs.draw(glyph, color: color, opacity: shown, at: grid.point(col: col, row: row), in: &context)
        }
    }

    // MARK: - Surface

    /// Surface glyphs from the trough to the crest; the glyph's height in its cell makes the line ripple.
    private static let surfaceLevels: [Character] = ["_", "-", "~", "~", "^"]

    private static func drawSurface(_ painter: inout Painter, layout: Layout, time: Double,
                                    in context: inout GraphicsContext) {
        let levels = Double(surfaceLevels.count)
        for col in 0..<painter.grid.cols {
            let c = Double(col)
            // Two waves travelling in opposite directions, so the ripple never repeats as a simple scroll.
            let height = sin(c * 0.42 - time * 1.1) + 0.6 * sin(c * 0.17 + time * 0.63 + 1.3)
            let unit = (height + 1.6) / 3.2
            let index = min(surfaceLevels.count - 1, max(0, Int(unit * levels)))
            painter.plot(surfaceLevels[index], col: col, row: layout.surface, color: painter.palette.accent,
                         opacity: 0.28 + 0.3 * unit, in: &context)
            // Spray above the highest crests, now and then.
            if height > 1.45, layout.surface > 0 {
                painter.plot("'", col: col, row: layout.surface - 1, color: painter.palette.accent,
                             opacity: 0.25, in: &context)
            }
        }
    }

    // MARK: - Plankton

    /// Faint specks drifting slowly through the open water, so it never looks frozen.
    private static func drawPlankton(_ painter: inout Painter, layout: Layout, time: Double,
                                     in context: inout GraphicsContext) {
        let cols = painter.grid.cols
        let top = layout.surface + 2
        let depth = layout.floor - 1 - top
        guard depth > 1 else { return }
        let count = max(2, cols * painter.grid.rows / 160)
        for index in 0..<count {
            let drift = (forgeAsciiHash(index, 3, 1) - 0.5) * 0.3
            let x = forgeAsciiHash(index, 3, 2) * Double(cols) + time * drift
            let y = forgeAsciiHash(index, 3, 3) * Double(depth) + sin(time * 0.3 + Double(index)) * 1.2
            let col = positiveModulo(Int(x.rounded(.down)), cols)
            let row = top + positiveModulo(Int(y.rounded(.down)), depth)
            let twinkle = positiveModulo(Int((time * 0.7 + forgeAsciiHash(index, 3, 4) * 10).rounded(.down)), 6)
            painter.plot(twinkle == 0 ? "\u{00B7}" : ".", col: col, row: row, color: painter.palette.accent,
                         opacity: 0.14 + 0.1 * forgeAsciiHash(index, 3, 5), in: &context)
        }
    }

    // MARK: - Sand

    private static let sandGlyphs: [Character] = ["_", "_", "_", ".", ",", "~", "_", "o"]
    private static let looseSandGlyphs: [Character] = [".", ",", "`", "."]

    private static func drawSand(_ painter: inout Painter, layout: Layout, time: Double,
                                 in context: inout GraphicsContext) {
        let accent = painter.palette.accent
        for col in 0..<painter.grid.cols {
            let c = Double(col)
            // A patch of light drifting over the floor, like sunlight through the waves.
            let light = max(0, sin(c * 0.23 - time * 0.5)) * max(0, sin(c * 0.11 + time * 0.31))
            let ground = sandGlyphs[Int(forgeAsciiHash(col, 5) * Double(sandGlyphs.count)) % sandGlyphs.count]
            let glint = light > 0.55 && ground == "_" && col % 2 == 0
            painter.plot(glint ? "~" : ground, col: col, row: layout.floor,
                         color: accent, opacity: 0.3 + 0.25 * light, in: &context)
            let loose = forgeAsciiHash(col, 6)
            if loose < 0.3, layout.floor > layout.surface + 1 {
                let glyph = looseSandGlyphs[Int(forgeAsciiHash(col, 7) * Double(looseSandGlyphs.count))
                    % looseSandGlyphs.count]
                painter.plot(glyph, col: col, row: layout.floor - 1, color: accent,
                             opacity: 0.2 + 0.2 * light, in: &context)
            }
        }
    }

    // MARK: - Seaweed

    /// Stalks alternate "(" and ")" up their length; the alternation steps over time and the whole stalk leans
    /// more towards its tip, so it sways by its characters swapping and shifting rather than sliding.
    private static func drawSeaweed(_ painter: inout Painter, layout: Layout, time: Double,
                                    in context: inout GraphicsContext) {
        let cols = painter.grid.cols
        let base = layout.floor - 1
        guard base > layout.surface + 1 else { return }
        let count = max(2, cols / 6)
        for stalk in 0..<count {
            let jitter = (forgeAsciiHash(stalk, 11) - 0.5) * 0.7
            let col = Int((Double(stalk) + 0.5 + jitter) * Double(cols) / Double(count))
            let height = min(base - layout.surface - 1,
                             max(2, Int(Double(layout.seaweedMax) * (0.4 + 0.6 * forgeAsciiHash(stalk, 12)))))
            let phase = forgeAsciiHash(stalk, 13) * 6.28
            let step = Int((time * (0.8 + 0.5 * forgeAsciiHash(stalk, 14)) + phase).rounded(.down))
            for segment in 0..<max(0, height) {
                let glyph: Character = positiveModulo(segment + step, 2) == 0 ? "(" : ")"
                let reach = Double(segment) / Double(max(1, height))
                let lean = Int((sin(time * 0.45 + phase + Double(segment) * 0.3) * reach * 1.6).rounded())
                painter.plot(glyph, col: col + lean + (glyph == ")" ? 1 : 0), row: base - segment,
                             color: painter.palette.accent, opacity: 0.72 - 0.32 * reach, in: &context)
            }
        }
    }

    // MARK: - Bubbles

    /// Bubbles rise in short trains from seeded spots on the floor, growing from "." to "o" to "O" and wobbling;
    /// some pop on the way up, the rest pop at the surface. Each train's source moves on every cycle.
    private static func drawBubbles(_ painter: inout Painter, layout: Layout, time: Double,
                                    in context: inout GraphicsContext) {
        let cols = painter.grid.cols
        let start = layout.floor - 1
        let finish = layout.surface + 1
        let travel = Double(start - finish)
        guard travel >= 2 else { return }
        let trains = max(2, cols / 9)
        let trainLength = 3
        for train in 0..<trains {
            let riseSpeed = 2.2 + 1.4 * forgeAsciiHash(train, 21)
            let riseTime = travel / riseSpeed
            // A quiet spell between trains keeps the water from looking like a constant stream.
            let cycle = riseTime * (1.6 + 1.2 * forgeAsciiHash(train, 22))
            let shifted = time + forgeAsciiHash(train, 23) * cycle
            let lap = Int((shifted / cycle).rounded(.down))
            let sinceStart = shifted - Double(lap) * cycle
            let source = Int(forgeAsciiHash(train, lap, 24) * Double(cols))
            let popAt = 0.5 + 0.5 * forgeAsciiHash(train, lap, 25)
            for bubble in 0..<trainLength {
                let progress = (sinceStart - Double(bubble) * 0.55) / riseTime
                guard progress >= 0 else { continue }
                let bubblePop = min(1, popAt + 0.08 * Double(bubble))
                let popping = progress >= bubblePop
                guard progress < bubblePop + 0.04 else { continue }
                let shown = popping ? bubblePop : progress
                let row = start - Int((shown * travel).rounded())
                let wobble = Int((sin(shown * 11 + Double(train * 3 + bubble)) * 0.8).rounded())
                let glyph: Character
                if popping {
                    glyph = "*"
                } else if progress < 0.22 {
                    glyph = "."
                } else if progress < 0.6 {
                    glyph = "o"
                } else {
                    glyph = "O"
                }
                painter.plot(glyph, col: source + wobble, row: max(finish, row), color: painter.palette.accent,
                             opacity: popping ? 0.35 : 0.42 + 0.2 * progress, in: &context)
            }
        }
    }

    // MARK: - Fish

    /// A fish shape, drawn facing right, with two frames whose tails differ so it flicks as it swims.
    private struct Species {
        let right: [[[Character]]]
        let left: [[[Character]]]
        let width: Int
        let height: Int

        init(frames: [[String]]) {
            right = frames.map { $0.map(Array.init) }
            left = right.map { $0.map(Species.mirror) }
            width = right.flatMap { $0 }.map(\.count).max() ?? 0
            height = right.first?.count ?? 0
        }

        /// The same line facing the other way.
        private static func mirror(_ line: [Character]) -> [Character] {
            line.reversed().map { glyph in
                switch glyph {
                case "<": return ">"
                case ">": return "<"
                case "(": return ")"
                case ")": return "("
                case "{": return "}"
                case "}": return "{"
                case "/": return "\\"
                case "\\": return "/"
                default: return glyph
                }
            }
        }
    }

    private static let small = Species(frames: [["><>"], ["}<>"]])
    private static let medium = Species(frames: [["><(((\u{00B0}>"], ["}<(((\u{00B0}>"]])
    private static let slim = Species(frames: [[">))'>"], ["}))'>"]])
    private static let large = Species(frames: [
        ["  __ ", "\\/ o\\", "/\\__/"],
        ["  __ ", "-/ o\\", "-\\__/"],
    ])

    /// One fish's fixed character: what it looks like, how deep it is and which way it swims. Depth runs from 0
    /// (far: faint and slow) to 1 (near: clear and quicker).
    private struct Swimmer {
        let species: Species
        let depth: Double
        let rightward: Bool
        /// Its own horizontal slice of the fish band, so two fish never swim through each other.
        let lane: Int
        /// Draws the whole fish in the highlight colour: the one orange fish.
        var orange = false
        /// Draws only its eye ("°" or "o") in the highlight colour.
        var brightEye = false
    }

    private static let swimmers: [Swimmer] = [
        Swimmer(species: medium, depth: 0.8, rightward: false, lane: 1, brightEye: true),
        Swimmer(species: small, depth: 0.3, rightward: true, lane: 0),
        Swimmer(species: slim, depth: 0.55, rightward: true, lane: 4),
        Swimmer(species: small, depth: 0.65, rightward: false, lane: 3, orange: true),
        Swimmer(species: large, depth: 0.95, rightward: true, lane: 5),
        Swimmer(species: small, depth: 0.2, rightward: false, lane: 2),
        Swimmer(species: medium, depth: 0.45, rightward: true, lane: 6),
    ]

    private static func drawFish(_ painter: inout Painter, layout: Layout, time: Double,
                                 in context: inout GraphicsContext) {
        let cols = painter.grid.cols
        let count = min(swimmers.count, max(2, painter.grid.rows / 8))
        for index in 0..<count {
            let fish = swimmers[index]
            let shape = fish.species
            let speed = (0.55 + 1.3 * fish.depth) * (0.85 + 0.3 * forgeAsciiHash(index, 31))
            // One lap: across the screen, its own length, and a gap off screen before it comes back.
            let lap = Double(cols + shape.width) + Double(cols) * (0.2 + 0.6 * forgeAsciiHash(index, 32))
            let swum = time * speed + forgeAsciiHash(index, 33) * lap
            let lapNumber = Int((swum / lap).rounded(.down))
            let along = Int((swum - Double(lapNumber) * lap).rounded(.down))
            let left = fish.rightward ? along - shape.width : cols - along
            guard left < cols, left + shape.width > 0 else { continue }

            // Each pass picks a new row inside the fish's own lane.
            let band = layout.fishBand
            let laneHeight = max(1, (band.upperBound - band.lowerBound + 1) / count)
            let freedom = max(1, laneHeight - shape.height)
            let laneTop = band.lowerBound + positiveModulo(fish.lane, count) * laneHeight
            // A slow bob of one row, only where the lane has room for it.
            let bob = laneHeight >= shape.height + 2 ? Int((sin(time * 0.5 + Double(index) * 1.7) * 0.6).rounded()) : 0
            let top = min(layout.floor - shape.height,
                          laneTop + Int(forgeAsciiHash(index, lapNumber, 34) * Double(freedom)) + bob)

            let flick = positiveModulo(Int((time * (1.6 + forgeAsciiHash(index, 35)) + Double(index)).rounded(.down)),
                                       2)
            let frames = fish.rightward ? shape.right : shape.left
            let frame = frames[min(flick, frames.count - 1)]
            let body = fish.orange ? painter.palette.highlight : painter.palette.ink
            let opacity = (fish.orange ? 0.5 : 0.28) + 0.42 * fish.depth
            for (line, glyphs) in frame.enumerated() {
                for (offset, glyph) in glyphs.enumerated() {
                    let eye = fish.brightEye && (glyph == "\u{00B0}" || glyph == "o")
                    painter.plot(glyph, col: left + offset, row: top + line,
                                 color: eye ? painter.palette.highlight : body, opacity: opacity, in: &context)
                }
            }
        }
    }

    // MARK: - Helpers

    /// `value` modulo `divisor`, always in `0..<divisor` for a positive divisor.
    private static func positiveModulo(_ value: Int, _ divisor: Int) -> Int {
        guard divisor > 0 else { return 0 }
        let remainder = value % divisor
        return remainder < 0 ? remainder + divisor : remainder
    }
}
#endif
